-- SPDX-FileCopyrightText: Lambda993
-- SPDX-License-Identifier: GPL-3.0-only

-- Small helpers shared by every module: numbers out of f32 and fixed
-- values, positions in whole world units, distances and free units.

local util = {}

-- True on the level with the plain income (1x). The engine keys income on
-- the difficulty number: Escalation's income rules are [4, 2, 1] and its
-- difficulty names are swapped, so number 2 (`me.difficulty == "hard"`,
-- shown as Easy in the menus) earns once and number 0 ("easy", shown as
-- Hard) four times. The brain's Easy level is number 2.
function util.plain_income()
    return me.difficulty == "hard"
end

-- A Lua number from a number, an f32 or a fixed value. Anything else is 0.
function util.num(value)
    local kind = type(value)
    if kind == "number" then
        return value
    end
    if kind == "userdata" or kind == "table" then
        local ok, result = pcall(function() return value:tonumber() end)
        if ok and type(result) == "number" then
            return result
        end
        ok, result = pcall(function() return value:floor() end)
        if ok and type(result) == "number" then
            return result
        end
    end
    return 0
end

-- A whole number of world units.
function util.whole(value)
    return math.floor(util.num(value))
end

-- A unit's position as {x, z} in whole world units, or nil when unknown.
function util.pos(unit)
    if unit == nil or unit.x == nil or unit.z == nil then
        return nil
    end
    return {x = util.whole(unit.x), z = util.whole(unit.z)}
end

function util.dist2(a, b)
    local dx = a.x - b.x
    local dz = a.z - b.z
    return dx * dx + dz * dz
end

function util.dist(a, b)
    return math.sqrt(util.dist2(a, b))
end

-- A point clamped inside the map, with a margin.
function util.clamp(point, margin)
    margin = margin or 64
    local width = util.whole(game.map.world_width)
    local height = util.whole(game.map.world_height)
    local x = math.max(margin, math.min(width - margin, math.floor(point.x)))
    local z = math.max(margin, math.min(height - margin, math.floor(point.z)))
    return {x = x, z = z}
end

-- The point `distance` units from `from` toward `to`.
function util.toward(from, to, distance)
    local length = util.dist(from, to)
    if length < 1 then
        return {x = from.x, z = from.z}
    end
    local share = distance / length
    return {x = from.x + (to.x - from.x) * share, z = from.z + (to.z - from.z) * share}
end

-- A point at an angle (0..1 of a full turn) and a distance from `centre`.
function util.around(centre, turn, distance)
    local angle = turn * 2 * math.pi
    return {x = centre.x + math.cos(angle) * distance, z = centre.z + math.sin(angle) * distance}
end

-- Whether the seat has ever seen the ground at `point`.
function util.explored(point)
    local grid = me.explored
    if grid == nil then
        return true
    end
    local cx, cz = grid:cell_of(math.floor(point.x), math.floor(point.z))
    if cx == nil then
        return false
    end
    return grid:at(cx, cz) == true
end

-- One real route a turn at most: a route costs tens of milliseconds on a
-- large map, and a turn over 250 ms stops the seat.
local route_turn = -1
local reach_cache = {} -- "class:from>to" -> {tick, result}
-- Fresh map:reachable questions a tick: the engine keeps the regions of
-- four movement classes a tick and builds them again for each other one,
-- which on a map past a million cells cost turns past 250 ms (Seven
-- Islands, 8Islands: seats stopped in builders, army and scouts). Past the
-- budget the answer is "not now" (nil): the caller tries again later.
local budget_classes = 4
local budget_asks = 24
local budget_tick, budget_seen, budget_count, budget_kinds = -1, {}, 0, 0
local route_cap = 1048576

-- Whether `unit` can travel to `point`. Aircraft and units without a
-- movement class go anywhere. map:reachable takes unseen ground for open,
-- so only its no is sure; with `sure` (sites for labs, rare and costly
-- to get wrong) a yes is checked with map:route, the real movement map,
-- once a turn: on Core Prime a builder was sent to plateaus it had no
-- way up to, one lab site after another, for twenty minutes.
function util.reachable(unit, point, sure)
    local record = unit.type
    if record == nil or record.canfly == true then
        return true
    end
    local class = record.movementclass
    if type(class) ~= "string" or class == "" then
        return true
    end
    -- From the unit's position, not its handle: a handle standing on a
    -- blocked cell (beside a building) can answer no.
    local at = util.pos(unit)
    if at == nil then
        return true
    end
    -- A unit on a blocked cell (in its factory, beside a building) gets no
    -- answer worth trusting from there: the nearest open cell a few cells
    -- round it stands in; with none, the unit is let through.
    local cx, cz = math.floor(at.x) // 16, math.floor(at.z) // 16
    local function open(x, z)
        local ok_cell, cell = pcall(function() return game.map:passable(class, x, z) end)
        return not ok_cell or cell ~= 0
    end
    local from = nil
    if open(cx, cz) then
        from = {x = math.floor(at.x), z = math.floor(at.z)}
    else
        for ring = 1, 6 do
            for dz = -ring, ring do
                for dx = -ring, ring do
                    if from == nil and (math.abs(dx) == ring or math.abs(dz) == ring) and open(cx + dx, cz + dz) then
                        from = {x = (cx + dx) * 16 + 8, z = (cz + dz) * 16 + 8}
                    end
                end
            end
            if from ~= nil then
                break
            end
        end
        if from == nil then
            return true
        end
    end
    local to = {x = math.floor(point.x), z = math.floor(point.z)}
    -- map:reachable costs milliseconds on a large map: answers are kept a
    -- minute for the same class between the same 256-unit squares.
    local key = class .. ":" .. (from.x // 256) .. "," .. (from.z // 256) .. ">" .. (to.x // 256) .. "," .. (to.z // 256)
    local known = reach_cache[key]
    local result
    if known ~= nil and me.tick - known.tick < 30 * 60 then
        result = known.result
    else
        if budget_tick ~= me.tick then
            budget_tick, budget_seen, budget_count, budget_kinds = me.tick, {}, 0, 0
        end
        if budget_count >= budget_asks or (not budget_seen[class] and budget_kinds >= budget_classes) then
            util.reach_deferred = (util.reach_deferred or 0) + 1
            return nil
        end
        if not budget_seen[class] then
            budget_seen[class] = true
            budget_kinds = budget_kinds + 1
        end
        budget_count = budget_count + 1
        local ok, answer = pcall(function() return game.map:reachable(from, to, class) end)
        result = ok and answer or nil
        reach_cache[key] = {tick = me.tick, result = result}
    end
    if result == false then
        return false
    end
    if not sure or route_turn == me.tick then
        return true
    end
    local cells = (util.whole(game.map.world_width) // 16) * (util.whole(game.map.world_height) // 16)
    if cells > route_cap then
        return true
    end
    route_turn = me.tick
    local found, route = pcall(function() return game.map:route(from, to, class) end)
    return not found or route ~= nil
end

-- Orders a unit sits in when it has nothing to do: hovercraft "park",
-- aircraft hover in place or land.
local resting = {Standby = true, Park = true, VTOL_Standby = true, VTOL_LandIfCan = true,
    Standby_Mine = true, Stop = true}

-- A unit with no order at the head of its queue, or a finished one.
function util.free(unit)
    local kind, _, idle = unit:head_order()
    return kind == nil or idle == true or resting[kind] == true
end

function util.alive(unit)
    return unit ~= nil and unit.alive == true
end

function util.enemy(unit)
    local owner = unit.owner
    return owner ~= nil and owner ~= me.player and me:allied(owner) ~= true
end

-- Picks one entry of `list` with probability proportional to weight(entry).
function util.weighted(list, weight)
    local total = 0
    for index = 1, #list do
        total = total + math.max(0, weight(list[index]))
    end
    if total <= 0 then
        return nil
    end
    local roll = (brain.random(1000000) - 1) / 1000000 * total
    for index = 1, #list do
        roll = roll - math.max(0, weight(list[index]))
        if roll < 0 then
            return list[index]
        end
    end
    return list[#list]
end

-- True with the given probability (0..1).
function util.chance(probability)
    if probability >= 1 then
        return true
    end
    if probability <= 0 then
        return false
    end
    return brain.random(1000) <= math.floor(probability * 1000)
end

function util.count(map)
    local count = 0
    for _ in pairs(map) do
        count = count + 1
    end
    return count
end

-- Runs fn and logs the first error of each label instead of stopping the seat.
local reported = {}
function util.guard(label, fn, ...)
    local ok, problem = pcall(fn, ...)
    if not ok and not reported[label] then
        reported[label] = true
        print("error in " .. label .. ": " .. tostring(problem))
    end
    return ok
end

return util

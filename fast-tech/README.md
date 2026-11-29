# Fast Tech

Fast Tech is a computer player for **TA: Escalation** in Open Annihilation.
It races up the tech tiers: each new tier winds down the factories below
it, reclaims the labs that are left behind, and puts the seat's metal into
the strongest units it can build. It plays without full awareness, so it
learns the map with radar and expendable scouts.

## Levels

Escalation sets its own income rules for computer seats and swaps the
difficulty names: the engine keys the income on the difficulty number
(`ai.income-multipliers: [4, 2, 1]`), and with `ai.difficulty-names` number
0 (`easy` in the manifest and in `me.difficulty`) is shown as Hard, number 2
(`hard`) as Easy. The levels follow the names the menus show, so they earn
what the built-in player's levels of the same name earn:

| Level | Difficulty (manifest) | Income |
| --- | --- | --- |
| Easy | hard | 1× |
| Medium | medium | 2× |
| Hard | easy | 4× |

Until 2026-11-29 the manifest had Easy on `easy` and Hard on `hard`, so
Easy earned four times and Hard once, the opposite of the menus. The names
and ids are those of Classic, the engine's own player (they were Rich,
Boosted and Fair: players were confused). On Easy (plain income,
`util.plain_income`) the guard at home and the factories' share of income
are a little lower.

## How it plays

**Tiers.** Escalation marks every unit with a tier category: `LEV0` the
commander, `LEV1` to `LEV3` the three factory tiers, `LEV4` experimentals
and `LEV5` the largest experimentals. The brain reads these, never unit
names, so it follows the mod's data.

**What a computer seat may build.** A brain builds from the same list as
the built-in computer player. The engine makes it from the `[CANBUILD]`
table in the mod's `gamedatE/SIDEDATA.tdf`, then the `downloadsE` menus,
and cuts it at the mod's `limits.build-list-entries` (36 entries for
Escalation). The players' menu pages in `guiE` are not part of it, and the
engine refuses any other build order. Escalation's AI table is written by
hand and fills most of the 36 entries, with duplicates that weigh a choice,
so the list is much shorter than the players' menus: the commander's and
the tier-1 builders' radar towers, for one, are not in it. Neither are
the nuke and anti-nuke silos, nor the rounds (`MAKENUKE`, `MAKEANTI`)
that the units with stockpile weapons would need: the mobile anti-nukes
(Scarab, Hedgehog) have nothing else to fire and are never built; ships
and carriers that also carry other weapons are built for those. Escalation's
Big Bertha, Intimidator, Guardian and Punisher are builders (each makes
its own armour upgrade), and count as defences all the same. Everything
below plays inside that list; the brain reads it, never unit names.
The engine gives an empty category list for the last unit types (see
Engine limitations); their tier is taken from who builds them: a unit a
factory makes has the factory's tier, a building a mobile builder puts
down the builder's (at least 1), the lowest such.

**Which line first.** Each factory belongs to a line, read from its units'
selection groups: kbots (`CTRL_K`), vehicles (`CTRL_V`), hovercraft
(`CTRL_H`), aircraft, ships. When the seat knows where it stands it reads
the map: how much of it is water, and whether the enemy starts can be
reached on land or by hovercraft. Each movement class of the side's combat
units is judged on its own: a unit is built only when its class reaches
the enemy (a kbot for shallows may not, where a deep-water tank does). A
seat without full awareness is told by `map:reachable` that ground it has
never seen is open, so a yes is checked with `map:route`, one route every
fifth of a second, on ticks seats of odd and even number do not share (four
seats asking on the same ticks made the start of a game stutter), and a
class stops being asked once its answer is settled; the `map:` line comes
some fifteen to sixty seconds into the match and names the classes that
get through. The first lab waits for it (at most 90 seconds), and a first
lab not begun within 90 seconds of being chosen is set aside for another
line (`<lab> not begun in 90 s at tier 0`; a commander once spent four
and a half minutes looking for a Shipyard site). Ships are judged by their guns, not their hulls: for each
boat class the survey routes from water near the base deep enough for it
to the three such points nearest each enemy start (as far out as the
longest-ranged ship shoots), and keeps the nearest one reached. A ship is
built when its weapons reach every enemy start (most of them, when the
starts are guessed) from there, with 300 units for the buildings round
the start; torpedo boats never count. Core's amphibious tier-3 ships
(Monitor, Inferno, Rancor) also cross land and are judged like ground
units, by a route from base to base. The lines are then preferred in
this order:

| Map | Order |
| --- | --- |
| Land, maybe some water | kbots, vehicles > aircraft > ships > hovercraft |
| Mostly water | kbots, vehicles, ships > aircraft > hovercraft |
| Enemy across water, ships shell it | ships > hovercraft > aircraft > kbots, vehicles |
| Enemy across water, no ship does | hovercraft > aircraft > ships > kbots, vehicles |
| Enemy cut off (lava, cliffs) | aircraft > ships > hovercraft > kbots, vehicles |

Ships count only with open water near the base, where the shipyard goes.
A line whose units cannot reach the enemy is no goal at all while some
line can, even when it would climb a tier: on islands the race takes the
hovercraft, ships or aircraft, not the kbots, and where only aircraft get
through no shipyard or hover plant is built. Extra factories follow the
same rule.

**The race.** The next goal climbs the seat's own line: a factory one tier
up. When that line ends (in the AI list the kbot line stops at tier 2, the
vehicle and aircraft lines at tier 3, and for Arm and Core only the
hovercraft line reaches the experimental fabricator), the brain builds a
bridge into the preferred line that leads higher, and climbs that. For
every factory it works out the highest tier its line leads to (factory →
builder → factory …). A factory still on the way up is never reclaimed. A
lab is started once the income would pay for it in about four minutes
(five on the Medium and Hard levels).

**The city.** The base is a grid of square blocks, as wide as the side's
largest factory (24 cells in Escalation), with streets as wide as its
widest ground unit plus one cell (14 cells), so the largest units pass.
Nothing is built on a street. Factories take blocks of their own, at the
corners, doors facing the street; other buildings are packed into the
other blocks. Builders walk out to see unexplored blocks only within 600
units of the base; past that (islands, a thin ring of land) a building
goes anywhere near the base, and the commander tries that first.
Outside the grid nothing hems a factory in: no building stands at a
factory's door or back, and a factory is not put where a deposit or a
building would sit there. Every factory site, in the grid or outside it,
also needs open ground for its widest unit three cells out of both ends
along the axis its units leave by: `map:passable` sees trees, rocks,
cliffs, water for a land plant and buildings already up (factories were
put down between trees and a building and their units stayed in). A
shipyard or floating plant needs only one open end, as by the shore one end
is always land (six seats of seven found no site for their first Shipyard
on Seven Islands); the open water kept round it does the rest. When a
finished factory's lanes are blocked anyway, a builder within 1 200 units
reclaims what stands there (reclaiming a point takes features only; under
the sea or inside an own building is skipped), at most three times per
factory, a minute apart (`clear door of ...`). Fusion reactors, energy storage, resource generators and
forges or vaults gain from a neighbour of their kind, so they are put edge
to edge with one, never only corner to corner; the families are a table in
`lua/city.lua`, matched by name, because Escalation gives the bonus in unit
scripts. No building but an extractor stands on metal, and none but a
geothermal plant on or within two cells of a geothermal vent (a lab on
a vent once took a seat's geothermal plant away). Radar takes the blocks
nearest the front; ground defences go by the economy and the facilities
(below). When the ground is too rough for the
grid, a building goes anywhere near the base instead.

**Builders.** In the AI table Escalation's builders differ: a construction
vehicle has no metal extractor, a construction kbot has. Factories make the
builder that brings what the seat lacks first (extractors, the next lab,
radar, metal makers, power), then more of the best kind, twice as many while metal piles up (they help
the factories) and the seat has two top-tier factories at least (user's
game: a Core seat whose only top-tier factory was an Advanced Shipyard made
twelve Advanced Construction Subs and an army of three). A builder of three kinds of building or fewer is made at
most twice: Arm's Exp. Construction Vehicle builds only the Panopticon
(Core's also the B.F.G.), and the Exp. Unit Fabricator made eight of them
in the user's game before any tier-4 unit. Two stay worth it: each adds
6 480 work time to the fabricator's 19 200, and a Centaur (6.4 million
build time, 66 590 metal) takes the fabricator 5.5 minutes alone. Half the builders
lean on the race and half on the economy; when metal has run out the
economy half sees to the economy first, builds nothing else (anti-air,
artillery, defences, storage, more factories) unless attacked, and is
called back from helping frames that cannot rise. A builder that can put
down the next lab, once the seat can pay for it, does that before anti-air
and artillery. Builders walk out to ground the seat has never seen before
they build there, and give up a walk after 40 seconds plus one for every
20 world units of the way (far deposits) or when the engine reports no
path. With metal piling up, builders help the next lab's frame first,
then add factories, then help the factories, before smaller work. The
next lab's frame takes at most four builders, two while the economy is
short of anything or a store is under half; the others see to the economy
(user's game: eight builders on an Ultra Aircraft Hangar, the energy
stalling, free deposits left around it). Free deposits within 1 200 units
are taken even when the metal income is above the tier's goal (not on
metal maps): extractors are cheap. A
builder parked by the engine (hovercraft "park", aircraft land)
counts as free, and so does one left on a guard or a move the brain did
not order. Frames are finished before new ones are started: a builder
back from running, a repair or a walk takes up its own frame again, and
a free builder takes up the frame nobody works on that is nearest done,
within 1 500 units, before any other task (`resume <building>`); helpers
are not held on a frame, which left the economy short of builders in the
test matches. A repairer that stands idle ten seconds after it was sent
(it could not get there) drops the repair, and is not sent to that
target again for a minute; repairers are only builders that can reach
the target, and the commander waits at home for repair only when one
can. The same goes for help: a builder helps a frame or a factory, or
mends a unit, only when it gets within its build distance of it (to the
thing itself or to a point at its edge); subs and ships no longer stand
for minutes helping frames on land, nor land builders frames out on the
water. In one turn at most eight builders look for new work, in turn
round the list (a seat with forty builders was stopped for a turn past
250 ms), and none more after a wide search for a lab site (some thirty
placements); that search itself goes five ring points a turn, as one
placement of an 18×18 lab on the water costs the engine milliseconds. A
build order that raises no frame in 90 seconds is dropped (`build order
dropped: ...`): the builder walks back to the base first (a commander held
one for a whole game without moving) and the site is avoided for ten
minutes; no factory goes within its half size and 96 units of the map's
edge. The work of a second is spread over six turns: builders,
the status line, factories, scouts and the army each have their own (all
in one turn stopped seats on Seven Islands). A builder alone on a frame is never sent to other work (no new task,
no emergency repair, no call back for the economy) until the frame is
up; it runs only when it is under fire (hit in the last ten seconds) and
down to 75 % health. The commander keeps its own rules. No builder is sent to a site it cannot get to: every site is
checked with `map:reachable` from the builder (from the nearest open cell
when it stands beside a building or in its factory), and a lab's site
also with `map:route` (one a turn), as `map:reachable` takes ground never
seen for open. A deposit out of one builder's reach stays free for the
others.

**Economy.** Free metal spots near the base come first, those the seat
can already see before those it must walk to. An extractor goes where its
footprint covers the most of the deposit, and only where it covers at
least 80 % of what the best position would: a deposit taken by an enemy
extractor or a building is passed over, not answered with an extractor
on the bare ground beside it. A deposit under the sea takes an underwater
extractor. The bare ground gets extractors only on metal maps (surface
metal 100 or more, or 20 with hardly any deposits). From tier 2 a builder that can
make a better extractor replaces the lower-tier ones, nearest the base
first: it reclaims the old extractor and builds the new one where it
covers the deposit best. Only then do builders walk to far spots. A free
builder with nothing else to do also upgrades extractors. An upgrade that
did not take on a deposit is not tried there again for ten minutes.
Without spots the builders put up metal makers when energy allows, and
power when the makers would starve.
Wind and tidal generators count at what the engine gives them: a wind
generator makes its rating times the wind strength over 5 000 (the map's
range, 2 500 to 4 500 on Ooooweeee, gives 15 to 27 from a rating of 30),
taken at the middle of the range; a tidal generator makes its rating times
the map's tide. They are built when their best output is at least half a
solar collector's.
Energy is kept at about fifteen per unit of metal income up to tier 2,
twenty-five at tier 3 and thirty above (the big units burn far more), and
metal piling up while the energy store runs dry makes power the first
task. Extractors and makers yield nothing while the energy cannot pay for
them (the engine closes their gate), so in a stall the metal income drops
to a fraction: from tier 2 the brain measures metal by its peak income,
fading slowly, not by what comes in that second, and builds power, not
extractors, while the energy spent (averaged over about twenty seconds)
passes the income and the store is below half. Large plants are preferred to many small ones, geothermal plants go on vents, and metal
makers switch off when the metal store is nearly full. Fusion and
geothermal plants build their own upgrade (armour, shield, weapon) once
the income pays for it in about two minutes at half share, whenever the
energy store holds more than 15 % (they used to wait for both stores to
be 40 % full and a geothermal plant went half an hour without one).

**Water.** With open water by the base the builders also use the
water-only buildings of their lists: tidal, floating and underwater power
when it gives more for its cost, floating makers, anti-air and defences
(some on the water by choice when much of the map is water, otherwise
when the land has no room). They go into the sea nearest the base that a
hovercraft reaches (checked with a route), by its shore. A shipyard or
floating plant keeps 160 units of open water all round it, so nothing
put down by the shore boxes its ships in.

**Unit upgrades.** A factory that offers one of Escalation's unit
upgrades (Level 2 in the advanced kbot and vehicle labs, Level 3 in the
tier-3 ones) builds it first, once per factory (`unit upgrade <factory>:
<upgrade>`); a second would only hold up production. The finished
upgrade stays with the factory, which goes on building. Factories being
wound down (two tiers below the top) skip it, and so does a seat whose
metal store is under 30 %.

**What the economy pays for.** A factory builds only units its share of
the income (the income split among the factories at work) pays for in
about two minutes, metal and energy both, plus a third of the stores;
with nothing that cheap it builds the cheapest units it offers. The tier
weights below then choose among them.

**Lower tiers stop.** A factory at the top tier builds freely; factories
below it stop making combat units once the seat has two finished combat
factories of the top tier (until then one tier below builds 60 % of its
turns, two or more 30 %); builders still, when an ability is missing.
Extra factories are of the top tier only. Inside a factory's list, tier 2 units
weigh eight times as much as tier 1, tier 3 fourteen times, tier 4
twenty-two and tier 5 thirty-four.

**Old labs.** Old factories are not reclaimed for being old: they stop
making units (above). When a large lab finds no room twice, the lowest
factory near the base is reclaimed to make room, but only one whose
footprint is at least six tenths of the lab's (an 8×6 plant gone leaves
no room for an 18×18 lab). A factory that fits
neither the grid nor a spot near the base is searched for on all explored
ground in rings out to about 1 500 units, once a minute; between searches
the builder walks to unexplored ground nearby. After three searches that
found nothing, with no old lab to reclaim, the factory is set aside for ten
minutes and the race takes another line (rough or island maps, where the
tier-3 labs of 18×18 cells fit nowhere). A lab ordered six times
without its frame ever rising (a site no builder gets to) is set aside the
same way (`<lab> ordered 6 times, never begun`).

**Features in the way.** Trees and rocks are not in the API, but
`map:passable` reads blocking features: a cell blocked for the smallest
kbot class, on land above the sea and outside own buildings, most likely
holds one. Reclaiming a point takes only the feature on that very cell
and fails at once on an empty one, so a builder is given every cell of
each blocked probe tile, up to 120, then the build. A lab that finds no
room is given ground cleared this way: spots in rings 240-720 units round
the base whose footprint (and a factory's exit lanes) holds nothing but
features, the fewest first (`clearing ground for <lab> at x,z (n
cells)`); a deposit covered by features is cleared and its extractor
queued (`clearing deposit at x,z`). A builder clearing ground is left to
it up to three minutes. A tile still blocked after two clearings is
taken for a slope or an unreclaimable feature and avoided.

**Scouting.** With no full awareness the brain builds the best radar its
builders offer (in Escalation's AI table that starts at tier 2–3). Any
factory that makes scouts adds them up to 3 at tier 1, 6 at tier 2 and 10
from tier 3, and from tier 3 a cheap tier-1 aircraft or vehicle factory is
kept as a scout lab with up to twelve out. Two scouts in three watch the
enemy starts (their own when the match tells them, else every start not
the seat's, read from the map): up to two head for each, the one seen
longest ago first, each seen again at most once a minute. A scout has
the straight way at its speed twice over plus twenty seconds to reach its
point; a point it did not reach in time, or stopped short of, is left to
scouts of its movement class for ten minutes, and ships take only points
on the water (scout ships stuck at the shore trying to reach land). The
rest go to unexplored starts, then to grid cells the seat cannot see, unexplored
ground first, never where another scout is going.

**One map-wide radar.** Panopticon (Arm) and Shaper (Core) see 13 440
units, the whole map: once one stands or is going up, no more radar towers
are built (sonar still is). They hold 10 000 energy and 2 500 metal and
jam, so they used to count as storage and jammers too, and a seat in the
user's game raised twelve of them; now they are only radar.

**Radar and sonar spread out.** The first tower faces the enemy (a sonar
by the shore); each later one of the same kind goes to the explored
point round the base (400 to 1 400 units out, on land for radar, on
water for sonar) farthest from the towers of its kind, and never within
half its range of one (`radar: <name> at x,z`). Static jammers (Veil,
Shroud and their floating kin) are in the AI lists only of the advanced
construction hovercraft and submarine: a seat that never makes those
builders never builds a jammer.

**Army.** Units gather in front of the base and leave in waves once their
worth passes the tier's mark (3 000 metal to tier 1, 5 000 at tier 2,
20 000 at tier 3, 60 000 at tier 4, 120 000 above; a fifth less on the
Medium and Hard levels), or half of it when no wave left for five minutes and
eight units wait (armies of 20-30 units stood at home for the first
fifteen minutes). Patrols, attacks and step-backs are not ordered again
while the unit is still on the same one. Waves go for the nearest remembered enemy
building, a recent contact, or a start position nobody has looked at.
Waves stay together (user's rule): a wave that lost units and is down to
fewer than five joins the nearest wave out with five or more, and its
units attack-move to that wave's middle; within 700 units of it they take
the target again (their patrol to the middle would loop for ever: the
joined wave stood still on Seven Islands). With no wave of five out,
reduced waves join the largest of them when together they make five, else
they fall back to the rally point and leave with the next wave. A unit
that cannot get to the wave it would join falls back; a wave sent with
fewer than five that lost nobody goes straight on (small fresh waves
chasing the one ahead won no game on Seven Islands). Log: `wave N (K
units) joins wave M (...)`, `wave N down to K units: back to the rally
point`. A
small guard stays home, and when the base is hit, every factory builds and
the home army answers. Torpedo-only units (torpedo bombers too) are built
only when ships reach the enemy.

**The unit table.** What each unit shoots and how it keeps its distance
comes from `lua/unit_table.lua`, generated from the table `data/units.json`
at the top of the repository: threat level, priority targets, ignored
units, attack-only targets and tags for all 549 types.

**Range.** A skirmisher (`skirmisher`) steps back when an armed ground enemy
comes within half its ground reach, by four tenths of that reach. Mobile
artillery (`artillery`) walks out of the reach of any such enemy's weapons
that it could shell, and goes on firing at will. In a wave it does not walk
on with the wave's attack-move (user's game: Merls, Diplomats, Hydras and
the like fought in the front line): it fires at what its guns reach (up to
2 500 units) and otherwise keeps behind the front of its wave, the member
nearest the wave's target it can follow (ships follow ships), half its
reach behind it (200 to 700 units), moved at most every four seconds
(`artillery kept behind the front N` in the `distance:` line). A wave with
no such member goes on as before. The `artillery` tag covers the
rocket and missile launchers (Merl/Diplomat, Ranger/Hydra), Arbitrator,
Juggernaut, Demolisher, Overlord, Olympus, the missile submarines
(Deluge/Hammerhead, Abyssal/Vortex), the tier-4 ships and hovercraft
(Triumph/Sovereign, Armada/Anchorage, Liberator/Despot) and the tier-4
tanks (Avalon/Imperator). Frontliners close in. A
unit with an area weapon (`aoe`) moves away from own and allied ground units
in its blast (at most 400 units of it), waits to the side of the rally point
and goes on its own.

**Factory lanes.** The ground in front of and behind every finished factory
(not aircraft plants), 240 units past each end along the axis its units leave
by and 48 past its sides, is kept clear (user's game: factories blocked by
builders and units waiting by them; the rally point lay in the city's front
district, where the factories stand). The rally point, the spots units wait
on and are mended at, and the builders' parking keep out of it; every six
seconds idle units of the seat standing in a lane step out of its side
(`moved out of factory lanes N` in the `distance:` line).

**Base in danger.** When three own facilities (tag `facility`) fall within
1 600 units of the base in two minutes, or the commander is hit by anything
but an aircraft, every soldier in a wave comes home and joins the defence
(`base in danger (...)`, `base in danger: N units called home`). Bombers and
gunships come too; fighters stay on their patrols unless enemy aircraft are
among the attackers. No wave leaves until no armed enemy is in sight within
1 600 units of the base or the commander for twenty seconds (`base safe
after N s`).

**Escorts.** Mobile anti-air (`escort`) stays out of the waves and gets no
attack orders: it fires at will at aircraft in reach from where it stands.
Each escort is given to a wave out, the one with the fewest escorts for the
units of it the escort can follow (user's game: escorts stayed with the units
at home, or walked out of every ground gun's reach, far behind the
skirmishers, and enemy gunships tore the waves apart). It keeps 140 units
behind the nearest of them, 90 with enemy aircraft within 1 500, on the side
away from the army's target; with an armed ground enemy in reach it stands
260 units behind that unit, away from the enemy, and no further. With no
wave out it keeps behind the nearest own fighter of its kind, and with none
within 1 500 units it goes back to the rally point (there it still walks out
of the reach of ground guns). Units with anti-air on top of another role keep
that role.

Mobile radar and jammer units (tag `escort` on the unarmed ones: Marky,
Voyeur, Seer, Informer, Eraser, Spectre, Jammer, Deleter, Concealer,
Blotter, Oracle, Mystic, Escort, Phantom, Fibber; user's rule) escort the
waves the same way, seeing ahead of them and hiding them. Factories of the
top tier or the one below make one for every ten ground soldiers, at most
six, radar and jammer by turns (`intel escort: <name>`; the `army:` line
counts them, `radar/jammer escorts N`). Submarines follow ships.

**Fighters escort the waves** (user's rule). A fighter sent out with a
wave stays with it; one at home joins the wave with the fewest fighters
while that wave has fewer than one for every six of its ground units (two
at least). It patrols 150 units behind the wave's middle and goes for enemy
aircraft within 1 500 units of it. Enemy anti-air on the ground within 1 100
units that outweighs half the fighters there (threat levels counted) sends
it 700 units back behind the wave, away from those guns. With no wave out,
or with the base in danger, fighters stay with the home army. The `army:`
line counts them (`fighter escorts N (backed off M)`).

**Scatter.** Under shells and bombs (a shooter with the `artillery` or `aoe`
tag, a bomber, any weapon with a blast of 40 or more; a hit by an unseen
shooter counts when two units within 200 units are hit within three ticks)
the soldiers within 450 units of the hit move 180-300 units out from their
middle, each its own way with some chance in it, then fight on after five
seconds (user's rule). At most once in eight seconds round one place
(`scattered N` in the `distance:` line).

**Targets.** Each unit shoots only what its weapons can hit: anti-air
weapons at aircraft, other weapons at the rest, and the table narrows that
down. `attack_only` is a closed list (Lurker, Snake, Piranha, Shark,
Maelstrom and Megalodon only shoot `water` units). `underwater` among the
ignored always wins, so does an amphibious unit standing under water: a
target that dives is dropped, and not chased. An amphibious unit with no
water weapon cannot fire from under the sea, so it takes a target out on
the water only when there is dry ground within its reach of it, on its
side.
Otherwise a target on the unit's priority list is fair even if ignored, and
a tier on that list only orders targets. The same rules apply to radar and
sonar contacts, which have no type: a contact well above the ground is an
aircraft, one under the sea over sea floor is underwater (Hurricanes circled
a sonar contact, an underwater extractor, they could never bomb). Waves are
not sent to remembered underwater buildings, nor to where aircraft or
underwater units were seen. The engine's own target pick on an attack-move
lets ground weapons take low-flying aircraft (construction aircraft at
work), which they hardly hit: a unit without anti-air whose attack is on an
aircraft in the air gets the best ground target near it, else steps on
(`air chases dropped N` in the `distance:` line). Paralyzers ignore immune units with
all their weapons, and economy buildings (tag `economy`, user's rule: a
stunned generator or store loses nothing worth it). An area weapon never fires at a ground target with an own
or allied ground unit within its blast, half of the weapon's
`areaofeffect`. Paralyzers and area weapons hold fire and are given their
targets by the brain (a unit on hold fire picks nothing itself but obeys an
attack order).

A unit shoots first what its priority list names, in that order: hunters
(`hunter`: Piranha, Shark, Zephyr, Cormorant) start with `submarine`, static
artillery with commanders, decoys and the economy. Bombers go for anti-air
before their list, and look further for it. Without a list, commanders and
decoys come first, then threat level 4 and 5, level 3, anti-air, the economy
and the rest. Aircraft attacking a base pull back to the front of their own
base when the anti-air around them outweighs half their number (threat levels
counted), and sit out the next minute; bombers stay. While the seat has
strike aircraft (scouts do not count), its long-range guns fire at anti-air
in range first, seen or remembered, then follow their list. With nothing
seen or remembered in range a gun shells a radar or sonar contact only if
it is on the ground and has stood still for fifteen seconds (sampled every
three seconds, 96-unit squares): a Big Bertha shelled where moving blips
had been, empty ground by the time the shell came down. Log: `<gun> shells
<building>|remembered building|still contact at x,z`.

Gunships and bombers flee enemy fighters (user's rule): with more enemy
fighters within 1 400 units than own fighters there (threat levels
counted), they fly to the nearest own or allied anti-air within 5 000 units,
else home, and sit out the next minute (`aircraft flee enemy fighters: N`).

**Cloak.** Units that can cloak by order (`invisible` with a cost at rest:
decoys, Infiltrator, Parasite, Catalyst, Aquifer, Forge, Vault, heavy
reactors, Panopticon, Shaper) cloak one at a time while the energy store is
over 60 % and income pays for it, and all drop it under 20 %. A cloaked
unit is not hidden while it works or fights (engine,
`decloak_until_tick`): building holds the cloak off 10 seconds, repairing
5, reclaiming 30, firing 20, and any enemy within its `mincloakdistance`
(60 for commanders and decoys) while it is near. The cloak hides nothing
from radar either. So a commander or decoy that builds or fights is seen.

`kamikaze` units (crawling bombs, Tick, mines) are in no AI build list, so
the brain cannot make them.

A unit keeps its target for at least ten seconds (from the order) before it
looks for a better one, unless the target dies, leaves its sight or its
reach (user's idea, for speed: the search for every unit every three seconds
was most of the army's cost in big fights).

**Paths.** A soldier whose path failed waits thirty seconds before its next
attack-move: ships sent to a point they cannot reach asked for the path again
every step. Each minute the seat log counts the step-backs, the cloaked
units, and the targets kept and searched (`distance: ...`).

**Air raids.** Four or more enemy aircraft that hit the ground, within
600 units of each other and of own or allied ground units, are a swarm.
Own ground units without anti-air near one fall back to the nearest
anti-air (mobile or a tower, own or allied) within 2 000 units for ten
seconds, and every fighter of the seat goes for the raiders (`air raid
(n raiders): a units to anti-air, b fighters sent`). Factories keep at
least three mobile anti-air units in the army, one more for every ten
other ground units, so every group that leaves has some. Until enemy
aircraft are seen, at most ten escorts stand (user's rule; static anti-air
is not limited).

**Orders and speed.** A unit's damage events are read at most every ten
ticks (a unit under fire is hit many times a second). An attack order is given again only for a new
target, when the unit dropped the old one, or after twelve seconds (each
order sends the unit to the path search). Targets are picked from a grid
of the enemies in sight built once a tick, and the seat's own units are
listed once a tick: a 30-minute match of two Fast Tech seats on Core
Prime ran in 193 s instead of 251 s.

**Shields and charge fields.** From tier 3, beside each heavy reactor
(tier-3 power: Heavy Fusion, Anti-Matter) and long-range gun, builders
put a shield generator (Aegis, Corona) and a charge field emitter
(Obelisk, Monolith) within 350 units, when the spare energy income is
half again what it burns (a shield takes 8 000 a second) and the income
pays for it in three minutes (`booster: <name> beside <building>`).
They do not switch on when built: they are on while the energy store
holds a fifth, off below a twentieth.

**Long-range artillery.** From tier 2 the builders put up long-range
guns toward the enemy: one at tier 2, three at tier 3, five at tier 4,
six above. Each gun is the kind the seat has fewest of, the cheapest
first, among those the income pays for, metal and energy, within two
minutes (five from tier 4) plus a third of the stores: so Big Bertha or Intimidator comes first, then Vulcan or
Buzzsaw, then Armageddon or Dictator, and the B.F.G. at tier 5. The
brain aims them, as they rarely see their targets.

**Allies** (user's rule). When a live ally's base is under attack (armed
enemy units whose threat levels add up to 8 or more within 1 600 units of
the ally's start) and the seat's own base is not in danger (no emergency,
fewer than five armed enemies near it), half of the army goes to defend
it: the units nearest that base, from home and from the waves, that can
get there (`ally base attacked at x,z (threat N): M of K units go to
defend it`). They fight what is near them there, else attack-move to the
nearest enemy by the ally's base; the other half goes on with the waves.
They come back once a rescuer has reached the ally's base (within 1 600
units) and no such enemy has been seen there for 30 seconds, the ally
died, or the seat's own base is in danger (`ally base at x,z: safe, N units
back`). The quiet counts only from their arrival: in the user's Caldera's
Rim game they were called back after 24-54 seconds, 9 000 units short of
the player's base, and never fought there. With none arrived they keep
going for up to four minutes from when they were sent (`safe, rescuers
never got there`); new rescuers go at most once a minute when all of them
fell. The rule before it looked for enemies among any allied units, so in
the user's 4-seat game it mostly answered the ally's own waves in the
enemy base, and only with the units left at home, while the ally's base
was razed.

**Aircraft repair.** Once the seat flies four attacking aircraft its
builders put up a repair pad, one for every four up to ten, right after
the anti-air in their order while pads are short (a pad mends
one aircraft at a time); with twelve or more the factories also make
carriers (mobile pads that can reach the enemy), one for every sixteen.
An aircraft below half health is sent on a patrol to the nearest pad: a
patrolling aircraft under three quarters health lands on a pad within
3 840 units by itself (the engine's repair retreat, which an attack far
from home never triggers).

**Commander.** The commander opens with an extractor, the first lab, then
more extractors and power, and keeps to the base; it walks out only to see
deposits within 1 200 units. Nothing it is told to build, help or guard may
lie more than 1 400 units from the base (900 was too tight): such an order is dropped and that
task rests for twenty seconds (`leash: commander <task> at x,z dropped`).
With metal piling up it adds a factory before guarding one (it used to
stand guard at the tier-1 lab).
Its wide search for a lab site keeps to sites within 900 units and runs
on its own clock, so a search of its never holds the other builders off
(on Ring Atoll a Shipyard was ordered thirteen times by the commander,
dropped each time, while the construction kbots that could build it
waited for the next search). The base is the middle of the seat's
buildings within 1 500 units of the start, extractors left out (far
deposits used to drag it, and the commander with it, a thousand units
away). With metal piling up from tier 1 it helps the
next lab's frame, then the factories (they are short of build power); with nothing
of its own to build it helps what goes up at the base, then the factories,
and looks for work again every fifteen seconds. It walks back toward the
middle only when far away, and when badly hurt. Below 75 % health up to
four builders come to repair it: it walks back to the base, out of the
fight (`commander walks home for repair`), and waits there until mended
(95 %) before it works again, unless danger sends it running. With no
other builder left it works on.

**Base lost.** Once three quarters of the metal the seat ever had in
finished buildings is gone (and it had 3 000 or more), the commander
leaves for the start of the nearest live ally and stays there
(`commander leaves for ally at x,z`). With no ally left it stays, stops
running from danger and defends what remains (`base lost, no ally`).

**Units fire at will.** Units take the stance of the factory that made
them, and armed factories hold fire (below): every armed mobile unit
but the careful ones (paralyzers, area weapons) is set to fire at will when
finished (ships stood under fire without answering).

**Targets are kept.** A unit keeps the target it shoots while it stays in
sight within half again the reach, unless something of higher priority
shows up. A target of priority 3 or more (anti-air, threat level 3 and up,
commanders) that slips into the fog is chased to where it was last seen,
on an attack-move, for up to forty seconds, unless something of higher
priority is in sight.

**Factories hold fire.** Some of Escalation's factories carry a special
weapon (weapon3) that does no damage and only turns the way their units
come out; every armed factory is set to hold fire once it is finished.

**Emergency repairs.** While the base is under attack (an alarm within
the last minute), buildings worth 5 000 metal or more below half health
get three builders each, who drop what they do. Builders and decoys on an
emergency repair never run, under fire or not (user's rule). The commander
takes part too, for what lies within 900 units of the base, when it is not
running nor waiting to be mended; hit while at it, it drops the repair and
runs (`commander leaves an emergency repair under fire`).

**Free repairs** (user's rule). A builder with nothing else to do mends
the most hurt own unit within 700 units, whatever its health (below 98 %),
at most two builders on one. A medic with no patient mends a hurt unit
within 800 units, and near the base (1 500 units) also a damaged facility,
static defence or economy building it sees within 800. The `army:` line
counts them (`free repairs by builders N, by medics M`). These repairs
come before the spare-time tasks, and while metal is in excess before the
new factories, the metal storage and helping the factories (user's rule:
first mend, then spend).

**Repairs of units** (user's rule). Every veteran (its kills reach the
first veteran level of its type: the mod's `VeterancyThresholds`, kept in
the table as `veteran_kills`, else the engine's 5) and every unit worth
5 000 metal or more falls back below half health and waits until mended
to full health (100 %) before it fights again. Aircraft go to repair pads
instead. Where it goes:

1. To a **field medic** when one is free (fewer than three patients, not
   hurt itself), can reach it, is within 2 500 units and nearer than home.
   The unit walks to the medic, the medic repairs it, and once mended it
   rejoins the waves (`repair: <unit> to medic <medic> N units off`).
2. Else **home**, when home is within 2 500 units and some builder or
   medic could come to mend it (`repair: <unit> home from N units`).
3. Else it **fights on** (`repair: <unit> fights on`) and is weighed again
   on each hit and every army step, until a medic comes or it dies.

A unit worth 5 000 metal or more below a quarter of its health (user's
rule: expensive units died far out with no medic near) never fights on: it
leaves its wave and goes home whatever the distance (a free medic nearer
than home still takes it), and waits there until fully mended, with no
three-minute limit (`repair: <unit> retreats home from N units`; the
`army:` line counts them, `retreats under 25% N`).

At home, within 900 units of the base, two free builders (idle or
parked, not at work on a frame or a walk) mend each. Ships, and any unit
that cannot get to the base, wait on the water by it (within 1 600 units).
One that stands idle short of its spot (a failed path stops it) is sent
again and again, from the third try to a point halfway home when home is
over 1 200 units off; it no longer rejoins the army after three tries (a
Penetrator in the user's game turned home and was back on patrol seconds
later). The water spot is taken only on a sure no from `map:reachable`,
not on a deferred answer. One left unmended three minutes goes back to
the army. The seat log ends each case with `mended after S s`, `left
unmended after S s` or `lost after S s`. The three minutes count from the
last gain in health (a Behemoth mended by one Necro gains slowly and was
let go half mended), and a unit at 0 % is not sent (the killing hit comes
as damage too).

**Field medics** (tag `repair`, user's rule): mobile units that repair
but are no construction units: scavengers Flea, Mite, Wisp, Toad;
resurrectors Rector, Necro, Siren, Kraken (Shaman and Heretic have no
builder in the AI lists); S.P.O.T. and Mechanic; the carriers Angler,
Refuge, Colossus, Hive, Expedition, Halcyon, Atlantis, Nexus, Armada,
Anchorage. Decoy commanders carry the `repair` tag too (user's rule): they
stay builders, and take patients as medics do when they are free of an
emergency repair, their own mending and running; while they have patients
the builders' tasks leave them be, and they do not run. Aircraft carriers (Condor, Singularity) are no medics: they
cannot keep pace with a ground wave, and the engine lets only units with
`canreclamate` repair (Singularity has none). Medics are no builders for
the builders' tasks. With 8 ground soldiers a seat wants one medic, one
more for every 20, at most 4. The factory making it is the one that makes
the most mending (work time) for its metal, up to 2 000 metal, of a
kind that gets to the enemy; with carriers allowed (3 400 metal) the
Seven Islands seats spent 12 000 metal on them and drew games they used
to win (log `medic: <name>`). While waves are out the medics wait 900 units
behind the front (the attackers at least 70 % as far from home as the
farthest), further back 400 at a time while a known enemy gun reaches the
spot; else at the rally point, on a short patrol (a patrolling builder
mends what it passes). A medic gets a new order only when its spot moved
500 units or it stopped (a Necro given a new path every few seconds
hardly left the base). A medic below half health goes home for repair
and its patients are weighed again. The `army:` line each minute gives
units falling back, sent, sent to medics, fought on, and the medics.

Builders below half health go home too, even off a frame
they were alone on, and take no work until mended (`builders home for
repair: N`); only while another builder could mend them, for at most two
minutes. From tier 3 the builders put up the
commander upgrade building (Arm's Research Facility, Core's Upgrade
Center) right after the next lab. It runs from any enemy
commander or decoy within 1 100 units: two commanders D-gunning each other
both die.

**Decoys.** Decoy commanders keep out of fights as the commander does:
they run from the same dangers (more than eight tier-1 or five tier-2
enemies, any tier 3 or heavier) and from any enemy commander or decoy
within 1 100 units, but aircraft never move them. A decoy on an emergency
repair (the commander or a large building) never runs, and decoys are
picked first for those repairs (`decoy flees from x,z`). Decoys take the
underwater deposits first (out to 4 000 units): land builders cannot
build underwater extractors; the water builders (hovercraft, ships,
seaplanes) take them right after their frames (`underwater extractor at
x,z by <builder>`).

**Builders in danger.** Builders run from the same dangers, and from
anything that hits them (inside the base, within 800 units of its middle
where the defences stand, a hit alone sends them away only below half
health): back to the base when it lies away from the
threat, else 700 units straight away from it; they work again after eight
quiet seconds. A walk they were on is given up and its spot set aside for
two minutes. Aircraft count only once they hit (`builders flee: N`).

**Salvage.** When a store falls below a fifth (where the engine's own
patrolling builders start reclaiming), wrecks near a builder come before
new extractors and power: the nearest known wreck within 1 200 units
(every wreck the seat saw left within 3 000 of the base, worth half the
unit's cost), away from enemies, up to three builders at a time
(`salvage wreck at x,z`). With no wreck known, a crowded block nearby
(rocks and trees; the API gives no feature positions) is patrolled, and
the patrol reclaims what it passes (`salvage sweep at x,z`).

**Storage.** From tier 2, when a store sits full and the income would fill it again
within a minute or so, builders add metal storage (first) or energy
storage, until the stores hold about two minutes of income; for metal
at most 2 000 plus twenty seconds of income, so a large late income is
spent rather than stored.

**Ground defences.** Towers that hit ground units (Sentinel/Gaat,
Guardian/Punisher, Annihilator/Doomsday Machine, Orion/Viper, Toaster,
Immolator, Warden, Bastion and their kin; not anti-air, long-range
artillery, nukes, mines or upgrades). The seat wants 2/4/8/12/16 of them at
tiers 1-5, one more for every four economy buildings and facilities within
2 500 units of the base, up to twice the tier's number. Before, every armed
building counted (the many anti-air towers filled the count) and at most four
were wanted, so hardly any went up. The kind owned least is built first, the
heaviest among those (threat level, then the dearest), out of what a
minute of income pays for; the light L.L.T. only when nothing heavier is
affordable. Before, the cheapest came first and filled the count, so the
Annihilator, Doomsday Machine, Bastion and Warden were never built (user's
game). Towers on the water (Harpoon/Urchin, Moray/Lamprey, the floating
guns) have their own count when the base has water by it: 2/3/4/6/8 at
tiers 1-5, by the shore; with both short, the one further behind its count
goes first. Each goes by the economy
building or facility with the most worth of such buildings within 500 units
for each tower already guarding them (`defence: <name> by x,z`). The
`defence:` line each minute counts them (`ground N (on water M)`).

**More factories.** With metal and energy to spare and the next lab not
going up, builders add factories of the top tier or the one below, up to
three (Hard) or four of each, never while energy is short and never past
three times that in all. From tier 2, if the seat has no air factory, the first extra
factory is one (user's rule: aircraft are useful on any map, and with the
enemy across water the line order never chose one): the highest tier the
builder can put up, a seaplane platform on a map that is mostly water
(`air factory: <name>`). The seat's best air factory goes on making
aircraft (60 % of its turns) when it falls a tier behind, and is never
reclaimed for room.

**Metal in excess** (user's rule: metal that sits full must be spent, and
new facilities are then the goal). With the metal store over 85 % for 30
seconds, new factories come before the economy tasks for every builder
(`another factory: <name> (metal in excess)`), one every 20 seconds
instead of 60, while the next lab goes up too (its frame keeps its own
crew), with the energy store over a quarter, and up to six factories past
the usual caps (per tier and in all). No new extractors then, nor
underwater ones but by the decoys. Then metal storage of the seat's tier (else the
highest there is), one every 30 seconds, while the stores hold less than
four minutes of income (20 000 at least) (`storage: <name> (metal in
excess)`). Then the builders help the factories, spread over them: the
busy factory of the top tier (else any) with the fewest helpers, at most
four on one, never while energy is short. The `status` line ends with
`metal in excess true|false, helping factories N`.

## Engine limitations

What the brain ran into in Open Annihilation 0.8.11 that looks like a
limit or a fault of the engine or its brain API. Each item says what was
seen and how; whether it is a fault is for the engine's author to judge.

1. **`category` empty for the last unit types.** `units[i].category` is
   an empty list for every type from index 512 on (Lua, 1-based; engine
   type 511 on); every other field of those records reads fine. With
   Escalation that is 38 types, among them CORVP (Vehicle Plant),
   CORWIN, CORUWMEX, CORUWMS, CORUWMOHO, CORVROC, CORVIPE, CORVAMP,
   CORVENG, CORVAULT, CORZIG. `push_categories` (`src/sim/brains/src/
   lua_defs.cpp`) reads the categories from `Match::unit_definition(type)`
   (`tick_ai_builders.cpp`), which is null when `type >= input_.fields.
   size()`: the fields seem to hold only 511 types. Seen with a probe
   brain printing `#units[i].category` for every type (549 types, first
   empty 512, last 549). A brain that reads tiers from `LEVn` loses
   those types (Core lost its Vehicle Plant); this brain works round it.
   Likely related: `src/data/defs/include/oa/data/defs/categories.hpp`
   keeps category masks 512 type ids wide, as 3.1c does, and drops type
   ids 512 and above, so those types belong to no category in the game
   either (targeting categories such as `NOTAIR` may miss them).
   In a 4-seat game on Flooded Glaciers the engine also reported
   `simulation error: match tick 23743: runtime type has no FBI
   definition` (`Match::fields`, `match.cpp`): a unit whose type has no
   definition in the runtime table, probably one of these types (Core
   builds CORUWMEX, CORUWMOHO, CORVP there). Units of these types are
   built and finish (CORVP, CORVROC seen in test matches). The same line
   came in the user's later games (8Islands tick 89 491, Metal Isles
   ticks 57 303 and 57 605; 4 seats, all Fast Tech); the match goes on.
2. **What a brain may build is the AI table, not the players' menus.**
   `game.build_list` is `[CANBUILD]` of `gamedatE/SIDEDATA.tdf` plus the
   `downloadsE` menus, cut at `limits.build-list-entries` (36); the
   `guiE` menu pages are not read, and other orders are refused
   (`not_buildable`). With Escalation no brain can build nuke silos,
   anti-nukes, tier-1 radar, and the advanced kbot builders list no
   factory. Escalation also blanks its `downloadsE` entries for the AI
   (`UNITMENU=BLANK`). Possibly by design (the built-in AI has the same
   list); a brain option to use the full menus would lift it.
3. **Stockpile rounds cannot be ordered.** A stockpile weapon fires rounds
   the unit builds from a build-list entry whose name holds `MAKENUKE` or
   `MAKEANTI` (`stockpile_round`, `tick_orders.cpp`). No AI list holds
   them, and the mobile anti-nukes (Scarab, Hedgehog) are not builders
   at all, so a brain's stockpile units never get a round.
4. **`game.build_list` holds fewer entries than the table.** The lists
   came back with 31 entries (`build_list_cap` 37) where `[CANBUILD]`
   plus `downloadsE` hold 36 or more; the entries missing are the
   `*_C`, `*CHEAT` and `*_L_70/50/30` names of the table. Maybe types
   the mod does not define; worth a look.
5. **`map:reachable` is optimistic and answers no from a blocked cell.**
   Without full awareness cells never seen count as open (`sight_pass`,
   `lua_map.cpp`), so only its no can be trusted; and from a position on
   a blocked cell (a builder beside a building or in its factory) it
   answers no even when the way is open. `map:route` reads the real
   movement map but costs tens of milliseconds on a large map, and a
   turn over 250 ms stops the seat; `os.clock` is not available to time
   it.
6. **Help on a finished factory never ends.** `unit:help` on a factory
   turns into `Follow_Ground` once the factory's frame is up, a guard
   with no end; on a factory turning out units `HelpBuild` lasts as long
   as the factory works.
7. **No direct landing order.** A brain cannot send an aircraft to land
   on a repair pad: `guard` gives `VTOL_Follow`, `load` `VTOL_Pickup`;
   only the engine's own repair retreat (below 75 %, on a patrol or an
   attack pass, pad within 3 840) lands it.
8. **No feature positions without full awareness.** Rocks and trees are
   not in the API, so a brain cannot reclaim them except by patrolling
   ground and letting the engine's patrol reclaim what it passes.
   `onUnitDestroyed` gives a `wreck` for only part of the deaths.
9. **`brain.place` stops after 4 096 cells,** a radius of about 500
   world units, whatever radius is asked.
10. **A failed path leaves its move at the head of the queue.** The unit
    is not free again until the brain stops it (`onPathFailed`).

11. **No resurrect order.** The engine runs resurrection (ground mission
    `resurrect`, kind 37, for units with `canresurrect`), but the unit
    methods offer no `resurrect`, and `reclaim` on a wreck consumes it.
    A brain cannot raise wrecks with Escalation's Rector, Necro and their
    tier-3 kin; this brain uses them as builders.
12. **`map:reachable` is costly on a large map.** On Icy Bergs (99 %
    water, about 13 000 world units across) a few hundred calls in the
    first fifteen seconds cost about 2 s of real time per seat, more
    than `map:route` for the same pairs; four seats made the game stall
    at the start. The brain now asks routes only and caches its
    `map:reachable` answers.
13. **`map:route` answers nil at its cap as for no way.** Past 1 048 576
    expanded cells it gives up with the same nil as two places that cannot
    meet, so on a larger map (8Islands, 1 638 400 cells) a nil means little
    across open ground or sea. There the brain asks `map:reachable`, whose no
    settles it, and after its yes a coarse map of land and water decides. A
    separate answer for "search gave up" would remove the guess. Ships,
    hovercraft and sea-floor walkers going more than 3 000 units are judged
    on that coarse map alone there: their long searches cost about 2.3 s per
    seat at the start of an 8Islands game, the lag of some ten seconds the
    user saw with eight seats. On such a map that is mostly sea (60 % or
    more) a land class (`TANKS*`, `KBOT*`) is not routed where the coarse map
    says no: from an island, shallow-water tanks searched the whole million
    cells, forty routes a seat on Seven Islands (map line at 8-12 s before,
    under 2 s now). A tick asks at most 24 fresh `map:reachable`
    questions, of at most four movement classes (the engine rebuilds the
    regions of every class past four in a tick); past that the answer is
    "not now" and the builder or scout tries again later: seats stopped in
    builders, army and scouts on Seven Islands and 8Islands without it.
    Scouts send at most two a tick and their reach
    tests are cached, as on that map each new movement class in a turn
    rebuilds its regions (the engine keeps four a tick).

## Files

| File | What it does |
| --- | --- |
| `oabrain.yaml` | Manifest: Escalation only, three levels, no full awareness. |
| `brain.lua` | Hooks and the once-a-second turn. |
| `lua/catalog.lua` | Unit types sorted into roles, tiers and build lists. |
| `lua/unit_table.lua` | Threat, target lists and tags per type, generated from `data/units.json`. |
| `lua/world.lua` | The seat's units, base, tier and memory of the enemy. |
| `lua/economy.lua` | Income goals, what is short, metal spots, maker switching. |
| `lua/terrain.lua` | Water, reach of the enemy, and the order of the lines. |
| `lua/city.lua` | The base grid, streets, factory blocks and adjacent families. |
| `lua/tech.lua` | The tech line planner, the race and lab reclaiming. |
| `lua/builders.lua` | What every builder and the commander does next. |
| `lua/factories.lua` | What every factory makes, and the scout lab. |
| `lua/army.lua` | Rally, waves and defence. |
| `lua/scouts.lua` | Where scouts go. |
| `lua/util.lua` | Shared helpers. |

The seat log (`logs/brains/seat-N.log` in the game's data folder) gets a
status line every minute: tier, goal, stores and income, and unit counts.

## Checking

```sh
oa-tool brain check fast-tech --game-dir /path/to/totala \
  --mod "/path/to/Open Annihilation/Mods/escalation"
open-annihilation --headless-check --game-dir /path/to/totala \
  --mod-dir "/path/to/Open Annihilation/Mods/escalation" \
  --brain-match ./fast-tech,builtin --brain-levels hard,hard \
  --brain-map "Painted Desert" --seed 4242 --match-ticks 54000
```

## Licence

GPL-3.0-only, see `LICENSE`.

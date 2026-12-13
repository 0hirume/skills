# Worked example: snare trap

A complete design for one feature, following the [design template](skill://ecs/references/design.md). Decisions in section 9 are the user's; this example picks one option for each so the rest of the design can follow.

## 1. Behavior

- A player places a snare from their inventory on the ground in front of them. A player can have three snares placed at once.
- A snare arms two seconds after placement.
- When a character other than the owner steps within an armed snare's radius, the snare springs: the character is rooted and bleeds every second.
- The victim struggles by pressing an input. Each press adds progress, progress decays over time, and full progress frees the victim.
- Another player can free the victim by holding an interact prompt for three seconds.
- The owner can disarm an armed snare, returning it to their inventory.
- Once its victim is free, a sprung snare is spent and vanishes thirty seconds later. An unsprung snare decays ten minutes after placement.
- Armed snares are hidden from everyone but their owner.

## 2. Entities

| Noun                                                              | Kind                         | Reason                                            |
| ----------------------------------------------------------------- | ---------------------------- | ------------------------------------------------- |
| Snare                                                             | entity                       | Own lifetime, own data, many share the same logic |
| Snare kind: radius, arming time, bleed, struggle tuning, lifespan | content row                  | Never changes at runtime                          |
| Character                                                         | entity                       | Already exists                                    |
| Owner, victim, rescuer                                            | relationships                | Roles of existing entities                        |
| Struggle progress                                                 | component on the snare       | Property of a sprung snare                        |
| Rescue progress                                                   | component on the snare       | Property of a sprung snare being rescued          |
| Bleed damage                                                      | change in the health mailbox | Health owns health                                |

## 3. Relationships

| Relationship | From → to      | Cardinality      | When the target is deleted                       | Targets alive at once            |
| ------------ | -------------- | ---------------- | ------------------------------------------------ | -------------------------------- |
| `OwnedBy`    | snare → player | one              | `Delete`: the owner leaving removes their snares | players                          |
| `SnaredBy`   | victim → snare | one, `Exclusive` | `Remove`: deleting the snare frees the victim    | snares, at most three per player |
| `RescuedBy`  | snare → player | one, `Exclusive` | `Remove`: a rescuer leaving abandons the rescue  | players                          |
| `SnareState` | snare → state  | one, `Exclusive` | none                                             | four state entities              |

`SnaredBy` lives on the victim, so the victim side is the truth. That gives two cells for free: a character can be caught by only one snare, and deleting a snare frees its victim. The snare learns that its victim disappeared through a removal signal that pushes the snare onto the feature's release queue, which Release drains.

## 4. Components

On the snare unless stated otherwise:

| Component                       | Data                                              | Written by                     | Read by                   | Shape                                    | Replicated to | Saved     |
| ------------------------------- | ------------------------------------------------- | ------------------------------ | ------------------------- | ---------------------------------------- | ------------- | --------- |
| `Snare`                         | kind key                                          | Place                          | every snare system, views | component                                | audience rule | yes       |
| `Placed`                        | `{ read position: vector, read at: number }`      | Place                          | Spring index, save        | component, never changes                 | audience rule | yes       |
| `SnareState` pair               | `Arming`, `Armed`, `Sprung`, `Spent`              | Place, Expire, Spring, Release | index, audience, views    | exclusive relationship                   | audience rule | as placed |
| `Due`                           | time of the next timed transition                 | each transition                | Expire                    | field                                    | nobody        | no        |
| `Struggle`                      | `{ read progress: number, read updated: number }` | Spring, Struggle intent        | Release, views            | component while sprung                   | everyone near | no        |
| `NextBleed`                     | time                                              | Spring, Bleed                  | Bleed                     | field                                    | nobody        | no        |
| `RescuedBy` pair, `Rescue`      | rescuer; `{ read started: number }`               | Rescue intent, Release         | Release, views            | relationship and component while rescued | everyone near | no        |
| `SnaredBy` pair, on the victim  | snare                                             | Spring, Release                | capabilities, views       | relationship                             | everyone near | no        |
| `Snapped`, on the victim        | `{ read snare: jecs.Entity }`                     | Spring                         | quests, effects           | event component                          | everyone near | no        |
| `Freed`, on the victim          | `{ read by: jecs.Entity? }`                       | Release                        | quests, effects           | event component                          | everyone near | no        |
| `PredictedPresses`, client only | `{ read presses: number, read base: number }`     | Press Struggle                 | views                     | client-only component while sprung       | nobody        | no        |

The snare feature owns one singleton, `ArmedGrid`, a map from cell to armed snares.

`Struggle` stores progress and the time it was computed. Current progress is a pure rule, `max(0, progress - decay * (now - updated))`. Decay needs no per-frame writes and no replication traffic; server and client compute the same value from the same record.

## 5. State machines

**Snare**: `Arming` → `Armed` on its deadline, `Armed` → `Sprung` when triggered, `Sprung` → `Spent` when the victim is free or gone, `Spent` → deleted on its deadline. `Armed` → deleted on disarm or decay.

The approach is an exclusive relationship: transitions are rare, the trigger index and the replication audience filter by state, and two states at once must be impossible.

**Activities**: the game uses the activity slot from the optional patterns. Springing appends a high-priority `Snared` request to the victim's activity mailbox, which replaces whatever the victim was doing. Rescuing appends a `Rescuing` request for the rescuer; if the slot later holds anything else, the rescue is abandoned.

## 6. Systems

Server:

| System          | Phase    | Trigger                      | Reads                                            | Writes                                                                                  |
| --------------- | -------- | ---------------------------- | ------------------------------------------------ | --------------------------------------------------------------------------------------- |
| Place Snares    | `First`  | intent                       | inventory count, placed count, placement raycast | new snare entity; consume item through the inventory mailbox                            |
| Struggle Snares | `First`  | intent                       | `SnaredBy`, `Struggle`                           | `Struggle`                                                                              |
| Rescue Snares   | `First`  | intent                       | `SnaredBy`, `RescuedBy`, rescuer range           | `RescuedBy`, `Rescue`; `Rescuing` request in the rescuer's activity mailbox             |
| Disarm Snares   | `First`  | intent                       | `OwnedBy`, `SnareState`                          | delete snare; return item through the inventory mailbox                                 |
| Spring Snares   | `Update` | every frame                  | `Position`, `ArmedGrid`                          | `SnareState`, `SnaredBy`, `Struggle`, `NextBleed`, `Snapped`; `Snared` activity request |
| Expire Snares   | `Update` | `Due` passed                 | `Due`, `SnareState`                              | `Arming` → `Armed`; delete spent and decayed snares                                     |
| Bleed Snares    | `Update` | sprung snares                | `NextBleed`                                      | health mailbox; `NextBleed`                                                             |
| Release Snares  | `Update` | sprung snares, release queue | `Struggle`, `Rescue`, rescuer's activity slot    | remove `SnaredBy`; set `Spent`, `Due`, and `Freed`                                      |

`ArmedGrid` is kept in step by one consistency module from signals on `SnareState`. Disarm in `First` runs before Spring in `Update`, so a disarm and a trigger in the same frame resolve as a disarm. Spring and Expire run in the order the feature lists them. `Snapped` and `Freed` are read by quests and effects in `PostUpdate`, and the events feature removes them after `Last`.

Client:

| System         | Phase        | Writes                                                                                                                               |
| -------------- | ------------ | ------------------------------------------------------------------------------------------------------------------------------------ |
| Press Struggle | `PreUpdate`  | fires the `Struggle` intent for each press of the struggle action; adds to `PredictedPresses`, reset when a newer `Struggle` arrives |
| Show Snares    | `PostUpdate` | snare models built from replicated snares, destroyed when they leave                                                                 |
| Snap Effects   | `PostUpdate` | sound and effects from replicated `Snapped` and `Freed` event components                                                             |

## 7. Interruption matrix

| State              | 1. Entities disappear                                                                    | 2. Actor leaves                           | 3. Resource claimed                                                                     | 4. Activity cancelled                                                       | 5. Space changes                                         | 6. Bad or late input                                              | 7. Save mid-state                |
| ------------------ | ---------------------------------------------------------------------------------------- | ----------------------------------------- | --------------------------------------------------------------------------------------- | --------------------------------------------------------------------------- | -------------------------------------------------------- | ----------------------------------------------------------------- | -------------------------------- |
| Arming             | Owner deleted: snare deleted by cleanup                                                  | Owner leaves: saved, then deleted         | none                                                                                    | none                                                                        | Placement in a safe zone refused                         | Duplicate place intents: cooldown and count check                 | Saved as placed                  |
| Armed              | Owner deleted: snare deleted                                                             | Owner leaves: saved, then deleted         | Overlapping snares: the nearest armed snare wins; a character already snared is skipped | none                                                                        | Teleports skip the snare                                 | Disarm and trigger in one frame: disarm wins by phase             | Saved as placed                  |
| Sprung             | Victim gone: signal queues the snare for release. Snare deleted: victim freed by cleanup | Owner leaves: snare deleted, victim freed | A second snare never catches a snared victim                                            | Victim's activity replaced by `Snared`; other forced activities by priority | Victim drifts beyond tolerance: pulled back to the snare | Presses after release ignored; presses above the rate cap dropped | Not saved; the victim loads free |
| Sprung and rescued | Rescuer deleted: `RescuedBy` removed by cleanup                                          | Rescuer leaves: rescue abandoned          | A second rescuer refused while `RescuedBy` exists                                       | Rescuer's activity lost: rescue abandoned                                   | Rescuer out of range: rescue abandoned                   | Rescue start after release refused                                | Not saved                        |
| Spent              | Owner deleted: snare deleted                                                             | Deleted with owner                        | none                                                                                    | none                                                                        | none                                                     | Disarm of a spent snare refused                                   | Not saved                        |

## 8. Boundaries and seams

**Authority**: the server decides springing, release, rescue, and damage. The client predicts its own presses. Presses above twelve per second are dropped.

**Network**:

- Intents: `Place { kind, position }` with `kind` as an enum, `Struggle` with no payload, `Rescue { snare, holding }`, `Disarm { snare }`. Snare ids are server ids checked against ownership and range.
- Events: `Snapped { snare }` and `Freed { by }` are event components on the victim, replicated to players near it.
- Audience by state: the snare's ids declare a function audience. A snare in `Arming` or `Armed` replicates only to its owner; once `Sprung` it replicates to everyone near it. `Struggle`, `Rescue`, and `SnaredBy` replicate to everyone near.

**Persistence**: the snare feature's saved section stores the owner's snares in `Arming` or `Armed` as `{ kind, position, placed_at }`. On load each is recreated in `Arming` with its remaining lifespan measured in server time; expired ones are dropped. Sprung and spent snares are consumed and never saved.

**Roblox seams**:

- Snare models are built on the client from replicated data, so streaming affects only what the client draws.
- The server raycasts placement against its own terrain.
- The characters feature mirrors `Position` in `PostSimulation`; Spring reads it in `Update`.
- Victims are client-owned. The owning client roots itself from the replicated `SnaredBy`, and the server pulls the character back to the snare when it drifts beyond a tolerance.

**Interface**:

- Victim: a struggle meter and the struggle action's key hint. Presses come from the struggle `InputAction`, which also provides the touch button.
- Rescuer: hold progress on the prompt.
- Owner: placed count out of three, and outlines on their hidden snares.
- The snares mount creates sync readers for the struggle and the predicted presses and passes them to the meter; the scheduled sync system refreshes them.

## 9. Decisions

| Decision                          | Options                                                                                   | Chosen here                                      |
| --------------------------------- | ----------------------------------------------------------------------------------------- | ------------------------------------------------ |
| Owner caught by their own snare   | yes; no                                                                                   | no                                               |
| Overlapping snares                | nearest wins; first in iteration; both, by stacking                                       | nearest wins                                     |
| Rooting a client-owned victim     | server takes network ownership; client roots itself with drift validation; server anchors | client roots itself                              |
| Visibility of armed snares        | everyone; owner only; owner and party                                                     | owner only                                       |
| Owner leaving with a sprung snare | snare deleted, victim freed; snare persists until release                                 | snare deleted                                    |
| Kill credit for bleed deaths      | snare owner; nobody                                                                       | snare owner, through the mailbox change's source |
| Expired snares on load            | dropped; refunded to inventory                                                            | dropped                                          |

## Code sketches

Declarations in `shared/snares/components.luau`, against the game's world. `declare` stands for the project's declaration helper, which creates an id and names it:

```luau
const world = require("../world")

const Snare = declare.component<<snares.Kind>>(world, "snares.Snare")
const Placed = declare.component<<snares.Placed>>(world, "snares.Placed")
const Struggle = declare.component<<snares.Struggle>>(world, "snares.Struggle")
const SnaredBy = declare.tag(world, "snares.SnaredBy")
const SnareState = declare.tag(world, "snares.SnareState")
const Arming = declare.tag(world, "snares.Arming")
const Armed = declare.tag(world, "snares.Armed")
const Sprung = declare.tag(world, "snares.Sprung")
const Spent = declare.tag(world, "snares.Spent")
const Snared = declare.tag(world, "snares.Snared")
const Rescuing = declare.tag(world, "snares.Rescuing")
const Snapped = declare.component<<{ read snare: jecs.Entity }>>(world, "snares.Snapped")
const Freed = declare.component<<{ read by: jecs.Entity? }>>(world, "snares.Freed")

world:add(SnaredBy, jecs.Exclusive)
world:add(SnaredBy, jecs.pair(jecs.OnDeleteTarget, jecs.Remove))
world:add(SnareState, jecs.Exclusive)
world:add(Snapped, jecs.DontFragment)
world:add(Freed, jecs.DontFragment)
```

Server-only ids in `server/snares/components.luau`:

```luau
const Due = declare.component<<number>>(world, "snares.Due")
const NextBleed = declare.component<<number>>(world, "snares.NextBleed")
const ArmedGrid = declare.component<<grid.Grid<jecs.Entity>>>(world, "snares.ArmedGrid")
```

Client-only ids in `client/snares/components.luau`:

```luau
const PredictedPresses = declare.component<<snares.Predicted>>(world, "snares.PredictedPresses")

world:add(PredictedPresses, jecs.DontFragment)
```

Keeping the grid in step with armed snares. The consistency module creates the grid once, stores it as a singleton, and keeps the handle. The grid remembers each member's cell, so removal needs only the entity; other components may already be gone when a deleted snare's removal callbacks run:

```luau
const armed = grid.create<<jecs.Entity>>(snares.CELL)
world:set(ArmedGrid, ArmedGrid, armed)

world:added(SnareState, function(snare, id)
    if jecs.pair_second(world, id) == Armed then
        if const placed = world:get(snare, Placed) then
            grid.insert(armed, placed.position, snare)
        end
    end
end)

world:removed(SnareState, function(snare, id)
    if jecs.pair_second(world, id) == Armed then
        grid.remove(armed, snare)
    end
end)
```

Springing. Candidates are collected first and the world changes after iteration. A snare claimed earlier in the frame is skipped, so two characters stepping on one snare in the same frame cannot both be caught:

```luau
system = function()
    const free = world:query(Position):with(Character):without(jecs.pair(SnaredBy, jecs.Wildcard)):cached()
    const caught: { { read victim: jecs.Entity, read snare: jecs.Entity } } = {}
    const claimed: { [jecs.Entity]: true } = {}

    return function()
        table.clear(caught)
        table.clear(claimed)
        const armed = world:get(ArmedGrid, ArmedGrid)

        if not armed then
            return
        end

        for character, position in free do
            const snare = snares_queries.nearest(armed, position, character)

            if snare and not claimed[snare] then
                claimed[snare] = true
                table.insert(caught, { victim = character, snare = snare })
            end
        end

        const now = workspace:GetServerTimeNow()

        for _, entry in caught do
            world:add(entry.snare, jecs.pair(SnareState, Sprung))
            world:add(entry.victim, jecs.pair(SnaredBy, entry.snare))
            world:set(entry.snare, Struggle, { progress = 0, updated = now })
            const request = { activity = Snared, priority = snares.SNARED_PRIORITY }

            if const requests = world:get(entry.victim, activities.Requests) then
                table.insert(requests, request)
            else
                world:set(entry.victim, activities.Requests, { request })
            end

            world:set(entry.victim, Snapped, { snare = entry.snare })
        end
    end
end
```

Struggle input, polled and validated. `network` stands for the project's networking layer, whose `poll` iterates this frame's messages and `send` queues one:

```luau
return function()
    const now = workspace:GetServerTimeNow()

    for player in network.struggle.poll() do
        if const victim = players_queries.entity(player) then
            if const snare = world:target(victim, SnaredBy) then
                const struggle, kind = world:get(snare, Struggle, Snare)

                if struggle and kind and now - struggle.updated >= snares.MINIMUM_PRESS then
                    world:set(snare, Struggle, snares_rules.press(struggle, snares.kinds[kind], now))
                end
            end
        end
    end
end
```

The shared rule both sides run:

```luau
const function progress(struggle: Struggle, kind: Kind, now: number): number
    return math.max(0, struggle.progress - kind.decay * (now - struggle.updated))
end

const function press(struggle: Struggle, kind: Kind, now: number): Struggle
    return { progress = math.min(1, progress(struggle, kind, now) + kind.per_press), updated = now }
end
```

Struggle presses on the client. `inputs` stands for the input feature's per-frame record of `InputAction` presses:

```luau
return function()
    const me = world:get(LocalPlayer, LocalPlayer)
    const snare = if me then world:target(me, SnaredBy) else nil
    const struggle = if snare then world:get(snare, Struggle) else nil

    if not snare or not struggle then
        return
    end

    const pressed = inputs.pressed(actions.Struggle)
    const predicted = world:get(snare, PredictedPresses)
    const carried = if predicted and predicted.base == struggle.updated then predicted.presses else 0

    for _ = 1, pressed do
        network.struggle.send()
    end

    if pressed > 0 then
        world:set(snare, PredictedPresses, { presses = carried + pressed, base = struggle.updated })
    elseif predicted and carried == 0 then
        world:remove(snare, PredictedPresses)
    end
end
```

The struggle meter, a view. It takes readers as props, so a story passes plain sources while the game passes sync readers. `Bar` stands for the design system's bar atom:

```luau
export type MeterProps = {
    read struggle: () -> Struggle?,
    read predicted: () -> snares.Predicted?,
    read kind: () -> snares.Kind?,
    read now: () -> number,
}

const function Meter(props: MeterProps): Frame
    const progress = fluid.derive(function(): number?
        const current = props.struggle()
        const chosen = props.kind()

        if not current or not chosen then
            return nil
        end

        const kind = snares.kinds[chosen]
        const predicted = props.predicted()
        const presses = if predicted then predicted.presses else 0

        return math.min(1, snares_rules.progress(current, kind, props.now()) + presses * kind.per_press)
    end)

    return Bar({
        visible = function()
            return progress() ~= nil
        end,

        fill = function()
            return progress() or 0
        end,
    })
end
```

The snares mount creates the readers inside its own tree; `sync` stands for the project's helpers that create world-backed readers and register them with the scheduled sync system:

```luau
const me = sync.singleton(world, LocalPlayer)
const snare = sync.target(world, me, SnaredBy)

Meter({
    struggle = sync.get(world, snare, Struggle),
    predicted = sync.get(world, snare, PredictedPresses),
    kind = sync.get(world, snare, Snare),
    now = sync.now(),
})
```

Times in replicated records come from `workspace:GetServerTimeNow()`, so the server and every client compute the same progress from the same record. `PredictedPresses` holds the presses made since the `Struggle` it builds on; Press Struggle drops it once a newer `Struggle` arrives. The server's value always wins.

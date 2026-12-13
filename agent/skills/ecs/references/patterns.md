# Patterns

## Where state lives

| State                                                                   | Home                                                                                                                         |
| ----------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------- |
| Data on many entities that systems iterate                              | Components                                                                                                                   |
| World-wide state that systems use                                       | Singleton on the component itself                                                                                            |
| One system's private memory: last-seen values, springs, timers, scratch | That system's closure                                                                                                        |
| Interface and app state: open panel, hover, selection, settings         | Sources created inside the view tree that shows them                                                                         |
| A player's progression: quests, unlocks, currencies                     | One component per owning feature on the player entity, a frozen record replaced on change, saved and replicated to its owner |

- A component that one system writes and nothing else reads is private memory in the wrong place.
- A client that compares replicated state against remembered values to rediscover an event is missing an event component the server should replicate.

## Fields, components, and tags

- Adding or removing a component moves the entity to another archetype, copying every column. `world:set` on a component the entity already has does not.
- A value that changes during play is a field updated with `world:set`.
- Add or remove components and tags only for state that changes rarely and that queries filter on.
- Never declare a component that stores only a boolean: a fact that changes rarely and is filtered on is a tag; otherwise it is a field in a record.
- Split values into separate components when different systems write them or a query needs only part of them. Values always written and read together stay one record.
- Archetype count stays bounded. It never grows with the number of items, regions, groups, or messages; membership in large or spatial groups is a value on the member. Fragmenting relationships to players, containers, or what a player is doing add archetypes per target, which stays bounded by the number of players.
- Values read by more than one system are immutable. Replace them with `world:set` and a new value. Only state private to one system is updated in place, plus two lists that grow during one frame and are removed by their owner: mailboxes and same-frame event lists.
- `DontFragment` components live in sparse pools outside archetypes: adding and removing them is O(1) and never moves the entity. A query leading with a `DontFragment` term walks only that pool; one leading with a fragmenting term probes the pool per row. Lead with the term that matches the fewest entities. Mark the id before first use.
- Use `DontFragment` for state added and removed often: status effects, short flags, event components.
- Component inheritance (`pair(IsA, Base)` on a component) makes entities with the derived component match queries for the base. Use it when kinds share base queries. A base cannot be `DontFragment`.

## Relationships

- Items, members, and links are entities related to their owners and containers with `jecs.pair`, never entries in a map component.
- Every relationship gets an explicit cardinality. `Exclusive` allows one target; adding a second target **replaces** the first silently, so check for an existing target when replacing would be wrong.
- Every relationship gets an explicit cleanup policy:
  - `pair(OnDeleteTarget, Delete)`: deleting the target deletes the source, cascading.
  - `pair(OnDeleteTarget, Remove)`: deleting the target removes the pair from the source.
- Each distinct target of a fragmenting relationship creates archetypes. Use fragmenting relationships only for targets whose count alive at once stays bounded by the number of players, such as players, containers, and what a player is doing.
- Mark a relationship `DontFragment` when its targets are many, short-lived, or change often (targeting, threat, attention). Each target then gets a small pool instead of an archetype.
- Store an entity id in a component only when a relationship cannot express it, and then clean it up by hand.
- Choose one side of a link as the truth. When both sides need to react to a deletion, the side without the relationship learns of it through a removal signal that queues it for a system.
- Read targets with `world:target(entity, relationship)` and handle `nil`.

## State machines

Choose per machine by three questions: how often the state changes, whether other systems filter by it, and whether each state carries its own data and logic.

| Approach                               | Transition                             | Use for                                          | Cost                                                |
| -------------------------------------- | -------------------------------------- | ------------------------------------------------ | --------------------------------------------------- |
| Value in a component                   | `world:set`                            | States that change often, one owner              | Cannot query by state; iterate and branch           |
| Tag per state                          | remove one tag, add another            | Rare states that many systems filter on          | Archetype move; nothing prevents two states at once |
| `Exclusive` relationship               | `world:add(entity, pair(State, Next))` | Rare, mutually exclusive states others filter on | Archetype move; invalid combinations are impossible |
| Private data with a pure step function | the owning system writes the result    | Complex machines such as AI                      | Only the owning system sees the states              |

- The transition logic is a pure function in the feature's rules: `step(state, inputs, now) -> (state, effects)`. The system gathers inputs, calls it, writes the result, and carries out the effects.
- Enter and exit work happens in the system that performs the transition, where old and new state are both known.
- Never build state machine objects with methods and enter or exit callbacks that reach into the world.
- Machines nest: an outer value (which action) and an inner value (which phase) advanced by one system stay one record.

## Work queues

A cached query over a missing component is a work queue: `world:query(Item):with(pair(In, Wildcard)):without(Slot):cached()` matches only archetypes lacking `Slot`, so it iterates nothing when there is no work. Prefer this to events that announce state changes.

## Event components

- A fact that leaves no lasting state (a trap sprung, a catch landed, a level gained) is an event component on its subject entity: a `DontFragment` component named in the past tense, written once the fact is committed.
- Readers lead their query with the event component, so they scan only this frame's events: `for victim, snapped in world:query(Snapped, Health) do`.
- Readers run in a later phase than the writer, or later in the writing feature's run order. The events feature removes every event component after `Last`.
- An entity with a final event (died, despawned, collected) gets the `DontFragment` tag `Retired` instead of being deleted. The events feature deletes retired entities after `Last`, so every reader sees the final event.
- Several events of one kind on one subject in one frame are a list inside one component.
- A fact with no subject entity is a singleton event component, set on the component itself.
- If a reader could derive the fact from lasting components, use those components instead.
- Never keep facts about entities outside the world in channels or signal objects, never use an event component as a command to one specific feature, and never chain events across systems.
- Never create a temporary entity per event.

## Time

- A deadline component exists only when something must happen at that moment. The acting system scans it with a cached query; index it with a heap only when the profiler shows the scan.
- A cooldown is a `ready_at` time compared when used. Nothing happens when it expires; the interface computes remaining time itself.
- Per-frame integration (decay, movement, springs) uses the scheduler's delta for the system. Game times, replicated or saved, come from `workspace:GetServerTimeNow()`.

## Spatial indexes

- Spatial data lives in a grid: a map from a cell key to what is in the cell, owned by one feature as a singleton.
- One place keeps the index consistent in place from the `added` and `removed` signals of the member values. Every other system only reads it.
- Iterate whichever side is smaller: characters looking up nearby cells, or members looking up nearby characters.

## Derived values

- A derived value is a component maintained by its owning feature. Readers read it and never recompute it.
- A value that only changes at known moments is updated where it changes, never polled.

## Queries

- A query a system runs every frame is cached once when the system starts, unless it leads with a `DontFragment` term: jecs cannot cache a query whose terms are all `DontFragment`, and caching one with a fragmenting term iterates archetypes instead of the pool. Event readers and other pool-leading queries stay uncached.
- Other uncached queries are for lookups inside functions.
- Iterate queries directly: `for entity, a, b in query do`.
- Systems that run every frame create no tables or closures per entity. Reuse scratch tables and build records in one literal.
- Only a system the profiler shows as hot iterates archetype columns directly.
- Systems doing heavy per-entity work process a bounded batch per frame.

## Signals and hooks

- Signals (`world:added`, `world:changed`, `world:removed`) and hooks (`jecs.OnAdd`, `jecs.OnChange`, `jecs.OnRemove`) only keep data consistent: freeze values, destroy instances, keep indexes in step, queue entities for a system. Gameplay reactions are systems.
- A component has one hook of each kind; setting it again replaces it. Signals accept many listeners and return a disconnect function.
- Removal callbacks (`world:removed` and `jecs.OnRemove`) run before the component is removed, and jecs forbids structural changes inside them. They push the entity onto a queue instead. The system that drains the queue creates it and registers the listener in its setup closure, so the queue lives nowhere else. Added and changed callbacks may change the world directly.
- Never postpone world changes with `task.defer`.

## Instances

- An instance the engine owns (character, rig, model) is mirrored by a component holding the handle. One feature owns the mirror and destroys or releases it when the component is removed.
- The client builds presentation instances from replicated data. The server owns no visual instances.
- Positions and directions are `vector`.

## Interface

- The [fluid skill](skill://fluid) covers views, their state, and how they read the world.
- Component values that views read are frozen records, replaced on change, so sync readers notify only on real changes.
- State a system reads is not interface state. The view calls a callback prop that its feature's mount wires to a client intent, and the owning feature keeps the fact in the world.

## Optional patterns

Use these when a game has the problem each one solves. A feature that never has the problem never adopts the pattern.

### Mailboxes

When many features change one value that must be resolved together (health from damage, healing, and bleed), the owner exposes a mailbox: a `DontFragment` component on the target holding a list of requests `{ amount, kind, source }`.

- Producers append to the list in place, creating it on the first append of the frame. It is the only component other features write.
- The owner applies everything once per frame, per target: collect, modify, combine, clamp, write once, derive consequences such as death, then remove the mailbox.
- Keep the kind on each request: different kinds are modified differently. The combination policy is a user decision.
- Anything that causes a change is a producer. Anything that changes how a change resolves (armor, shields, reductions, immunity) is state inside the applying step.

### Activity slot

When actions exclude each other across features (building, reloading, being snared), an activities feature owns each actor's current activity: an `Exclusive` relationship to an activity tag declared by the feature that starts it.

- Other features never write the slot. They append a request `{ activity, priority }` to the actor's activity mailbox.
- The activities feature resolves requests once per frame: the winning request replaces the current activity, and the rest are refused. The priority policy is a user decision.
- Each feature reads the slot to learn whether its activity is still current, so it answers only "my activity was cancelled".

### Capabilities

When many causes restrict what an actor may do (stunned, rooted, in a menu), one feature derives facts such as `CanAct` and `Immobile` from every cause. Features check the capability, never the list of causes.

### Proximity culling

When a large world holds many simulated entities, work happens only where a player can see. Mark entities no player is near, and keep them out of per-frame queries.

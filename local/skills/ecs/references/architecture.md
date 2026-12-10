# Architecture

Build the framework before any feature, in the order below. Features plug into these seams and never reshape them.

## 1. World and declarations

- One world per process: one on the server, one on each client. The game's `shared/world.luau` creates it; packages receive it as a parameter and never own one. See [structure](skill://ecs/references/structure.md).
- Each feature declares its own ids in `<side>/<feature>/components.luau`, against that world, when the module is first required. Ids are module constants. The location of a declaration shows its owner. A shared global components file hides ownership.
- Name every id `<feature>.<Name>` with `jecs.Name`. Names are unique: replecs matches shared ids between server and client by sorted name, so require order never has to agree between sides.
- Traits go on the id at declaration: `Exclusive`, `DontFragment`, `IsA`, cleanup policies, and the replication audience. They must be in place before the id is first used.
- Watch the component id budget. jecs reserves a fixed range for components (`HI_COMPONENT_ID`, 256 by default); tags and relationships declared as tags do not use it.
- A feature exposes its ids in `components.luau`, its systems in run order in `init.luau`, and its saved sections. Ids exist as soon as their module is first required, so systems require the components they use. Each entry script requires its side's features in order to register systems and sections and to mount views.
- World-wide state is a singleton: the value lives on the component itself (`world:set(Component, Component, value)`). Never create a holder entity found by querying.

## 2. Scheduler

Systems run in phases mapped onto Roblox frame stages. Each phase has one meaning:

| Phase            | Meaning                                                                                                             |
| ---------------- | ------------------------------------------------------------------------------------------------------------------- |
| `PreRender`      | Camera and input-to-render work on the client, and the interface library's frame step                               |
| `PreSimulation`  | Writes to physics: velocities, `AnimationConstraint.Transform` layering, anchoring                                  |
| `PostSimulation` | Reads of physics results: positions, overlaps, zones                                                                |
| `First`          | Drain inbound queues: network intents, replication, input, lifecycle                                                |
| `PreUpdate`      | Prepare inputs and sensors                                                                                          |
| `Update`         | Gameplay                                                                                                            |
| `PostUpdate`     | Derived values, presentation sync, saving                                                                           |
| `Last`           | Flush outbound network and replication; after this phase, event components are removed and retired entities deleted |

- Across features, order comes only from phases: a system that reads what another feature writes in the same frame runs in a later phase.
- Within a feature, systems run in the order its `init.luau` lists them, and a feature may rely on that order inside a phase.
- Systems that drain queues or event components never have run conditions; a skipped frame loses them.
- Time inside systems comes from the scheduler: its per-system delta for integration, and its time-based run conditions for throttling. Never count frames or keep hand-rolled `os.clock()` bookkeeping. Throttle only work that tolerates delay.
- Debugging relies on names and profiler labels. Name every id with `jecs.Name`, wrap every system call in a profiler label with the system's name, and print entities and pairs through their names.
- Systems never call each other. Shared logic is a function: pure if many systems call it, side-effecting only with a single call site.

## 3. Inbound queues

Every external input is a queue that a system drains in `First`:

| Source           | Queue                                                     |
| ---------------- | --------------------------------------------------------- |
| Network messages | Polled by a system once per frame                         |
| Player input     | Input actions recorded into a per-frame buffer            |
| Player lifecycle | `PlayerAdded` and `PlayerRemoving` pushed onto a queue    |
| Instance signals | Prompt triggers and attribute changes pushed onto a queue |

- A library that only offers callbacks gets one adapter per source: the callback appends to a queue and does nothing else.
- No game logic runs inside a `:Connect` callback or a network handler.
- Attribute changes are inputs when a library or the engine owns them, such as a character controller that replicates its state through attributes. The game's own state lives in components, never in attributes.
- Contact and overlap come from spatial queries that systems run in the right phase: `workspace:GetPartBoundsInRadius`, `GetPartBoundsInBox`, `GetPartsInPart`, and raycasts.

## 4. Outbound traffic

- Outbound network messages and replication changes collect during the frame and flush in `Last`.
- Nothing sends from the middle of a gameplay system.
- Event components are removed after `Last`, once replication has sent them.

## 5. Replication

- Each replicated id declares its audience as a trait: nobody, the owning player, everyone, or a function of the entity that returns one of those. One feature owns replication and evaluates function audiences whenever one of the entity's replicated ids changes.
- An audience that depends on state (a hidden trap visible only to its owner until it springs) is a function audience declared by the owning feature.
- Replicate only what changed, only to players who need it, and only for entities near them.
- Entity ids differ between server and client. Payloads carry server ids, and the client maps them through the replication layer.
- Clients build every visual effect. The server never creates effect instances.

## 6. Persistence

- Each feature saves through its `sections.luau`. A section has a schema, a blank value, a `read` that builds the saved value from the feature's components and entities, and a `write` that applies a parsed value. One saving feature talks to the data store; features never do.
- Parse a whole save before applying any of it. One invalid section refuses the whole save.
- A section missing from a save loads its blank value, so adding a section needs no migration.
- In-progress activities are never saved. On load they resolve to a safe state.
- State that must settle before a leaving player's final save does so before the save is written.

## 7. Network intents

One system per intent, in `First`:

1. Check the sender: it has a player entity, and the intent is within its rate limit.
2. Validate the payload against its schema. Every client payload is untrusted.
3. Validate against current state: authority, ownership, range, capability.
4. Apply.
5. Answer with a refusal or nothing, so the client can roll back predicted state.

A payload drawn from a small closed set is an enum. Free text naming a member of a closed set is parsed against that set.

## 8. Event components

A fact that leaves no lasting state is a `DontFragment` component on its subject, named in the past tense. Readers lead their query with it and run in a later phase than the writer, or later in the writing feature's run order. The events feature removes every event component after `Last`. Facts about entities never live outside the world.

Features that must not know about each other share state through the [optional patterns](skill://ecs/references/patterns.md) when a game needs them.

## 9. Interface

The [fluid skill](skill://fluid) covers the interface. The world side of the boundary:

- One scheduled sync system refreshes every world-backed reader the interface creates, in `PostUpdate`.
- The interface library's frame step runs from the scheduler in `PreRender`.
- The interface changes the game only through intents. State a system reads lives in the world, set through a client intent; systems never read interface state.

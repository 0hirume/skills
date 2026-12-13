# World

The interface reads a jecs world and changes the game only through intents, which it reaches through callback props. The [ecs skill](skill://ecs) owns everything on the world side.

## Props

- A view takes everything it shows from the world as reader props typed `() -> T?`, and everything it does to the game as callback props. It never reaches into the world or the network itself, so a story drives it with plain sources and callbacks, and the game drives it with sync readers and intents.
- Only the feature's mount creates sync readers and wires callbacks to intents, inside its own scope, and passes them down.

## Sync readers

- Sync helpers create readers backed by the world:
  - A component on an entity: `sync.get(world, entity, Component)`.
  - A tag: `sync.has(world, entity, Tag)`.
  - A relationship target: `sync.target(world, entity, Relationship)`.
  - A singleton: `sync.singleton(world, Component)`.
  - The shared clock: `sync.now()`, server time for computing values that change with time.
- They return readers typed `() -> T?`, never writable sources, so optional values read without the overload ambiguity in [the source gotchas](skill://fluid/references/fluid.md).
- The entity argument may itself be a reader, so lookups chain: the local player, then the snare holding them, then its struggle record. A chained reader is always created after the reader it takes, and the sync system refreshes in registration order, so a chain settles in one pass.
- Creating a sync reader registers it. One scheduled system refreshes every registered reader in `PostUpdate`, writing only values that changed. The scope's cleanup unregisters it.
- Component values are frozen records shared by systems, so refreshing notifies only on real changes.
- A refresh runs dependent effects and property bindings synchronously inside the sync system. Reactive child lists and `deferred` nodes run on the next `task.defer` flush or frame step.
- Nothing in the interface subscribes to world signals or queries the world inside effects.

## Intents

- The game changes only through intents: a network intent to the server, or a client intent drained by a client system. The mount wires each callback prop to one.
- A view never writes world components and never fires an intent directly.
- When a system needs a fact the interface knows (a panel is open, so gameplay input is ignored), the view calls a callback the mount wires to a client intent, and the owning feature keeps the fact in the world. Systems never read interface state.

## Interface state

- State only the interface uses (open, hover, search text, drag, selection) is sources created inside the view tree.
- Several views share state through a parent that creates it and passes it down, never through a module-level value.
- Prediction of a view's own action (a button pressed, not yet confirmed) is a source the view owns, combined with its reader prop and dropped when a newer server value arrives. Prediction of gameplay input is a client-only component owned by the system that handles the input, passed to the view as another reader prop.

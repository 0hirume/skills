# Design template

Fill in one page per feature before any code. Sections 1 to 8 are mostly mechanical; section 9 collects what only the user decides.

## 1. Behavior

Describe the feature from the player's side in plain sentences, without code words. The nouns and verbs in these sentences are the raw material for every later section.

## 2. Entities

For each noun, decide what it is:

| Noun | Kind                              | Reason |
| ---- | --------------------------------- | ------ |
|      | entity, component, or content row |        |

- **Entity**: it has its own lifetime, its own data, and many instances go through the same logic.
- **Component**: it is a property of something else.
- **Content row**: it never changes at runtime: definitions, tuning, icons, copy.

## 3. Relationships

| Relationship | From → to | Cardinality               | When the target is deleted    | Storage                       | Targets alive at once |
| ------------ | --------- | ------------------------- | ----------------------------- | ----------------------------- | --------------------- |
|              |           | one (`Exclusive`) or many | `Delete`, `Remove`, or manual | fragmenting or `DontFragment` | bounded by what       |

Every distinct target of a fragmenting relationship creates archetypes. If targets are many, short-lived, or change often, mark the relationship `DontFragment`.

## 4. Components

| Component | Data | Owner   | Written by | Read by        | Shape                                                    | Replicated to              | Saved     |
| --------- | ---- | ------- | ---------- | -------------- | -------------------------------------------------------- | -------------------------- | --------- |
|           | type | feature | system     | systems, views | field, component, tag, `DontFragment`, event, or mailbox | nobody, owner, or everyone | yes or no |

- Values that change often are fields updated with `world:set`.
- Values that change rarely and that queries filter on are components or tags.
- Values added and removed often are `DontFragment` components.
- Facts that leave no lasting state are event components.
- One owning feature per component. A second writer means the design is wrong, unless the owner exposes a mailbox from the [optional patterns](skill://ecs/references/patterns.md).

## 5. State machines

For each machine, list the states, the transitions with their triggers, and the approach from [patterns](skill://ecs/references/patterns.md): a value, tags, an exclusive relationship, or private data with a pure step function.

## 6. Systems

| System | Phase | Rate | Query | Reads | Writes | Trigger |
| ------ | ----- | ---- | ----- | ----- | ------ | ------- |

Triggers are one of: a state condition (a query with or without a component), time (a deadline component), player input (an intent), or a fact several features care about (an event component).

## 7. Interruption matrix

Rows are states. Columns are the same seven for every feature:

| State | 1. Entities disappear | 2. Actor leaves | 3. Resource claimed | 4. Activity cancelled | 5. Space changes | 6. Bad or late input | 7. Save mid-state |
| ----- | --------------------- | --------------- | ------------------- | --------------------- | ---------------- | -------------------- | ----------------- |

1. **Entities disappear**: every entity the feature points at is deleted, despawns, or streams out. Read them off the relationships.
2. **Actor leaves**: the player leaves, disconnects, rejoins, or the server shuts down.
3. **Resource claimed**: another actor wants the same thing. Every `Exclusive` relationship gets this column.
4. **Activity cancelled**: something else interrupts what the actor is doing.
5. **Space changes**: teleporting, changing area, moving out of range, entering a safe zone.
6. **Bad or late input**: lag, duplicates, out-of-order intents, intents that do not fit the current state.
7. **Save mid-state**: a save happens while the feature is in this state.

Answer each cell. Structure answers many of them: cleanup traits and `Exclusive`. Constraints remove cells. The remaining cells are decisions for section 9.

If a cell requires knowledge of another specific feature, the game is missing a shared pattern. See the optional patterns in [patterns](skill://ecs/references/patterns.md).

## 8. Boundaries and seams

- **Authority**: what the server decides, what the client predicts, and the tolerances.
- **Network**: intents with payload schemas, event components replicated to clients, replication audiences.
- **Persistence**: saved shape, and how in-progress state resolves on load.
- **Roblox seams**: instances involved and their owner, physics reads and writes with their phases, network ownership, streaming, animations as presentation.
- **Interface**: what is shown, which sources feed it, and which state belongs only to the interface.

## 9. Open decisions

| Decision | Options | Consequences |
| -------- | ------- | ------------ |

Present this table to the user and stop until it is settled.

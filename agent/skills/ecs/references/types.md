# jecs types

General Luau type rules come from the [luau skill](skill://luau). This file covers jecs only.

## Ids

- `jecs.Entity<T>` is an id whose data type is `T`. `jecs.Entity` (`T = nil`) is a plain entity or a tag.
- `jecs.Id<T>` is any id usable as a component, including pairs. `jecs.Component<T>` is the parameter type the world methods accept.
- Annotate stored entity references as `jecs.Entity`.
- Reserve `jecs.Entity<any>` and `jecs.Id<any>` for heterogeneous lists of ids, such as a list of watched components.

## Declaring

A feature's `components.luau` declares its ids against the game's world when first required, always through the project's declaration helper. The helper creates and names each id as below; traits are added after it:

```luau
const world = require("../world")

const Health = world:component<<number>>()
world:set(Health, jecs.Name, "combat.Health")

const SnaredBy = world:entity()
world:set(SnaredBy, jecs.Name, "snares.SnaredBy")
world:add(SnaredBy, jecs.Exclusive)
world:add(SnaredBy, jecs.pair(jecs.OnDeleteTarget, jecs.Remove))

const Snapped = world:component<<{ read snare: jecs.Entity }>>()
world:set(Snapped, jecs.Name, "snares.Snapped")
world:add(Snapped, jecs.DontFragment)

const Damage = world:component<<number>>()
const Burn = world:component<<number>>()
world:add(Burn, jecs.pair(jecs.IsA, Damage))
```

- Instantiate explicitly: `world:component<<T>>()`, never `world:component() :: jecs.Entity<T>`.
- `world:entity()` returns `jecs.Entity` with no data, for tags and relationships.
- `jecs.Exclusive`, `jecs.DontFragment`, cleanup pairs, and `pair(jecs.IsA, Base)` are traits added to the id before it is first used. A derived component should share its base's data type, because reading the base returns the derived value.

## Pairs

- `jecs.pair(first, second)` returns `jecs.Pair<P, O>`. Its data type is the first element's type, unless the first is a tag, in which case it is the second's.
- A relationship declared as a tag pointing at an entity is a tag pair: `world:add(victim, jecs.pair(SnaredBy, snare))`.
- `jecs.Wildcard` matches any target: `world:query(Item):with(jecs.pair(In, jecs.Wildcard))`.
- `world:target(entity, relationship, index?)` returns `jecs.Entity<unknown>?`. Handle `nil` at every call site. Where the project needs a plain `jecs.Entity`, convert once at the boundary with a patch or one typed wrapper, never with ascriptions at call sites.
- `world:targets(entity, relationship)` returns an iterator of `jecs.Id`. Use it instead of looping `world:target` with an increasing index.

## Reading and writing

- `world:get(entity, a, b, c, d)` reads up to four components and returns optional values. Handle each `nil`.
- `world:has(entity, ...)` checks up to four ids.
- `world:set(entity, component, value)` checks `value` against the component's type. `world:add` takes ids with no data.
- A singleton uses the id as the entity: `world:set(Weather, Weather, value)` and `world:get(Weather, Weather)`.
- Records shared between systems are replaced with a new value, never mutated. Private state, mailbox lists, and same-frame event lists may leave properties writable.

## Queries

- `world:query(a, b, ...)` returns `jecs.Query<A, B, ...>`, typed up to eight terms. `:with` and `:without` filter without adding values.
- `:cached()` returns `jecs.Cached_Query<...>` with the same iteration types.
- Iterate directly; the entity comes first: `for entity, health, position in query do`.
- Pairs in a query contribute their pair data type.

## Signals and hooks

```luau
const disconnect = world:added(Health, function(entity: jecs.Entity, id: jecs.Id<number>, value: number)
end)
```

- `world:added` and `world:changed` callbacks receive `(entity, id, value)`; `world:removed` receives `(entity, id, deleted?)` with no value.
- Each returns a disconnect function. Keep it when the listener has a narrower lifetime than the world.
- Hooks are typed components set on the id: `world:set(Health, jecs.OnAdd, function(entity, id, value) end)`. `jecs.OnRemove` receives `(entity, id, deleted?)`.

## Typed helpers

- Generic helpers take typed ids: `<T>(component: jecs.Entity<T>, entity: jecs.Entity): T?`.
- Return `jecs.Entity<T>` from declaration helpers so call sites keep the data type.

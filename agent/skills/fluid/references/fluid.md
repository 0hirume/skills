# Fluid

How fluid behaves, read from its source.

## Reactive values

- `fluid.source(value)` returns one function. Called with no argument it returns the value and records a dependency; called with an argument it writes.
- A write is skipped when the new value equals the old one.
- `fluid.derive(fn)` is lazy: it recomputes only when read after a dependency changed.
- `fluid.effect(fn)` is eager: it runs immediately and again **synchronously inside every write** that changes a dependency.
- `fluid.deferred(fn)` queues its re-run. The queue flushes on a `task.defer` scheduled by the first write and again in the frame step, so several writes in one resumption cost one run. Reactive child lists are deferred the same way. Use it for heavy work.
- `fluid.untrack(fn)` reads without recording dependencies. Use it inside an effect or derive for a value it must not react to. Event handlers run outside any tracking scope and need no `untrack`.
- `fluid.read(value)` reads a plain value or a function uniformly; props typed `fluid.UsedAs<T>` accept either.

## Source gotchas

- **Reading an optional source does not type-check.** For `Source<T?>`, the call `selected()` fails in the new solver: "Calling function `(() -> T?) & ((T?) -> T?)` with argument pack `()` is ambiguous" ([luau-lang/luau#2362](https://github.com/luau-lang/luau/issues/2362), open). Bind a typed reader beside the source and read through it; write through the source:

```luau
const selection = fluid.source(nil :: Item?)
const selected: () -> Item? = selection
-- Passing an optional source where `() -> T?` is expected type-checks, so props and helpers take readers. Sources of non-optional types read normally.
```

- **Create an optional source by ascribing its initial value**: `fluid.source(nil :: Item?)`. Explicit instantiation fails because `fluid.source` is overloaded ("Luau does not currently support explicitly instantiating an overloaded function type"), and annotating the variable fails because `nil` infers as `nil`.
- **A call that returns nothing reads instead of writing.** The source tells a write from a read by argument count, so `selection(find())` reads when `find` returns no values. Pass a value: `selection((find()))`, or bind it to a local first.
- **Tables that are not frozen always count as changed**, so every write of one notifies. Write primitives or frozen records.

## Scopes

- `derive`, `effect`, `deferred`, `interval`, `async`, `lerp`, and `spring` need a stable parent scope and error without one.
- `fluid.mount(fn, target)` runs `fn` inside a new root scope, parents what it returns into `target`, and returns the function that destroys it.
- `fluid.root(fn)` creates a scope without instances and returns its destroy function.
- `fluid.cleanup(value)` registers teardown on the current scope: a function, a connection, a thread, or an instance to destroy.
- A reactive scope (inside an effect or derive) is not a stable parent. Create components and nested state with `untrack` when building inside one.
- Sources need no scope, but a source the tree owns is created inside the tree so it dies with it.

## Instances

- `fluid.create(class)(props)` creates an instance. String keys set properties; a function value binds the property with an eager effect, so the property updates in the same write that changed its source.
- A signal property given a function connects it, and the connection is cleaned up with the scope.
- Array entries are children: an instance is parented, a table of props is merged, an action runs, and a function becomes a reactive child list updated by a deferred effect.
- `fluid.action(fn)` runs `fn` with the instance when it is created. `fluid.changed(property, fn)` calls `fn` now and on every change of the property. `fluid.tags(list)` binds tags, including reactive ones.

## Lists and conditionals

- `fluid.for_keys(input, transform)` builds one child per key. `transform` receives a source of the value, the key, and an `active` source; the child survives value changes for the same key.
- `fluid.for_values(input, transform)` builds one child per value. `transform` receives the value, a source of the key, and `active`.
- A transform may return a second value, the delay before the removed child is destroyed, for exit animation.
- `fluid.show(condition, truthy, falsy?)` and `fluid.switch(condition)(options)` choose children. The chosen branch is built untracked.
- `fluid.show_delay` and `fluid.switch_delay` keep the outgoing branch alive for exit animation.

## Time and animation

- `fluid.interval(fn, hz?, offset?)` runs on the frame step and exposes the result as a readable value.
- `fluid.lerp(goal, takes)` tweens toward a goal over `takes` seconds. `fluid.spring(goal, speed, damping)` returns the animated value and a control function for velocity and impulses.
- `fluid.async(fn)` runs yielding work and exposes its value and state.

## The frame step

- Fluid steps intervals, lerps, and springs once per frame, and flushes deferred nodes left over from `task.defer`. By default it runs its own loop on `RunService.PreRender`.
- `fluid.provide_scheduler()` stops that loop and returns the step function. The game calls it from a `PreRender` system, so interface work runs in a known phase under a profiler label.

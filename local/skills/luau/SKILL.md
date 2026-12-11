---
name: luau
description: Luau mutability, conditional bindings, typing, standard library, naming, and error message conventions. Use when reading, reviewing, or editing Luau code.
---

# Luau

## Mutability

- Use `const` by default for bindings, including imports and local functions.
- Use `local` only when reassignment or deferred initialization is required.
- Use `read` by default for table type properties and indexers.
- Leave properties or indexers writable only when consumers need to mutate them.
- `const` prevents rebinding; it does not freeze the value. `read` restricts writes through the type; it does not provide deep immutability.

## Conditional bindings

- Bind a value in the condition when it is only tested for truthiness and only used inside the branch: `if const character = player.Character then`. The binding is narrowed to its truthy type and does not exist outside the block.
- Use `if const` by default; use `if local` only when the block reassigns the binding.
- Chain lookups with `elseif const`. Each binding exists only in its own branch.
- Use the expression form instead of a temporary local: `if const user = users[id] then user.name else "anonymous"`.
- Drain queues, readers, and iterators with `while const item = source() do` instead of `while true do` with a manual `break`. Each iteration gets a fresh binding, and `continue` re-evaluates the initializer.
- A conditional binding takes one name and one value. Multiple returns (`pcall`) and compound conditions (`and x > 0`) need a plain local or nested bindings.
- `false` skips the branch the same as `nil`. Compare explicitly when `false` is a meaningful value.
- The initializer reads the enclosing scope, so `while const node = node.next do` never advances. Walk linked structures with a reassigned `local`.

## Types

- Prefer, in order: inference, explicit instantiation (`create<<T>>()`), an annotation (`const value: T = ...`), and only then an ascription (`value :: T`). Function signatures and exported module types are always annotated.
- Write arrays as `{ T }` and maps as `{ [K]: V }`.
- Closed sets are literal unions. Derive them from the table that defines them with `keyof<typeof(table)>`, or write the union when no table exists. Free text, instance names, generated ids, and user input stay `string`.
- Narrow a string to a closed set with a lookup that returns `nil` for unknown keys, then handle the `nil`. Never ascribe a string into a closed set.
- Handle optional values where they appear, with a conditional binding or an early return, instead of ascribing them away.
- Never iterate a union of table types. The solver types every loop variable as `*error-type*` and reports nothing ([luau-lang/luau#3080](https://github.com/luau-lang/luau/issues/3080)). Unions come from defaults (`value or {}`, `if value then value else {}`) and from combining typed tables (`first or second`). Bind the expression to a `const` annotated with one table type that covers both sides, and iterate that binding; never inline such an expression in a `for` header. Scalar and non-table defaults (`or 0`, `or ""`, `or ring.create(...)`) need no annotation.
- Annotate a loop variable (`for player: Player, packet in ...`) when the iterator comes from a package that returns `any`.
- Use `any` only at a boundary that cannot be typed, and narrow it immediately. Prefer `unknown` when the value must be inspected before use.
- Mark records `read` when other code shares them, and replace them with new values instead of mutating them.

## Standard library

Use the built-in functions instead of writing them by hand:

- `math.lerp(a, b, t)` and `math.map(x, in_minimum, in_maximum, out_minimum, out_maximum)`.
- `vector.lerp`, `vector.clamp`, `vector.min`, `vector.max`, `vector.magnitude`, `vector.normalize`, `vector.dot`, `vector.cross`, and `vector.angle`.
- `vector.create(x, y)` defaults `z` to `0`. Use `vector.zero` and `vector.one` for those constants.
- `table.create`, `table.clear`, `table.clone`, `table.freeze`, and `table.find`.

## Naming

- Use `snake_case` by default for project-controlled names.
- `PascalCase` is allowed. Never use `camelCase`.
- Preserve names required by external APIs, frameworks, or tooling.

## Error messages

- Use sentence case without a trailing period.
- State what failed or what was expected; avoid vague messages.
- Wrap identifiers in backticks and preserve their exact spelling.
- Include relevant context and expected versus actual values when useful and safe.
- Never include secrets or sensitive user data.

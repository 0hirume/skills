# Review checklist

Symptoms that are easy to miss in views and stories. Each one names the fix.

## State

- **Unfrozen tables written into sources.** They notify on every write; write frozen records.
- **An optional source read directly**, or created with explicit instantiation. Ascribe its initial value and read through a typed reader; see the source gotchas.
- **A source written with a call that may return nothing.** Wrap the call in parentheses or bind it first.
- **Components or nested state built inside a reactive scope without `untrack`.**
- **Connections or threads not registered with `cleanup`.**
- **Prediction written into a replicated component or the source behind a sync reader.** Keep it in a source the view owns, or a client-only component for gameplay input.

## World

- **A view creating sync readers, touching the world, or firing an intent.** Take reader and callback props; only the feature's mount creates sync readers and wires intents.
- **A story that builds a world, seeds components, or fires real intents.** Pass plain sources and local callbacks.
- **View states unreachable from a story's controls.**

## Layout and styling

- **Sizes, positions, or wrapping written from `AbsoluteSize`, `AbsolutePosition`, or `TextBounds`** of the subtree being laid out.
- **A wrapped label under an `AutomaticSize` X parent.**
- **Styled properties set explicitly in a view**, or tokens copied instead of read with `GetStyled`.

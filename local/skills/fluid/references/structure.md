# Structure

The [ecs skill's structure](skill://ecs/references/structure.md) sets the side roots and feature folders. Interface code follows it.

## Views

- A client feature's views live in `client/<feature>/views/`.
- A view is a function that builds instances from atoms and returns them. It takes world data as reader props and game actions as callback props, and creates its own state inside its own scope.
- `views/init.luau` is the feature's mount: the function the entry script mounts into a shell slot. It is the only place that creates sync readers and wires callbacks to intents, inside its own scope, and passes them to panels and views.
- Split a view where a real boundary exists: a part with its own state, a part used in more than one place, or a part that changes for a different reason. Length alone is not a boundary.

## Panels

- A panel with more than one section is a folder:
  - `init.luau` composes it.
  - `state.luau` exports the function that builds the panel's state record inside the panel's scope from its props: its sources, derived values, and the functions that write them or call its callback props.
  - Each section is a one-word file that receives the state record.
- A panel with one section is one file.

## Shell

- The shell (`client/shell/`) owns screens, slots, shared widgets, the style sheets, and the scaler.
- The shell never imports features. The client entry script walks the feature list and mounts each feature's views into the shell's slots.
- Feature views build from the shell's widgets and the design system's atoms.

## Stories

- Each view or panel worth previewing on its own has a UI Labs story beside it, with controls for every state it can be in: empty, loading, full, refused, and each device.
- A story passes plain sources as reader props, and callbacks that write those sources or print, and drives the sources from its controls. It needs no world and no network.
- One screen story in `client/shell/stories/` previews the views together in the shell, with controls for the screen size and the device.

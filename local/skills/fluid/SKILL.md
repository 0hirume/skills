---
name: fluid
description: Declarative Roblox interface built with fluid and an atom-based design system, fed from a jecs world. Use when designing, building, or reviewing screens, panels, widgets, world-space interface, or UI Labs stories.
disable-model-invocation: true
---

# Fluid

Every interface is declared with fluid from the design system's atoms. Views own their state inside their trees, take world data as reader props and game actions as callback props, and change the game only through intents the feature's mount wires.

## Stack contract

- **fluid** builds and updates instances.
- **An atom-based design system**: atoms add tags, and style sheets built from the game's theme style every tag. Views never style instances directly.
- **A jecs world** behind the interface, read through sync readers created at each feature's mount. See the [ecs skill](skill://ecs) for everything on the world side.
- **UI Labs** previews views through stories.

## Workflow

1. Read the design system first: the atoms, the theme, the tag vocabulary, and the shell's slots. Reuse an atom before building anything.
2. Decide what the view shows and where each value comes from: a reader prop, a source the view owns, or a derived value. List the callback props it calls and the intent each one sends.
3. Build the view from atoms, with its state created inside its own tree.
4. Add or extend the feature's story so every state the view can be in is reachable from controls.
5. Check the result against the [review checklist](skill://fluid/references/review.md).

## Principles

- Interface is declarative: screen and world-space interface is declared with fluid. Nothing calls `Instance.new` or writes interface properties from a loop.
- State lives inside the tree that shows it, created under `mount` or `root` and cleaned up with it. Nothing reactive exists at module level.
- Views take world data as reader props and game actions as callback props; only a feature's mount creates sync readers and wires callbacks to intents. Systems never read interface state.
- Layout comes from layout instances, and every length from the game's own scaler. Nothing measures the subtree it lays out.
- Looks come from tags and style rules. Nothing scripts colors, sizes, fonts, or hover and press looks.
- Interface text is terse, and the more often it shows, the shorter it is.

## References

- [Fluid](skill://fluid/references/fluid.md): sources, derived values, effects, scopes, cleanup, lists, conditionals, actions, animation, and the frame step.
- [World](skill://fluid/references/world.md): reader and callback props, sync readers, intents, prediction, and what systems may and may not read.
- [Layout](skill://fluid/references/layout.md): layout instances, the scaler, wrapped text, screens, and interface containers.
- [Styling](skill://fluid/references/styling.md): atoms, tags, style sheets, tones, roles, type, and interaction states.
- [Input](skill://fluid/references/input.md): input actions, devices, gamepad selection, touch, and dragging.
- [Structure](skill://fluid/references/structure.md): views, the feature mount, panels, the shell, and stories.
- [Review checklist](skill://fluid/references/review.md): easy-to-miss symptoms in views and stories.

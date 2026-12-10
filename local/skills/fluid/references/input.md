# Input

## Actions

- Player input comes from `InputAction` instances. Views and systems never read raw keys for gameplay.
- `UserInputService` is only for engine state the input action system does not expose.
- Key hints show the binding of the input action for the current device.

## Devices

- The current device comes from `PreferredInput`, exposed to views as a reader the shell owns.
- Every control works with keyboard and mouse, touch, and gamepad. Hints and layout change by device, never the available actions.

## Gamepad selection

- Every interactive atom is selectable.
- Each panel decides where selection starts when it opens on gamepad, and where it goes when the panel closes.
- Focus looks follow `SelectionGained` and `SelectionLost`, through classes.

## Touch

- Touch targets meet the theme's touch size, even when the visible control is smaller.
- Nothing depends on hover to reveal an action.

## Dragging

- Dragging uses `UIDragDetector`. Use `CustomOffset` response when the view moves a ghost instead of the control itself.

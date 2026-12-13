# Layout

## Layout instances

- Layout comes from `UIListLayout`, `UIGridLayout`, `AutomaticSize`, and `UIFlexItem`.
- Never create a `UIScale` or a `UISizeConstraint`. Lengths come from the game's own scaler; animate `Size` inside a fixed slot so the layout around it never moves.
- Nothing writes a size, position, or wrapping in response to the `AbsoluteSize`, `AbsolutePosition`, or `TextBounds` of the subtree it lays out.

## Sizing

- Every length goes through the game's scaler, from the viewport to pixels, so the whole interface scales from one factor.
- Common sizes are tags the design system defines from the theme's spacing scale; views add the tag instead of a length.
- Any other length is passed through the scaler and stays on the theme's grid; reserve 1 and 2 pixels for hairlines.

## Wrapped text

- Wrapped text takes its width from outside itself: a scale width under a parent whose width is set, or flex fill.
- A wrapped label never sits under a parent with `AutomaticSize` on X.

## Screens

- The scaler derives one factor from the viewport. Screens below the design system's threshold are compact.
- Touch targets are at least the theme's touch size.
- Interface stays inside the safe area.

## Interface containers

- Properties whose default under `Instance.new` differs from Studio's insert default, such as `ZIndexBehavior` on `ScreenGui`, `BillboardGui`, and `SurfaceGui`, are set explicitly by the shell and the atoms that create those instances. Fluid applies no defaults of its own.
- World-space interface is a billboard or surface atom, declared like any other view.

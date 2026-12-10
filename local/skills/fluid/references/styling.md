# Styling

## Atoms

- Every view is built from the design system's atoms: layout stacks, text, fields, surfaces, icons, buttons, bars, billboards, and whatever else the design system provides.
- Atoms only create instances and add tags. They set no colors, fonts, sizes, or corners.
- Raw `Frame`, `TextLabel`, `TextButton`, and other interface classes are created only inside the design system.
- A look the atoms cannot express becomes a new atom or a new tag in the design system, never a one-off property in a view.

## Style sheets

- The theme defines colors, type, spacing, and corners. The style sheets are built from it.
- A part of the interface with a different tone (a light panel on a dark screen) links its own style sheet deriving the shared root sheet. The nearest linked sheet styles everything inside it, at any depth.
- Length and color tokens are style sheet attributes, refreshed when the scaler's factor changes.
- An explicitly set property beats a style rule, so views leave styled properties unset.
- Read a styled value with `GetStyled`, never by copying the token.

## Tags

- The design system defines the tag vocabulary: color roles, type styles, sizes, and corners. Views use only its tags.
- Keep each vocabulary small; a new tag is added to the design system before any view uses it.

## Interaction states

- Hover and press looks are style rules on the `:Hover` and `:Press` states. Every other state (selected, disabled, refused) is a class the view toggles.
- Views toggle classes from state; they never script the look itself.
- Transitions between states are style rule transitions, not tweens in views.

# Project structure

Code is grouped by side first, because Roblox services decide what replicates, then by feature, then by concept. Plain Rojo maps the three side roots; the project file never changes when features are added, renamed, or removed.

## Layout

```text
src/
├── shared/
│   ├── world.luau            creates the world; the only world in the process
│   ├── features.luau         the one ordered feature list
│   ├── library/              game-specific libraries that are not packages yet
│   └── <feature>/
│       ├── components.luau   shared ids, traits, audiences
│       └── <concept>.luau    data, rules, and types for one concept
├── server/
│   ├── main.server.luau
│   └── <feature>/
│       ├── init.luau         the feature's systems in run order
│       ├── components.luau   server-only ids
│       ├── sections.luau     the feature's saved sections and their schemas
│       ├── systems/          one concern per file
│       └── <concept>.luau
└── client/
    ├── main.client.luau
    ├── shell/                the interface shell: screens, slots, widgets
    └── <feature>/
        ├── init.luau
        ├── components.luau   client-only ids
        ├── systems/
        ├── views/
        └── <concept>.luau
<network schema>             message definitions for the networking layer
```

## Features

- A feature has one name, a single noun, on every side. `shared/<feature>/` holds what both sides use; `server/<feature>/` and `client/<feature>/` hold each side's part. Nothing about a feature lives under another feature's name.
- Files are named after the concept they own: `rarity.luau` holds rarity's data, rules, and types together. A concept file grows into a folder of concept files when it outgrows one file.
- Only these files and folders are named after their role, because something treats them differently:
  - `components.luau`: the feature's ids, declared against the world when required.
  - `init.luau`: the feature's systems in run order, registered by the entry script.
  - `systems/`: one system per file.
  - `sections.luau`: saved sections, server only.
  - `views/`: views and the interface state they own, client only.
- Another feature's concept files and components may be required. Its systems, sections, and views may not.

## Global files

Only what the toolchain or the process forces is global:

- `shared/world.luau` creates the world. Packages never own a world; they receive it as a parameter.
- `shared/features.luau` lists features in order. The entry scripts walk it to register systems and sections and to mount views. There is no second registry.
- The networking layer's message definitions and the module generated from them.

## Libraries

- Libraries live outside the feature list: packages first, then `shared/library/` for game-specific libraries not yet extracted.
- Libraries never import features. The interface shell never imports features: the client entry script mounts each feature's views into the shell's slots.

## Entry scripts

1. Require `shared/world.luau`.
2. Create the scheduler and install the package hooks: profiler labels, event removal, and retirement.
3. Walk `shared/features.luau`: register each feature's systems, and on the server its sections; on the client, mount its views into the shell. Requiring a feature's systems requires the components they use, which declares them.
4. Start the scheduler.

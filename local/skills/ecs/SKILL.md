---
name: ecs
description: Entity component system architecture for Roblox games built on jecs. Use when designing, building, or reviewing features in a jecs game, including data modeling, systems, scheduling, networking, persistence, and declarative interface.
disable-model-invocation: true
---

# ECS

The user owns the design. The agent drafts designs, surfaces decisions, and implements what the user approves. A feature's data model is its design; systems are implementation.

## Stack contract

Assume these capabilities, whatever libraries provide them:

- **jecs** is the ECS, including `DontFragment`, `IsA`, and `Exclusive`.
- **A scheduler** runs systems in ordered phases mapped onto Roblox frame stages.
- **A networking layer** whose inbound traffic can be polled once per frame and whose outbound traffic can be flushed on schedule.
- **A declarative interface** built on signals: sources, derived values, and effects.

If a project lacks one of these, raise it before designing features on top of it.

## Workflow

1. Read the project's `AGENTS.md` and the framework it already has. Check it against [architecture](skill://ecs/references/architecture.md). Report missing framework pieces before feature work.
2. Draft the feature with the [design template](skill://ecs/references/design.md). Fill in the mechanical parts: the entity, relationship, and component tables, the state machines, and the interruption matrix.
3. List every open decision with its options and consequences, then stop. Never settle a decision silently.
4. Propose every new or changed component as a row of the component table. Wait for approval before writing it.
5. Implement only approved rows and cells. Anything the design does not cover returns to step 3 or 4.
6. Check the result against the [review checklist](skill://ecs/references/review.md) before reporting.

## Decisions that belong to the user

- Authority and latency: who decides, what the client predicts, what tolerance applies.
- Resolution and combination policies, such as ordering within a frame and trades.
- Ownership of state that crosses features.
- What persists, what replicates, and to whom.
- Constraints that remove cells from the interruption matrix.
- Whether a relationship fragments or uses `DontFragment`, and trade-offs between relationships and stored ids.

## Principles

- Data lives in components and behavior lives in systems. Every component has exactly one owning feature, and only that feature writes it.
- Every external input becomes a queue that a system drains in a fixed phase. Callbacks only enqueue.
- Prefer state to events. A fact that leaves no state behind is a `DontFragment` event component on its subject; facts about entities never live outside the world.
- Removal callbacks never change the world's structure; they queue the entity for a system.
- Lifetimes follow relationships and cleanup traits; deletion cleans up without code.
- Interface state lives in sources inside the view tree that shows it. The world holds only what systems need.
- Design the data before the systems, and the framework before the features.

## References

- [Design template](skill://ecs/references/design.md): the one-page feature design and the seven interruption columns.
- [Architecture](skill://ecs/references/architecture.md): world, declarations, scheduler phases, polled inputs, replication, persistence, intents, and event components.
- [Structure](skill://ecs/references/structure.md): side roots, feature folders, concept files, the one feature list, and entry scripts.
- [Patterns](skill://ecs/references/patterns.md): where state lives, `DontFragment` and inheritance, relationships, state machines, work queues, event components, time, spatial indexes, queries, signals, and optional patterns for cross-feature state.
- [Types](skill://ecs/references/types.md): jecs typing for declarations, traits, pairs, queries, signals, and hooks.
- [Networking](skill://ecs/references/network.md): polling, authority, intents, replication, replicated events, prediction, and physics ownership.
- [Review checklist](skill://ecs/references/review.md): symptoms in ECS code and designs that point at a broken rule.
- [Worked example](skill://ecs/references/example.md): a snare trap designed end to end.

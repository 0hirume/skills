# Networking

## Library requirements

Any networking layer must provide:

- **Polling**: a system iterates each frame's inbound messages, with the sender and the payload. A library that only fires callbacks is wrapped: one adapter per event appends to a queue, and a system drains it.
- **Schemas**: every payload has a declared shape that is checked on receipt.
- **Scheduled sending**: outbound messages queue during the frame and flush in `Last`.
- **Answers**: an intent can be refused, so the client can roll back predicted state.

## Authority

Decide authority per feature and record it in the design:

| Model                            | Feels                                | Trust                 | Use for                                             |
| -------------------------------- | ------------------------------------ | --------------------- | --------------------------------------------------- |
| Server decides, client waits     | Delayed by a round trip              | Full                  | Economy, inventory, progression                     |
| Client predicts, server decides  | Instant; corrections on disagreement | Full                  | Movement-adjacent actions, minigames, combat input  |
| Client decides, server validates | Instant                              | Bounded by validation | Hit detection with tolerance checks, cosmetic state |

- Every client payload is untrusted: validate shape, range, rate, ownership, and current state.
- The server rate-limits intents by elapsed time, and validates claims against plausible limits such as distance, speed, and timing.

## Intents

- One system per intent, draining it in `First`: check the sender and the rate limit, validate, apply, answer.
- Intents name things by stable identifiers or server entity ids that the server checks against the sender's ownership. Never trust a client's claim about what it owns.
- A handler whose work finishes later answers when the work completes.

## Replication

- Replicate state, not commands. Changed values go to their audience in `Last`.
- Audiences are traits on each id: nobody, the owning player, everyone, or a function of the entity. An audience that depends on state (a hidden trap visible only to its owner until it springs) is a function audience declared by the owning feature.
- Interest management: replicate entities only to players near them. A player out of range does not receive them, and the client must not assume an entity exists because its relationship target does.
- Game times come from one clock, `workspace:GetServerTimeNow()`: synchronized Unix time, valid across servers and sessions, so both replicated and saved records use it. `os.clock()` differs per machine and never leaves it. `DateTime` is only for calendar display.
- The client applies replicated state in `First`, before its own systems run.
- Server and client entity ids differ. The client maps server ids through the replication layer; payloads it sends carry server ids or stable identifiers.

## Events

- When the server knows a fact happened (a level gained, a trap sprung, an item picked up), it writes an event component on the subject and replicates it. Clients never compare replicated state with remembered values to rediscover it.
- Event components replicate only to players who can perceive them. The client applies them in `First`, its systems read them, and its events feature removes them after `Last` like its own.
- replecs tracks shared components through `world:added`, `world:changed`, and `world:removed`, and reads values with `world:get`. Both work for `DontFragment` components, so event components replicate like any other shared component. Its flush runs in `Last`, before event components are removed, so a one-frame event is sent in the frame it happened.
- Sound and visual effects are built on the client from event components and replicated state.

## Prediction and reconciliation

- The client runs the same shared pure rules as the server on its own predicted copy of the state.
- Predicted state lives in client-only components or in sources inside the view tree, never in the replicated components themselves.
- When the server's value arrives, compare it with the prediction. Ease presentation toward the server's value; snap only when the difference exceeds a tolerance.
- A refused intent rolls back the prediction it caused.
- Decide which side wins visibly when they disagree. Usually the server wins quietly and the presentation eases back.

## Latency

- Timing-sensitive input carries the client's timestamp. The server accepts it within a tolerance and judges against the history it keeps.
- Fairness is a policy decision: favoring the attacker, the defender, or neither. Record it in the design.
- Server-side history (positions, states) for rewinding is private state of the system that uses it.
- Test every networked feature under simulated latency, jitter, and packet loss.

## Physics ownership

Clients own their characters through Roblox's network ownership, so character movement is client-authoritative. To constrain a client-owned character (root, knockback, ragdoll), choose one per feature:

- The server takes ownership with `BasePart:SetNetworkOwner()`: authoritative, but the player feels the round trip.
- The owning client applies the constraint from replicated state, and the server validates position drift.
- The server anchors parts: simple, but the client sees a snap.

- Character joints are `AnimationConstraint`s. Layer procedural animation by multiplying into `Transform` in `PreSimulation`. `C0`, `C1`, `Part0`, and `Part1` are read-only aliases; never write them, and never edit rig attachment frames.
- Physics writes run in `PreSimulation`; physics reads run in `PostSimulation`.

## Streaming

- Instances outside a player's streaming radius may not exist on the client. Systems that read instances must handle them missing.
- Prefer client-built presentation from replicated data over server-placed instances, so streaming affects only what the client chooses to draw.

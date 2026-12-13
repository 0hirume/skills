# Review checklist

Symptoms that point at a broken rule elsewhere in this skill. Each one names the fix.

## Data model

- **A component one system writes and nothing else reads.** It is private memory; move it into the system's closure.
- **A large record replaced several times a second**, such as a whole quest ledger rewritten on every kill. Split the part that changes often into its own component.
- **Clusters of timestamp components** such as `opened_at`, `used_at`, `hit_at` for one behavior. One feature's state machine spread across the world; collapse it into one value.
- **Everything about the player in one record.** Each feature owns its own components on the player entity.
- **A map component keyed by entity or id.** Use a relationship, or make the keys entities.
- **A holder entity found by querying for the first match**, or a system querying for one entity. Use a singleton.
- **An `Exclusive` relationship added without checking for an existing target** where silent replacement is wrong.

## Systems

- **A system calling another feature's functions that write the world.** Write an event component, or read the owner's components.
- **A query leading with a fragmenting term when a `DontFragment` term matches far fewer entities.** Lead with the smaller pool.
- **An entity deleted in the frame it receives a final event.** Retire it.

## Events and networking

- **An event component used as a command to one specific feature.** Let the owner react to state, or use a mailbox where the game has one.
- **Events chained across systems**, each step adding a phase or a frame. Collapse the chain into the owning system.
- **A client diffing replicated state against remembered values** to rediscover an event. The server writes and replicates the event component.
- **Timing judged in server time for input the player times by what they see**, with no tolerance decision recorded.
- **Presentation driving gameplay timing**, such as animation events deciding when a hit lands on the server. Timing comes from data.

## Process

- **A component, relationship, or state machine not present in the approved design.** Return it to the user as a proposed row.
- **An optional pattern adopted before the game has its problem.** Remove it.

# Edits

When removing an idea from prose, remove its negations, contrasts, disclaimers, and references to the removal; the text must read as though the idea was never raised.

Do not add code comments unless requested or required by tooling.

# Packages

Ask before installing anything, including implicit installs by package runners. Check global mise configuration first and reuse existing installations.

# Checks

Never make checks pass by adding suppressions, weakening assertions, skipping tests, or removing validation or error handling; surface the conflict instead. An ignore or suppression I explicitly request is the exception.

For Nushell changes, run `nufmt`, `nu-lint`, and `nu --ide-check 100` on each affected script.

# Commits

Use Conventional Commits unless the repository has its own convention. Split commits by independently revertible purpose.

# Defaults

Verify defaults in source, documentation, or runtime before specifying values; omit settings that restate defaults.

# Naming

Use complete words for identifiers; no abbreviations. Represent namespaces through directory structure. Prefer one-word file and directory names; ask before creating or renaming to a multiword name (hyphens, underscores, and camel case count). Names required by a language, framework, or tool are exempt.

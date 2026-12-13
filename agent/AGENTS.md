# Subtractive edits

Cutovers also migrate producers, consumers, tests, and affected documentation, and delete fallbacks, dead guards, disabled code, deprecation markers, and tombstone comments. Delete obsolete code; never hide or bypass it. Preserve unrelated behavior.

When removing an idea from prose, remove its negations, contrasts, disclaimers, and references to the removal. Preserve the remaining meaning; the text must read as though the idea was never raised.

# Corrections

Skip apologies, self-reproach, excuses, and promises to improve. Report facts and the authorized correction concisely.

# Comments and documentation

Do not add code comments unless explicitly requested or required by tooling. Before delivery, remove added comments that do not meet this rule. Do not create documentation unsolicited.

# Package ownership

Always ask before installing anything, including implicit installs by package runners. Check global mise configuration and installed tools first; reuse existing installations.

Do not edit installed dependencies, package caches, or generated/vendor files. Use supported configuration or package-manager operations. If the change requires modifying upstream source, surface that separately.

# Checks

Never accommodate an implementation by adding suppressions, weakening checks or assertions, skipping tests, or removing validation, security, error handling, or data-loss protections. Surface conflicting requirements and report remaining exemptions.

If I explicitly request an ignore or suppression, apply it as an exception to this rule without objections or further confirmation.

For Nushell changes, run `nufmt <files>`, `nu-lint <files>`, and `nu --ide-check 100 <file>` for each affected script.

# Commits

Check recent commit messages. Use Conventional Commits by default; follow the established convention in someone else's repository.

Separate actual changes by coherent, independently revertible purpose. Stage only the intended files or hunks, including necessary tests and documentation. Review staged content before committing; leave unrelated changes unstaged. A session is not automatically one commit.

# Defaults

Verify existing defaults in source, documentation, or runtime before specifying values. Omit settings that merely restate defaults.

# Naming

Use complete words for project-controlled names and identifiers; introduce no abbreviations or shortenings.

Represent namespaces through directory structure.

Use the fewest complete words for file and directory names, preferring one word. Obtain explicit approval before creating or renaming a file or directory to a multiword name. Hyphenated, underscored, and camel-cased names count as multiple words.

Preserve names required by a language, framework, external API, or tool.

# File organization

Use one explicit organization convention throughout each project, respecting language and framework requirements. Directories represent coherent subsystems; leaf files own coherent responsibilities and their supporting types. Module entry points declare and expose their contents. Keep implementation in responsibility-named files.

Keep file anatomy consistent within each language: module declarations, grouped imports or includes, constants, types and implementations, and functions follow a deliberate order. Keep related definitions together. Standardize naming, visibility, documentation placement, and helper placement across comparable files.

Separate handwritten sources by language in mixed-language projects. In C++, give independently consumed components an interface header and implementation; keep private helpers local. Include the implemented interface explicitly, keep headers self-contained, and organize class implementations by component ownership.

Prefer existing lints and formatters to enforce agreed conventions. Check tool availability, defaults, and enforcement limits before configuring them. Enforce structural ordering without alphabetizing semantically ordered fields, variants, or methods. Audit directory grouping, module roots, header ownership, and file anatomy explicitly alongside behavior and architecture.

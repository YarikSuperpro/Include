# Working on #Include

Read [LLM.md](LLM.md) for directive grammar, macro composition, token offsets and a runnable example. The editable plugin source is `Include.luau` at the repository root.

- Change the original definition and regenerate its regions with Sync. Keep the expanded Luau checked in alongside the directives. Inspect the diff for accidental edits to unrelated regions.
- For fixed repeated UI elements, prefer local headers and generation over runtime dispatch. Keep runtime loops for data that actually varies. Preserve the existing Luau style, strict types and synchronous macro execution.
- Forward `returns,ast,index` unchanged (index is a byte offset) after `env` in delegates that need the original call site. Never write to the shared AST. Keep provider signatures separate.
- Exercise both Sync and analysis, including a second unchanged analysis and an edit that moves the directive. Verify generated regions can be regenerated. If Studio is unavailable, state which checks actually ran.

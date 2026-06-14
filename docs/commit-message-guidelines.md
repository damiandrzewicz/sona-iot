# Commit Message Guidelines

This repository uses a Conventional Commits style so commit history stays searchable, readable, and automation-friendly.

## Required format

Use this structure:

```text
<type>(<optional-scope>): <short imperative summary>

<optional body>

<optional footer>
```

Examples:

```text
feat(smoke-l432kc): add battery-voltage sampling loop
fix(openocd): restore stm32l0 target transport fallback
docs(workflow): document flashing and debug steps
chore(vscode): add CMake flash task
```

## Subject line rules

- Start with a valid prefix.
- Keep the summary short and specific.
- Use imperative mood: "add", "fix", "update", "remove".
- Describe the visible change, not the implementation process.
- Do not end the subject with a period.
- Prefer a scope when the affected area is clear, such as `vscode`, `smoke-l011k4`, `smoke-l432kc`, `modm`, `docs`, or `build`.

## Body rules

Add a body when the change is not obvious from the subject alone.

Use the body to explain:

- Why the change was needed.
- What behavior changed.
- Any important constraints, tradeoffs, or migration notes.

Keep the body factual and concise. Avoid filler such as "minor changes" or "some fixes".

## Breaking changes

Use `!` after the type or scope for breaking changes and explain the impact in the body or footer.

Examples:

```text
feat(board)!: rename board initialization API
refactor(clock)!: remove legacy RCC helper path
```

Optional footer:

```text
BREAKING CHANGE: callers must switch to Board::initialize()
```

## Allowed prefixes

### feat

Use for a new user-facing or developer-facing capability.

Use when:

- Adding a new app, board target, task, command, or workflow.
- Introducing a new firmware behavior or supported feature.

Do not use for:

- Bug fixes to existing behavior.
- Pure refactors or documentation updates.

Example:

```text
feat(smoke-l011k4): add raw-target smoke app for nucleo-l011k4
```

### fix

Use for corrections to existing behavior, regressions, runtime bugs, build issues, or broken tooling.

Use when:

- The previous behavior was wrong.
- The change restores expected flashing, debugging, build, or runtime behavior.

Example:

```text
fix(smoke-l432kc): toggle onboard LED instead of rewriting constant state
```

### docs

Use for documentation-only changes.

Use when:

- Updating guides, README files, diagrams, developer notes, or code comments.
- No production behavior or build logic changes.

Example:

```text
docs(commit): define commit message prefixes and usage rules
```

### style

Use for formatting or stylistic cleanup that does not change behavior.

Use when:

- Adjusting whitespace, ordering, punctuation, or naming presentation.
- No runtime, build, or logic impact.

Example:

```text
style(cmake): normalize JSON and task formatting
```

### refactor

Use for internal restructuring that preserves behavior.

Use when:

- Renaming internals.
- Splitting code for clarity.
- Reorganizing without changing external behavior.

Example:

```text
refactor(board): extract L011 clock setup into local board wrapper
```

### perf

Use for measurable performance, memory, power, or build-speed improvements.

Use when:

- Reducing power draw.
- Improving execution speed or code size.
- Shortening build or debug turnaround without changing behavior.

Example:

```text
perf(adc): reduce sampling overhead during battery measurement
```

### test

Use for adding or updating tests only.

Use when:

- Adding unit, integration, hardware smoke, or validation coverage.
- No production code change beyond test support.

Example:

```text
test(smoke): add validation for board clock initialization
```

### build

Use for build system, toolchain, dependency, or packaging changes.

Use when:

- Updating CMake, compiler setup, linker settings, build presets, or submodules.
- Modifying files that change how artifacts are produced.

Example:

```text
build(toolchain): pin arm-none-eabi gcc path for workspace builds
```

### ci

Use for continuous integration or automation pipeline changes.

Use when:

- Updating GitHub Actions, CI scripts, validation jobs, or release automation.

Example:

```text
ci(checks): add firmware build validation job
```

### chore

Use for repository maintenance that does not fit a user-visible feature or fix.

Use when:

- Updating editor settings, housekeeping files, local tooling, or non-functional maintenance tasks.
- The change is useful, but not a feature, fix, or documentation update.

Example:

```text
chore(vscode): add workspace debug and flash tasks
```

### revert

Use when reverting a previous commit.

Format:

```text
revert: <original subject>
```

Example:

```text
revert: feat(smoke-l432kc): add battery-voltage sampling loop
```

## Scope guidance

Use a scope when it improves clarity. Good scopes are short subsystem names, app names, or tool areas.

Recommended scopes in this repository include:

- `smoke-l011k4`
- `smoke-l432kc`
- `smoke-f446re`
- `vscode`
- `cmake`
- `openocd`
- `modm`
- `docs`
- `toolchain`

Skip the scope only when the change is truly repository-wide or the scope would add noise.

## Selection rules

Pick the prefix based on the primary outcome of the staged diff:

- New capability: `feat`
- Correct broken behavior: `fix`
- Documentation only: `docs`
- Build or dependency change: `build`
- Maintenance or editor configuration: `chore`
- Internal cleanup without behavior change: `refactor`

If a change could fit multiple types, choose the one that best describes what reviewers and future readers will care about first.

## Message quality checklist

Before finalizing a commit message, verify that it:

- Uses one allowed prefix.
- Matches the actual staged changes.
- Names the main subsystem when useful.
- Describes the result, not the activity.
- Avoids vague summaries such as `update stuff`, `misc fixes`, or `changes`.
- Includes a body when the reason or impact is not obvious.

## Preferred examples for this repository

```text
feat(smoke-l432kc): add board-specific smoke app
fix(openocd): add search path for generated wrapper config
docs(debug): explain raw-target OpenOCD setup for L011
build(modm): add upstream modm as a tracked submodule
chore(vscode): configure CMake tasks for flash and debug
```
# editor (`mbt-editor`)

Module `opraying/editor` (`supported_targets = "native+js"`): zero-OS-FFI document/editor cores (`MarkdownCore`, `HighlightCore`, `DocCore`, `RichtextCore`, `EditorCore`), read-only viewer layer (`EditorView`), and interactive editors + `FeaturePlugin` UI (`EditorUi`).

## Layout

| Path              | Role                                                                                   |
| ----------------- | -------------------------------------------------------------------------------------- |
| `MarkdownCore/`   | Pure Markdown block/inline parser (zero UI deps)                                       |
| `HighlightCore/`  | Incremental syntax highlighting tokenizer (zero UI deps)                               |
| `DocCore/`        | Document AST, schema, transactions, undo, Markdown codec (zero UI deps)                |
| `RichtextCore/`   | Rich document model, selection, and TeX math HDB1 batch rendering                      |
| `EditorCore/`     | Text buffer, display map, folds, multi-cursor, diff model, `RichEditorController`      |
| `EditorView/`     | Read-only views (`code_view`, `diff_view`, `rich_text_view`, `markdown_document`, `math_formula_view`) |
| `EditorUi/`       | Interactive `RichEditorController`/`CodeEditorController`, `rich_editor_viewport`, and `editor_plugin()` |
| `cmd/codegen/`    | Dev-only TS/JSX/Effect/Skill codegen & GuestUi verifier (excluded via `/cmd/`)          |
| `examples/playground/` | Dev-only standalone demo app (excluded via `/examples/`)                                 |
| `scripts/`        | `ci.sh` check and test runner for `native` and `js`                                    |

## Invariants

- **Zero OS FFI / host-engine imports**: Must NOT import `ui-host`, `ui-native`, `o11y`, `motion`, or any OS FFI (`objc2`, `jni`, `win32`, `linux`, `js`, `webgpu`, `webaudio`, `hermes`).
- **Lightweight `EditorView`**: `EditorView` must NOT depend on `EditorUi` so read-only consumers avoid interactive editing dependencies via DCE.
- **Single-process checking & loop bans**: Run whole-module `moon check --deny-warn` and `moon test` on `native` and `js`.
- **No machine-local paths**: Never hardcode `/Users/...`.

## Forced Recipes

| #  | Situation          | Command (from repo root) | Forbidden substitutes |
| -- | ------------------ | ------------------------ | --------------------- |
| R3 | Whole-module check | `moon check --deny-warn --target native MarkdownCore HighlightCore DocCore RichtextCore EditorCore EditorView EditorUi` and `--target js ...` | per-package loop |
| R4 | Unit tests         | `moon test --target native MarkdownCore HighlightCore DocCore RichtextCore EditorCore EditorView EditorUi` and `--target js ...` | skipping `js` target |
| R6 | Full CI gate       | `./scripts/ci.sh` | running `ci.sh` per save |

## Guardrails

- Keep `MarkdownCore`, `HighlightCore`, `DocCore`, `RichtextCore`, and `EditorCore` free of `@Ui`.
- Exclude `/cmd/` in `.moonignore`.

## Workspace & Temporary Files

- **Shared workspace**: Build/test via `source "$HOME/.cache/mbt/workspaces/core/env.sh"`. Never leave in-repo `_build/` or `.mooncakes/`.
- **Temp files (`scratchpad/`)**: Put temporary files/logs inside `scratchpad/` (gitignored & `.moonignore`d).
- **Ephemeral workspaces (exception, must expire)**: A non-core workspace is allowed ONLY for an isolated branch override, a custom member subset absent from core, or parallel-session isolation. It MUST be named with task + date (`$HOME/.cache/mbt/workspaces/<task>-<MMDD>` or `scratchpad/<task>-ws-<MMDD>`) and MUST be deleted at task end. Backstop collector: `mbt-workspace ws gc --clean` (default expiry 48h; `core` and `proofs/` are never collected). Unnamed or undated workspaces are garbage by definition.
- **Task-end cleanup contract (proof-only retention)**: A task is NOT done until cleanup runs. Delete every build workspace/directory you created (cache workspaces, trial `*-ws` dirs, in-repo `_build/`, introduced `node_modules/`/`target/`), then run `mbt-workspace ws hygiene --clean`. Retain ONLY acceptance/handoff proof under `scratchpad/proofs/<MMDD>-<task>/`: screenshots of finished pages, trimmed logs for failures/blockers, and a short report — enough for a human to verify the result and continue the work. Limits per proof dir: at most 20 files and 100 MB total (one representative screenshot per page; tail logs and redact secrets). Everything else left in `scratchpad/` becomes garbage. The final reply MUST carry a cleanup line — `Cleanup: deleted <dirs>; proofs retained at <path> (<n> files, <size>)` — no cleanup line means the task is incomplete.

## Development & Release Workflow

- **Daily loop**: Edit -> `moon fmt` -> `moon info` -> `moon check --deny-warn` (`native` + `js`) -> `moon test` (`native` + `js`) -> commit with Conventional Commits.
- **No manual versioning**: Never bump `moon.mod` `version`, tag `v*`, or run `moon publish` manually.

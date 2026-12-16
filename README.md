# `opraying/editor` (`mbt-editor`)

Standalone, zero-OS-FFI rich text, Markdown, syntax highlighting, and code/diff editor ecosystem for MoonBit (`native+js`).

## Package Architecture

- **`MarkdownCore`** — CommonMark block/inline parser (`native+js`, zero UI deps)
- **`HighlightCore`** — Incremental syntax tokenizer (`native+js`, zero UI deps)
- **`DocCore`** — Document AST, schema, marks, transactions, undo history, Markdown codec (`native+js`, zero UI deps)
- **`RichtextCore`** — Rich document layout/selection & TeX math renderer (`native+js`, zero `@Ui` deps)
- **`EditorCore`** — Rope/text buffer, display map, folds, multi-cursor, diff model, `RichEditorController` (`native+js`, zero `@Ui` deps)
- **`EditorView`** — Lightweight read-only views (`code_view`, `diff_view`, `rich_text_view`, `markdown_document`, `math_formula_view`) without editing controllers
- **`EditorUi`** — Interactive editor widgets (`rich_editor_view`, `rich_editor_viewport`, controllers) and `@EditorUi.editor_plugin()` (`FeaturePlugin[Node]`)

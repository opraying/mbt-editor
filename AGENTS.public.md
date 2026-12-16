# `opraying/editor` — Consumer Guide

## Architecture

`opraying/editor` splits pure document & editor kernels (`MarkdownCore`, `HighlightCore`, `DocCore`, `RichtextCore`, `EditorCore`) from lightweight read-only UI components (`EditorView`) and interactive editors + `FeaturePlugin[Node]` (`EditorUi`).

## Packages

- `opraying/editor/MarkdownCore` (`native+js`)
- `opraying/editor/HighlightCore` (`native+js`)
- `opraying/editor/DocCore` (`native+js`)
- `opraying/editor/RichtextCore` (`native+js`)
- `opraying/editor/EditorCore` (`native+js`)
- `opraying/editor/EditorView` (`native+js`)
- `opraying/editor/EditorUi` (`native+js`)

## Common Usage Patterns

- Use `@EditorView` (`markdown_document`, `rich_text_view`, `code_view`, `diff_view`, `math_formula_view`) for read-only rendering without pulling editing controllers.
- Register `editor:*` Guest/JSX components across Route 0 / Mode 1-3 via `@EditorUi.editor_plugin()`.

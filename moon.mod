// Zero-FFI portable editor, markdown, richtext, and syntax-highlighting core +
// read-only views (`EditorView`) + interactive `FeaturePlugin` UI (`EditorUi`) (`native+js`).

name = "opraying/editor"

version = "0.1.0"

repository = "https://github.com/opraying/mbt-editor"

readme = "README.md"

license = "Apache-2.0"

keywords = [
  "editor",
  "richtext",
  "markdown",
  "highlight",
  "diff",
  "ui",
  "moonbit",
]

preferred_target = "native"

supported_targets = "native+js"

description = "Portable zero-FFI editor ecosystem (`MarkdownCore`, `HighlightCore`, `DocCore`, `RichtextCore`, `EditorCore`), lightweight read-only views (`EditorView`), and interactive editors + `FeaturePlugin` (`EditorUi`) (`native+js`)."

import {
  "opraying/colors@0.4.3",
  "opraying/reactive@0.1.8",
  "opraying/fabric@0.5.26",
  "opraying/ui@0.6.1",
  "opraying/ui-core@0.1.0",
  "opraying/ui-kit@0.7.33",
  "opraying/caps-ui@0.1.0",
}

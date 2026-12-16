///|
pub fn[Msg, R] sample_reader() -> @Ui.ViewNode[Msg, R] {
  @EditorView.markdown_document("# mbt-editor\n\nStandalone read-only view.")
}

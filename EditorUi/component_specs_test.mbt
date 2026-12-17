///|
test "editor_component_specs lists every editor:* component" {
  let names = @EditorUi.editor_component_specs().map(fn(s) { s.js_name })
  inspect(
    names,
    content=(
      #|[editor:CodeView, editor:DiffView, editor:RichText, editor:MarkdownDocument, editor:MathFormula, editor:RichEditor]
    ),
  )
}

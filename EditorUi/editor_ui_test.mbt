///|
test "EditorUi controllers and plugin specs initialize cleanly" {
  let ed = @EditorUi.RichEditorController::from_markdown("# Title\n\nHello")
  assert_true(ed.insert_text("!"))
  assert_true(ed.to_markdown().contains("!"))
  assert_true(ed.undo())
  assert_true(ed.redo())

  let ce = @EditorUi.CodeEditorController::from_string("fn main() {\n}\n")
  ce.insert("let x = 1\n")
  assert_true(ce.text().contains("let x = 1"))
  assert_true(ce.undo())
  assert_true(ce.redo())
}

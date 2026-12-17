///|
/// Interactive `RichEditorController`, `CodeEditorController`, and `rich_editor_view`.

///|
/// Stateful rich-document controller backed by `DocCore`.
pub struct RichEditorController {
  mut state : @rt_kernel.EditorState
}

///|
pub fn RichEditorController::from_markdown(md : String) -> RichEditorController {
  let schema = @rt_kernel.default_rich_schema()
  let doc = @rt_kernel.doc_from_markdown(schema, md)
  { state: @rt_kernel.EditorState::create(schema, doc=Some(doc)), }
}

///|
pub fn RichEditorController::to_markdown(self : RichEditorController) -> String {
  @rt_kernel.doc_to_markdown(self.state.doc)
}

///|
pub fn RichEditorController::insert_text(
  self : RichEditorController,
  text : String,
) -> Bool {
  let tr = self.state.tr()
  match tr.insert_text(text) {
    Ok(_) => {
      self.state = self.state.apply(tr)
      true
    }
    Err(_) => false
  }
}

///|
pub fn RichEditorController::undo(self : RichEditorController) -> Bool {
  match @rt_kernel.undo(self.state) {
    Some((next_state, _)) => {
      self.state = next_state
      true
    }
    None => false
  }
}

///|
pub fn RichEditorController::redo(self : RichEditorController) -> Bool {
  match @rt_kernel.redo(self.state) {
    Some((next_state, _)) => {
      self.state = next_state
      true
    }
    None => false
  }
}

///|
/// Rich text edit surface backed by `rich_editor_viewport` / `@editor.RichEditorController`.
pub fn[Msg, R] rich_editor_view(
  value : String,
  on_change : (String) -> Unit,
  on_undo~ : (() -> Unit)? = None,
  on_redo~ : (() -> Unit)? = None,
  palette~ : @skin.SemanticPalette? = None,
  id~ : String = "editor-rich-editor",
) -> @Ui.ViewNode[Msg, R] {
  let _ = on_undo
  let _ = on_redo
  let pal = @skin.resolve_palette(palette)
  let ctrl = @editor.RichEditorController::from_markdown(
    value,
    viewport_width=420.0,
    line_height=20.0,
  )
  @UiKitReactive.comp_col(
    id~,
    class="w-full max-w-[36rem] self-start rounded-(--radius-card) border border-line bg-elevated p-3 gap-2",
    children=[
      @UiKitReactive.comp_text(
        "Type Markdown below (native IME) or toggle attributed spans",
        class="text-[12px] font-semibold text-muted",
      ),
      @Ui.ViewBuilder::make("ui:custom:text_area")
      .attr("id", id + "-input")
      .prop_str("class", "w-full")
      .prop_str("value", value)
      .prop_str("placeholder", "Type Markdown here...")
      .prop_num("height", 108.0)
      .on_ex("input", fn(ev) {
        on_change(ev.value())
        None
      })
      .to_node(),
      rich_editor_viewport(
        ctrl,
        viewport_width=400.0,
        viewport_height=140.0,
        on_change=Some(on_change),
        palette=Some(pal),
        id=id + "-viewport",
      ),
    ],
  )
}

///|
/// Editable code surface pairing a native `ui:custom:text_area` with live syntax-highlighted `@EditorView.code_view`.
pub fn[Msg, R] code_editor_view(
  value : String,
  on_change : (String) -> Unit,
  language~ : String = "moonbit",
  palette~ : @skin.SemanticPalette? = None,
  id~ : String = "editor-code-editor",
) -> @Ui.ViewNode[Msg, R] {
  let pal = @skin.resolve_palette(palette)
  @UiKitReactive.comp_col(
    id~,
    class="w-full rounded-(--radius-card) border border-line bg-elevated p-3 gap-2",
    children=[
      @UiKitReactive.comp_text(
        "Edit source (" + language + ")",
        class="text-[12px] font-semibold text-muted",
      ),
      @Ui.ViewBuilder::make("ui:custom:text_area")
      .attr("id", id + "-input")
      .prop_str("value", value)
      .prop_str("placeholder", "Edit code here...")
      .prop_num("width", 520.0)
      .prop_num("height", 170.0)
      .on_ex("input", fn(ev) {
        on_change(ev.value())
        None
      })
      .to_node(),
      @EditorView.code_view(
        value,
        language~,
        line_height=22.0,
        viewport_height=180.0,
        palette=Some(pal),
        id=id + "-preview",
      ),
    ],
  )
}

///|
/// Stateful code editor controller backed by `EditorCore` (`TextBuffer`, `DisplayMap`, `SelectionSet`).
pub struct CodeEditorController {
  buffer : @editor.TextBuffer
  display : @editor.DisplayMap
  selections : @editor.SelectionSet
}

///|
pub fn CodeEditorController::from_string(
  src : String,
  language~ : String = "mbt",
  wrap_cols~ : Int32? = None,
) -> CodeEditorController {
  let lang = @highlight.LanguageId::from_name(language)
  let buffer = @editor.TextBuffer::from_string(src, lang~)
  let wrap_mode = match wrap_cols {
    Some(c) if c > 0 => @editor.SoftWrap(cols=c)
    _ => @editor.NoWrap
  }
  let display = @editor.DisplayMap::new(buffer, wrap_mode~)
  { buffer, display, selections: @editor.SelectionSet::single(0), }
}

///|
pub fn CodeEditorController::insert(
  self : CodeEditorController,
  text : String,
) -> Unit {
  self.selections.insert_all(self.buffer, text)
  self.display.rebuild(self.buffer)
}

///|
pub fn CodeEditorController::backspace(self : CodeEditorController) -> Unit {
  self.selections.backspace_all(self.buffer)
  self.display.rebuild(self.buffer)
}

///|
pub fn CodeEditorController::undo(self : CodeEditorController) -> Bool {
  let ok = self.buffer.undo()
  if ok {
    self.display.rebuild(self.buffer)
  }
  ok
}

///|
pub fn CodeEditorController::redo(self : CodeEditorController) -> Bool {
  let ok = self.buffer.redo()
  if ok {
    self.display.rebuild(self.buffer)
  }
  ok
}

///|
pub fn CodeEditorController::text(self : CodeEditorController) -> String {
  self.buffer.to_string()
}

///|
pub fn CodeEditorController::toggle_fold(
  self : CodeEditorController,
  start_line : Int32,
  end_line : Int32,
) -> Bool {
  let res = self.display.folds.toggle(start_line, end_line)
  self.display.rebuild(self.buffer)
  res
}

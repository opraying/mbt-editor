///|
/// Declarative `FeaturePlugin` installers exporting read-only (`EditorView`) and
/// interactive (`EditorUi`) components for `PluginBundle` + `HostGuestUi`.

///|
fn editor_code_view_def() -> @UiKitAuthoring.ComponentDef[
  @UiKitAuthoring.BagProps,
] {
  let spec : @UiKitSpec.ComponentSpec = {
    name: "editor::CodeView",
    js_name: "editor:CodeView",
    meta: @UiKitSpec.ComponentMeta::new(role="region"),
    layer: Core,
    slots: [],
    props: [
      @UiKitSpec.PropSpec::value("code", ty=Text),
      @UiKitSpec.PropSpec::value("language", ty=Text),
      @UiKitSpec.PropSpec::value("line_height", ty=Float),
      @UiKitSpec.PropSpec::value("viewport_height", ty=Float),
      @UiKitSpec.PropSpec::value("highlight_line", ty=Int),
    ],
    events: [],
    actions: [],
  }
  @UiKitAuthoring.define_bag_component(spec, fn(c) {
    let hl = match c.props.num_opt("highlight_line") {
      Some(n) => Some(n.to_int())
      None => None
    }
    let tid = c.str("testid", default="editor-code-view")
    @EditorView.code_view(
      c.str("code"),
      language=c.str("language", default="text"),
      line_height=c.num("line_height", default=20.0),
      viewport_height=c.num("viewport_height", default=240.0),
      highlight_line=hl,
      id=tid,
    )
  })
}

///|
fn editor_diff_view_def() -> @UiKitAuthoring.ComponentDef[
  @UiKitAuthoring.BagProps,
] {
  let spec : @UiKitSpec.ComponentSpec = {
    name: "editor::DiffView",
    js_name: "editor:DiffView",
    meta: @UiKitSpec.ComponentMeta::new(role="region"),
    layer: Core,
    slots: [],
    props: [
      @UiKitSpec.PropSpec::value("before", ty=Text),
      @UiKitSpec.PropSpec::value("after", ty=Text),
      @UiKitSpec.PropSpec::value("context_lines", ty=Int),
      @UiKitSpec.PropSpec::value("dark", ty=Bool),
    ],
    events: [],
    actions: [],
  }
  @UiKitAuthoring.define_bag_component(spec, fn(c) {
    @EditorView.diff_view(
      c.str("before"),
      c.str("after"),
      context_lines=c.num("context_lines", default=3.0).to_int(),
      dark=c.bool("dark"),
      id=c.str("testid", default="editor-diff-view"),
    )
  })
}

///|
fn editor_rich_text_def() -> @UiKitAuthoring.ComponentDef[
  @UiKitAuthoring.BagProps,
] {
  let spec : @UiKitSpec.ComponentSpec = {
    name: "editor::RichText",
    js_name: "editor:RichText",
    meta: @UiKitSpec.ComponentMeta::new(role="document"),
    layer: Core,
    slots: [],
    props: [@UiKitSpec.PropSpec::value("markdown", ty=Text)],
    events: [],
    actions: [],
  }
  @UiKitAuthoring.define_bag_component(spec, fn(c) {
    @EditorView.rich_text_view(
      c.str("markdown"),
      id=c.str("testid", default="editor-rich-text"),
    )
  })
}

///|
fn editor_markdown_document_def() -> @UiKitAuthoring.ComponentDef[
  @UiKitAuthoring.BagProps,
] {
  let spec : @UiKitSpec.ComponentSpec = {
    name: "editor::MarkdownDocument",
    js_name: "editor:MarkdownDocument",
    meta: @UiKitSpec.ComponentMeta::new(role="document"),
    layer: Core,
    slots: [],
    props: [
      @UiKitSpec.PropSpec::value("source", ty=Text),
      @UiKitSpec.PropSpec::value("streaming", ty=Bool),
      @UiKitSpec.PropSpec::value("cjk_spacing", ty=Bool),
    ],
    events: [],
    actions: [],
  }
  @UiKitAuthoring.define_bag_component(spec, fn(c) {
    @EditorView.markdown_document(
      c.str("source"),
      streaming=c.bool("streaming"),
      cjk_spacing=c.bool("cjk_spacing", default=true),
      class=c.str("class"),
      id=c.str("testid", default="editor-markdown-document"),
    )
  })
}

///|
fn editor_math_formula_def() -> @UiKitAuthoring.ComponentDef[
  @UiKitAuthoring.BagProps,
] {
  let spec : @UiKitSpec.ComponentSpec = {
    name: "editor::MathFormula",
    js_name: "editor:MathFormula",
    meta: @UiKitSpec.ComponentMeta::new(role="math"),
    layer: Core,
    slots: [],
    props: [
      @UiKitSpec.PropSpec::value("formula", ty=Text),
      @UiKitSpec.PropSpec::value("font_size", ty=Float),
      @UiKitSpec.PropSpec::value("display", ty=Bool),
    ],
    events: [],
    actions: [],
  }
  @UiKitAuthoring.define_bag_component(spec, fn(c) {
    @EditorView.math_formula_view(
      c.str("formula"),
      font_size=c.num("font_size", default=18.0),
      display=c.bool("display", default=true),
      id=c.str("testid", default="editor-math-formula"),
    )
  })
}

///|
fn editor_rich_editor_def() -> @UiKitAuthoring.ComponentDef[
  @UiKitAuthoring.BagProps,
] {
  let spec : @UiKitSpec.ComponentSpec = {
    name: "editor::RichEditor",
    js_name: "editor:RichEditor",
    meta: @UiKitSpec.ComponentMeta::new(role="textbox", focusable=true),
    layer: Core,
    slots: [],
    props: [
      @UiKitSpec.PropSpec::value("value", ty=Text),
      @UiKitSpec.PropSpec::value("viewport_width", ty=Float),
      @UiKitSpec.PropSpec::value("viewport_height", ty=Float),
    ],
    events: [@UiKitSpec.EventSpec::new("change", payload=Text)],
    actions: [],
  }
  @UiKitAuthoring.define_bag_component(spec, fn(c) {
    let tid = c.str("testid", default="editor-rich-editor")
    let vw = c.num("viewport_width", default=400.0)
    let vh = c.num("viewport_height", default=140.0)
    let ctrl = @editor.RichEditorController::from_markdown(
      c.str("value"),
      viewport_width=vw,
      line_height=20.0,
    )
    rich_editor_viewport(
      ctrl,
      viewport_width=vw,
      viewport_height=vh,
      on_change=Some(fn(next_md) { c.emit("change", [Str(next_md)]) }),
      id=tid,
    )
  })
}

///|
fn editor_component_defs() -> Array[
  @UiKitAuthoring.ComponentDef[@UiKitAuthoring.BagProps],
] {
  [
    editor_code_view_def(),
    editor_diff_view_def(),
    editor_rich_text_def(),
    editor_markdown_document_def(),
    editor_math_formula_def(),
    editor_rich_editor_def(),
  ]
}

///|
/// The `ComponentSpec`s of every `editor:*` component `editor_plugin` installs:
/// the input for TS / effect binding codegen
/// (`UiKitCodegen::generate_ts_jsx_ui_for_specs`).
pub fn editor_component_specs() -> Array[@UiKitSpec.ComponentSpec] {
  editor_component_defs().map(fn(d) { d.spec() })
}

///|
/// Self-contained zero-host `FeaturePlugin` exporting `editor:*` view and editor components.
pub fn[Node] editor_plugin() -> @PluginSpec.FeaturePlugin[Node] {
  @PluginSpec.FeaturePlugin::new(name="opraying-editor", version="0.1.0", kit_defs=[
    fn(reg) {
      for d in editor_component_defs() {
        match reg.add(d) {
          Ok(_) => ()
          Err(e) => return Err(e)
        }
      }
      Ok(())
    },
  ])
}

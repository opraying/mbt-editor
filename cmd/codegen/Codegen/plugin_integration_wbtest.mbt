///|
test "editor_plugin emits TS/JSX/Effect/Skill codegen and mounts EditorView + EditorUi via GuestUi" {
  let bundle : @UiNativePlugins.PluginBundle[Int32] = @UiNativePlugins.PluginBundle::new()
  assert_true(bundle.add(@EditorUi.editor_plugin()) is Ok(_))

  let specs = bundle.component_specs()
  assert_eq(specs.length(), 6)
  let tags = specs.map(fn(s) { s.js_name })
  assert_true(tags.contains("editor:CodeView"))
  assert_true(tags.contains("editor:DiffView"))
  assert_true(tags.contains("editor:RichText"))
  assert_true(tags.contains("editor:MarkdownDocument"))
  assert_true(tags.contains("editor:MathFormula"))
  assert_true(tags.contains("editor:RichEditor"))

  let jsx = bundle.to_ts_jsx_ui(
    jsx_import_from="verx/jsx/ui-host",
    tree_import_from="verx/jsx/ui-tree",
  )
  assert_true(
    jsx.contains(
      "export function EditorCodeView(props: EditorCodeViewProps): UiNode",
    ),
  )
  assert_true(
    jsx.contains(
      "export function EditorMarkdownDocument(props: EditorMarkdownDocumentProps): UiNode",
    ),
  )
  assert_true(
    jsx.contains(
      "export function EditorRichEditor(props: EditorRichEditorProps): UiNode",
    ),
  )
  assert_true(jsx.contains("createElement(\"editor:MarkdownDocument\")"))

  let eff = bundle.to_ts_effect_ui()
  assert_true(eff.contains("export const name = \"opraying-editor\";"))
  assert_true(
    eff.contains("EditorMarkdownDocument: \"editor:MarkdownDocument\""),
  )

  let mock = @HostTesting.MockNativeHost::new(
    viewport_w=640.0,
    viewport_h=640.0,
  )
  let sess = @UiHost.UiHostSession::new(mock.host_ops())
  let guest_ui = @HostGuestUi.HostGuestUi::new(sess)
  let guest_opts = bundle.guest_kit_options(sess, strict=false).unwrap()
  let host_comp = @UiKitGuest.try_install_with_options(guest_ui, guest_opts).unwrap()

  let g : &@ui_core_guest.GuestUi = guest_ui
  let md_id = g.create("editor:MarkdownDocument").unwrap()
  g.set_prop(md_id, "source", Str("# Title\n\nHello editor plugin")).unwrap()
  g.insert_before(g.root(), md_id, None).unwrap()

  let code_id = g.create("editor:CodeView").unwrap()
  g.set_prop(code_id, "code", Str("fn main() {\n  println(1)\n}")).unwrap()
  g.set_prop(code_id, "language", Str("mbt")).unwrap()
  g.set_prop(code_id, "viewport_height", Number(120.0)).unwrap()
  g.insert_before(g.root(), code_id, None).unwrap()

  let ed_id = g.create("editor:RichEditor").unwrap()
  g.set_prop(ed_id, "value", Str("Editable **rich** paragraph")).unwrap()
  g.set_prop(ed_id, "viewport_width", Number(400.0)).unwrap()
  g.set_prop(ed_id, "viewport_height", Number(140.0)).unwrap()
  g.insert_before(g.root(), ed_id, None).unwrap()

  g.flush()

  assert_true(mock.node_by_testid("editor-markdown-document") is Some(_))
  assert_true(mock.node_by_testid("editor-code-view") is Some(_))
  assert_true(mock.node_by_testid("editor-rich-editor") is Some(_))
  assert_eq(sess.audit_layout_tree(tolerance=1.0).issues, [])

  host_comp.dispose()
}

///|
fn main {
  let bundle : @UiNativePlugins.PluginBundle[Int32] = @UiNativePlugins.PluginBundle::new()
  match bundle.add(@EditorUi.editor_plugin()) {
    Ok(_) => ()
    Err(e) => abort("failed to register editor plugin: \{e}")
  }
  let specs = bundle.component_specs()
  println("plugin=opraying-editor specs=\{specs.length()}")
  println("--- jsx-ui.ts ---")
  println(
    bundle.to_ts_jsx_ui(
      jsx_import_from="verx/jsx/ui-host",
      tree_import_from="verx/jsx/ui-tree",
    ),
  )
  println("--- effect-ui.ts ---")
  println(bundle.to_ts_effect_ui(vocabulary_name="opraying-editor"))
  println("--- SKILL.md ---")
  println(bundle.to_agent_skill_md(title="`opraying/editor` Plugin Components"))
}

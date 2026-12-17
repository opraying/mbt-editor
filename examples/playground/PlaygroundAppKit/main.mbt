///|
/// Native macOS AppKit entry point for the `mbt-editor` standalone playground.

///|
fn main {
  let app = @AppKit.ns_app()
  ignore(
    app.set_activation_policy(@AppKit.NSApplicationActivationPolicy::regular()),
  )

  let window = @UiAppKit.make_vibrant_window(
    title="mbt-editor Playground",
    width=1160.0,
    height=760.0,
    min_width=760.0,
    min_height=520.0,
  )
  let (surface, root) = @UiAppKit.mount_window(
    window,
    @app.editor_playground_app(),
    (),
    setup_session=fn(surface, sess) {
      @UiAppKit.register_default_plugins(surface, sess)
      @UiAppKit.register_system_extended_views(surface, sess)
    },
  )
  let applied_dark : Ref[Bool?] = Ref(None)
  let sync_scheme = fn() {
    let dark = root.model().dark
    if applied_dark.val != Some(dark) {
      applied_dark.val = Some(dark)
      @UiAppKit.set_app_appearance(app, Some(dark))
      root.set_dark_mode(dark)
    }
  }
  ignore(root.session().add_after_flush_hook(sync_scheme))
  sync_scheme()

  let app_del = @AppKit.app_delegate(
    should_terminate_after_last_window_closed=fn(_) { true },
    on_will_terminate=fn(_) {
      root.dispose()
      surface.close()
    },
  )
  match app_del {
    Some(del) =>
      app.set_delegate(
        Some(@AppKit.NSApplicationDelegate::from_object(del.as_object())),
      )
    None => ()
  }

  window.make_key_and_order_front()
  app.activate()
  app.run()
  ignore(app_del)
}

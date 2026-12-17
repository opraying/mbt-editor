///|
pub fn[Msg, R] sample_reader() -> @Ui.ViewNode[Msg, R] {
  @EditorView.markdown_document("# mbt-editor\n\nStandalone read-only view.")
}

///|
#derive(Eq)
pub(all) enum EditorTab {
  RichEditor
  MarkdownAndMath
  CodeAndDiff
}

///|
pub fn EditorTab::label(self : EditorTab) -> String {
  match self {
    RichEditor => "Rich Editor"
    MarkdownAndMath => "Markdown & Math"
    CodeAndDiff => "Code & Diff"
  }
}

///|
pub enum EditorPlaygroundMsg {
  SelectTab(EditorTab)
  ToggleDark
  UpdateDraft(String)
  ResetDraft
  UndoDraft
  RedoDraft
}

///|
pub struct EditorPlaygroundModel {
  tab : EditorTab
  dark : Bool
  draft : String
  draft_sig : @Reactive.Signal[String]
  code_sig : @Reactive.Signal[String]
  history : Array[String]
  future : Array[String]
}

///|
let initial_draft : String =
  #|# `opraying/editor` — Standalone Plugin
  #|
  #|Welcome to the standalone **rich editor** and **read-only document** surface.
  #|
  #|- Click a block and toggle **B** / *I* / `code` / H1
  #|- Supports Undo / Redo and live Markdown preview
  #|
  #|```moonbit
  #|let view = @EditorView.markdown_document(draft, cjk_spacing=true)
  #|```

///|
let sample_markdown_doc : String =
  #|# `mbt-editor` Read-Only Document
  #|
  #|独立插件仓库已从 `opraying/ui-kit` 完整抽离，零 OS FFI / host 依赖，可在 native 与 js 双端复用。
  #|
  #|> **Architecture**: `MarkdownCore` + `HighlightCore` + `DocCore` + `RichtextCore` + `EditorCore` -> `EditorView` & `EditorUi`
  #|
  #|1. 支持 **CJK 中英文混排间距** (`cjk_spacing=true`)
  #|2. 内置 **Markdown / RichText / Math / Code / Diff** 只读视图
  #|3. 可直接嵌入 `UiAppKit`、`Holt` 或 `verx` 应用
  #|
  #|```moonbit
  #|pub fn[Msg, R] demo(src : String) -> @Ui.ViewNode[Msg, R] {
  #|  @EditorView.markdown_document(src, cjk_spacing=true)
  #|}
  #|```

///|
let sample_mbt_code : String =
  #|pub fn fib(n : Int) -> Int {
  #|  if n <= 1 {
  #|    return n
  #|  }
  #|  fib(n - 1) + fib(n - 2)
  #|}

///|
fn section_card(
  title : String,
  children : Array[@Ui.ViewNode[EditorPlaygroundMsg, @Ui.NoEnv]],
  grow? : Bool = false,
) -> @Ui.ViewNode[EditorPlaygroundMsg, @Ui.NoEnv] {
  @UiNative.vstack(
    spacing=10.0,
    padding=@UiHostCore.Insets::all(16.0),
    fill_cross=true,
    grow~,
    surface=Card,
    corner_radius=10.0,
    [
      @UiNative.label(
        title,
        font_size=13.0,
        weight=Semibold,
        color=Secondary,
      ),
      ..children,
    ],
  )
}

///|
fn tab_button(
  tab : EditorTab,
  active : Bool,
) -> @Ui.ViewNode[EditorPlaygroundMsg, @Ui.NoEnv] {
  @UiNative.button(
    tab.label(),
    on_press=SelectTab(tab),
    variant=if active { "primary" } else { "secondary" },
  )
}

///|
pub fn editor_playground_app() -> @Ui.UiComp[
  Unit,
  EditorPlaygroundModel,
  EditorPlaygroundMsg,
  @Ui.NoEnv,
] {
  @Ui.UiComp::make(
    "EditorPlaygroundApp",
    init=fn(ctx) {
      ctx.set({
        tab: RichEditor,
        dark: false,
        draft: initial_draft,
        draft_sig: @Reactive.Signal::new(initial_draft),
        code_sig: @Reactive.Signal::new(sample_mbt_code),
        history: [],
        future: [],
      })
    },
    update=fn(ctx, msg) {
      let m = ctx.model()
      match msg {
        SelectTab(tab) => ctx.set({ ..m, tab, })
        ToggleDark => ctx.set({ ..m, dark: !m.dark, })
        UpdateDraft(next) => {
          let cur = m.draft_sig.get()
          if cur == next {
            ctx.set(m)
          } else {
            let hist = m.history.copy()
            hist.push(cur)
            ignore(m.draft_sig.set(next))
            ctx.set({ ..m, draft: next, history: hist, future: [], })
          }
        }
        ResetDraft => {
          let cur = m.draft_sig.get()
          let hist = m.history.copy()
          hist.push(cur)
          ignore(m.draft_sig.set(initial_draft))
          ctx.set({ ..m, draft: initial_draft, history: hist, future: [], })
        }
        UndoDraft =>
          if m.history.is_empty() {
            ctx.set(m)
          } else {
            let hist = m.history.copy()
            let prev = hist.pop().unwrap_or(initial_draft)
            let fut = m.future.copy()
            fut.push(m.draft_sig.get())
            ignore(m.draft_sig.set(prev))
            ctx.set({ ..m, draft: prev, history: hist, future: fut, })
          }
        RedoDraft =>
          if m.future.is_empty() {
            ctx.set(m)
          } else {
            let fut = m.future.copy()
            let next = fut.pop().unwrap_or(m.draft)
            let hist = m.history.copy()
            hist.push(m.draft_sig.get())
            ignore(m.draft_sig.set(next))
            ctx.set({ ..m, draft: next, history: hist, future: fut, })
          }
      }
    },
    view=fn(h, model) {
      let palette = @UiKitSkinCore.default_skin().palette_for(model.dark)
      let live_draft = h.read_signal(model.draft_sig)
      let live_code = h.read_signal(model.code_sig)
      let title_block = @UiNative.vstack(spacing=2.0, [
        @UiNative.label(
          "mbt-editor Playground",
          font_size=16.0,
          weight=Semibold,
          color=Primary,
        ),
        @UiNative.label(
          "opraying/editor · standalone plugin",
          font_size=11.0,
          color=Secondary,
        ),
      ])
      let header = @UiNative.hstack(
        spacing=10.0,
        align=Center,
        padding=@UiHostCore.Insets::make(
          top=8.0,
          bottom=10.0,
          left=20.0,
          right=20.0,
        ),
        titlebar_safe_area=true,
        window_drag=true,
        testid="editor-header",
        [
          title_block,
          @UiNative.spacer(),
          tab_button(RichEditor, model.tab == RichEditor),
          tab_button(MarkdownAndMath, model.tab == MarkdownAndMath),
          tab_button(CodeAndDiff, model.tab == CodeAndDiff),
          @UiNative.spacer(),
          @UiNative.button(
            if model.dark { "Light" } else { "Dark" },
            on_press=ToggleDark,
            testid="editor-scheme",
          ),
        ],
      )

      let page : @Ui.ViewNode[EditorPlaygroundMsg, @Ui.NoEnv] = match
        model.tab {
        RichEditor => {
          let toolbar = @UiNative.hstack(spacing=8.0, align=Center, [
            @UiNative.label(
              "EditorUi + Live Markdown Preview",
              font_size=12.0,
              weight=Medium,
              color=Secondary,
            ),
            @UiNative.spacer(),
            @UiNative.button(
              "Append Sample",
              on_press=UpdateDraft(
                live_draft + "\n\n> Added live note from `EditorPlayground`.",
              ),
            ),
            @UiNative.button(
              "Undo",
              on_press=UndoDraft,
              disabled=model.history.is_empty(),
            ),
            @UiNative.button(
              "Redo",
              on_press=RedoDraft,
              disabled=model.future.is_empty(),
            ),
            @UiNative.button("Reset", on_press=ResetDraft),
          ])
          let left_card = section_card(
            "Interactive Rich Editor (@EditorUi.rich_editor_view)",
            [
              @EditorUi.rich_editor_view(
                live_draft,
                fn(next) { ignore(model.draft_sig.set(next)) },
                palette=Some(palette),
                id="playground-rich-editor",
              ),
            ],
            grow=true,
          )
          let right_card = section_card(
            "Read-Only Live Output (@EditorView.markdown_document)",
            [@EditorView.markdown_document(live_draft, cjk_spacing=true)],
            grow=true,
          )
          @UiNative.vstack(spacing=14.0, fill_cross=true, [
            toolbar,
            @UiNative.hstack(
              spacing=16.0,
              align=Start,
              [left_card, right_card],
            ),
          ])
        }
        MarkdownAndMath =>
          @UiNative.vstack(spacing=16.0, fill_cross=true, [
            section_card(
              "Markdown Document (@EditorView.markdown_document)",
              [
                @EditorView.markdown_document(
                  sample_markdown_doc,
                  cjk_spacing=true,
                ),
              ],
            ),
            section_card(
              "Math Formulas (@EditorView.math_formula_view)",
              [
                @EditorView.math_formula_view(
                  "\\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}",
                  font_size=22.0,
                  display=true,
                  palette=Some(palette),
                ),
                @EditorView.math_formula_view(
                  "\\int_0^\\infty e^{-x^2}\\,dx = \\frac{\\sqrt{\\pi}}{2}",
                  font_size=20.0,
                  display=true,
                  palette=Some(palette),
                ),
              ],
            ),
            section_card(
              "Rich Text View (@EditorView.rich_text_view)",
              [@EditorView.rich_text_view(sample_markdown_doc, palette=Some(palette))],
            ),
          ])
        CodeAndDiff =>
          @UiNative.vstack(spacing=16.0, fill_cross=true, [
            section_card(
              "Live Code Editor + Syntax Highlighting (@EditorUi.code_editor_view)",
              [
                @EditorUi.code_editor_view(
                  live_code,
                  fn(next) { ignore(model.code_sig.set(next)) },
                  language="moonbit",
                  palette=Some(palette),
                ),
              ],
            ),
            section_card(
              "Live Unified Diff vs Original (@EditorView.diff_view)",
              [
                @EditorView.diff_view(
                  sample_mbt_code,
                  live_code,
                  context_lines=2,
                  palette=Some(palette),
                  dark=model.dark,
                ),
              ],
            ),
          ])
      }

      let footer = @UiNative.hstack(
        spacing=12.0,
        padding=@UiHostCore.Insets::xy(20.0, 6.0),
        [
          @UiNative.label(
            "opraying/editor · " + model.tab.label(),
            font_size=11.0,
            color=Tertiary,
          ),
          @UiNative.spacer(),
          @UiNative.label(
            if model.dark { "dark" } else { "light" },
            font_size=11.0,
            color=Tertiary,
          ),
        ],
      )

      @UiNative.vstack(
        spacing=0.0,
        fill_cross=true,
        grow=true,
        surface=Window,
        testid="editor-playground-root",
        [
          header,
          @UiNative.divider(),
          @UiNative.scroll(
            spacing=16.0,
            padding=@UiHostCore.Insets::xy(20.0, 16.0),
            grow=true,
            testid="editor-scroll",
            [page],
          ),
          @UiNative.divider(),
          footer,
        ],
      )
    },
  )
}

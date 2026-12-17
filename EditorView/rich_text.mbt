///|
/// Read-only document viewers (`math_formula_view`, `rich_text_view`,
/// `diff_view`, `markdown_document`) backed by `MarkdownCore`, `RichtextCore`, and `EditorCore`.

///|
fn color_from_argb(hex : UInt32) -> @color.Color {
  let rgb = if hex <= 0xFFFFFFU { hex } else { hex & 0xFFFFFFU }
  @color.Color::from_rgb_hex(rgb)
}

///|
/// Render a TeX math expression using `@richtext.{parse_tex_math,layout_math,render_math_batch}`.
pub fn[Msg, R] math_formula_view(
  tex : String,
  font_size~ : Double = 16.0,
  display~ : Bool = true,
  color~ : UInt32? = None,
  palette~ : @skin.SemanticPalette? = None,
  id~ : String = "",
) -> @Ui.ViewNode[Msg, R] {
  let pal = @skin.resolve_palette(palette)
  let ast = @richtext.parse_tex_math(tex)
  let mbox = @richtext.layout_math(ast, font_size~, display~)
  let c_hex = color.unwrap_or(pal.label)
  let padding = 6.0
  let batch = @richtext.render_math_batch(
    mbox,
    color=color_from_argb(c_hex),
    padding~,
  )
  let w = (mbox.width + padding * 2.0).max(24.0)
  let h = (mbox.height() + padding * 2.0).max(20.0)
  let wi = w.round().to_int().max(1)
  let hi = h.round().to_int().max(1)
  let canvas = @UiKitReactive.comp_canvas(
    wi,
    hi,
    draw_batch=Some(batch),
    extra_props=[("mathTex", tex)],
    id=if id != "" { id + "-canvas" } else { "" },
  )
  @UiKitReactive.comp_col(
    id~,
    class="overflow-hidden rounded-md self-start shrink-0 bg-surface border border-line p-2",
    width=Some(w + 16.0),
    height=Some(h + 16.0),
    children=[canvas],
  )
}

///|
/// Compute normalized clipboard export text for a reported selection over markdown.
pub fn rich_selected_markdown(
  markdown_src : String,
  reported : @richtext.ReportedSelection,
  format~ : @richtext.TextSelectionFormat = @richtext.Markdown,
) -> String {
  let doc = @richtext.RichDoc::from_markdown(markdown_src)
  @richtext.selected_text(
    doc,
    @richtext.DocumentSource::Markdown(markdown_src),
    reported,
    format,
  )
}

///|
fn split_inline_wrap_tokens(s : String) -> Array[String] {
  if !s.contains(" ") {
    return [s]
  }
  let out : Array[String] = []
  let mut cur = StringBuilder()
  let mut started = false
  for ch in s {
    if ch == ' ' {
      if started {
        cur.write_char(ch)
        out.push(cur.to_string())
        cur = StringBuilder()
        started = false
      } else {
        out.push(" ")
      }
    } else {
      cur.write_char(ch)
      started = true
    }
  }
  if started {
    out.push(cur.to_string())
  }
  out
}

///|
fn[Msg, R] rich_inline_walk(
  items : Array[@richtext.RichInline],
  pal : @skin.SemanticPalette,
  out : Array[@Ui.ViewNode[Msg, R]],
  base_cls : String,
  bold : Bool,
  em : Bool,
) -> Unit {
  for inl in items {
    match inl {
      Text(t) => {
        let mut cls = base_cls
        if bold {
          cls = cls + " font-bold"
        }
        if em {
          cls = cls + " italic"
        }
        for tok in split_inline_wrap_tokens(t) {
          out.push(
            @UiKitReactive.comp_text(tok, class=cls, color=Some(pal.label)),
          )
        }
      }
      Code(t) =>
        out.push(
          @UiKitReactive.comp_text(
            t,
            class=base_cls + " font-mono px-1 rounded",
            color=Some(pal.success),
            bg=Some(pal.surface),
          ),
        )
      Strong(kids) => rich_inline_walk(kids, pal, out, base_cls, true, em)
      Em(kids) => rich_inline_walk(kids, pal, out, base_cls, bold, true)
      Link(text~, href~) => {
        let _ = href
        rich_inline_walk(text, pal, out, base_cls, bold, em)
      }
      Math(tex~) =>
        out.push(
          math_formula_view(
            tex,
            font_size=14.0,
            display=false,
            palette=Some(pal),
          ),
        )
      Image(alt~, src~) => {
        let _ = src
        out.push(@UiKitReactive.comp_text(alt, class=base_cls + " text-muted"))
      }
      HardBreak => out.push(@UiKitReactive.comp_text(" ", class=base_cls))
    }
  }
}

///|
fn[Msg, R] rich_inline_nodes(
  inlines : Array[@richtext.RichInline],
  pal : @skin.SemanticPalette,
  base_cls~ : String = "text-sm",
) -> Array[@Ui.ViewNode[Msg, R]] {
  let out : Array[@Ui.ViewNode[Msg, R]] = []
  rich_inline_walk(inlines, pal, out, base_cls, false, false)
  out
}

///|
fn[Msg, R] rich_inline_line(
  inlines : Array[@richtext.RichInline],
  pal : @skin.SemanticPalette,
  base_cls~ : String = "text-sm",
) -> @Ui.ViewNode[Msg, R] {
  let spans = rich_inline_nodes(inlines, pal, base_cls~)
  @UiKitReactive.comp_row(
    class="flex-wrap items-baseline gap-0",
    children=spans,
  )
}

///|
/// Structured rich-text reader built over `@richtext.RichDoc::from_markdown`.
pub fn[Msg, R] rich_text_view(
  source : String,
  palette~ : @skin.SemanticPalette? = None,
  id~ : String = "editor-rich-text",
) -> @Ui.ViewNode[Msg, R] {
  let pal = @skin.resolve_palette(palette)
  let doc = @richtext.RichDoc::from_markdown(source)
  let children : Array[@Ui.ViewNode[Msg, R]] = []
  for blk in doc.blocks {
    match blk {
      Heading(level~, content~) => {
        let cls = match level {
          1 => "text-2xl"
          2 => "text-xl"
          _ => "text-base"
        }
        children.push(
          rich_inline_line(content, pal, base_cls=cls + " font-bold"),
        )
      }
      Paragraph(inlines) => children.push(rich_inline_line(inlines, pal))
      CodeBlock(lang~, code~) =>
        children.push(
          code_view(
            code,
            language=lang,
            viewport_height=140.0,
            palette=Some(pal),
            id="",
          ),
        )
      MathBlock(tex~) =>
        children.push(
          math_formula_view(
            tex,
            font_size=16.0,
            display=true,
            palette=Some(pal),
          ),
        )
      ThematicBreak => children.push(@UiKitReactive.divider())
      _ =>
        children.push(
          rich_inline_line(
            {
              let sub : @richtext.RichDoc = { blocks: [blk], }
              [@richtext.RichInline::Text(sub.plain_text())]
            },
            pal,
          ),
        )
    }
  }
  @UiKitReactive.comp_col(id~, class="w-full gap-2 self-start", children~)
}

///|
fn is_dark_hex(hex : UInt32) -> Bool {
  let rgb = if hex <= 0xFFFFFFU { hex } else { hex & 0xFFFFFFU }
  let r = (rgb >> 16) & 0xFFU
  let g = (rgb >> 8) & 0xFFU
  let b = rgb & 0xFFU
  r * 299U + g * 587U + b * 114U < 128000U
}

///|
/// Unified code diff viewer powered by `EditorCore`'s `DiffModel`.
pub fn[Msg, R] diff_view(
  old_source : String,
  new_source : String,
  context_lines~ : Int32 = 3,
  palette~ : @skin.SemanticPalette? = None,
  dark~ : Bool = false,
  id~ : String = "editor-diff-view",
) -> @Ui.ViewNode[Msg, R] {
  let pal = @skin.resolve_palette(palette)
  let effective_dark = dark || is_dark_hex(pal.canvas)
  let model = @editor.DiffModel::compute(old_source, new_source, context_lines~)
  let urows = model.unified_rows()
  let row_nodes : Array[@Ui.ViewNode[Msg, R]] = []
  for r in urows {
    let (prefix, bg_hex, fg_hex) = match r.kind {
      @editor.Added =>
        ("+", if effective_dark { 0x064e3bU } else { 0xdcfce7U }, pal.success)
      @editor.Deleted =>
        ("-", if effective_dark { 0x7f1d1dU } else { 0xfee2e2U }, pal.danger)
      @editor.HunkHeader => (" ", pal.raised, pal.accent)
      @editor.Equal | @editor.Spacer => (" ", pal.canvas, pal.label)
    }
    let ln_str = match r.new_line {
      Some(n) => "\{n + 1}"
      None =>
        match r.old_line {
          Some(o) => "\{o + 1}"
          None => ""
        }
    }
    row_nodes.push(
      @UiKitReactive.comp_row(
        class="w-full px-2 py-0.5 gap-2 items-center",
        bg=Some(bg_hex),
        children=[
          @UiKitReactive.comp_text(
            ln_str,
            class="text-[12px] font-mono w-8 text-right",
            color=Some(pal.muted),
          ),
          @UiKitReactive.comp_text(
            prefix,
            class="text-[12px] font-mono w-5 shrink-0",
            color=Some(fg_hex),
          ),
          @UiKitReactive.comp_text(
            r.text,
            class="text-[12px] font-mono flex-1",
            color=Some(fg_hex),
          ),
        ],
      ),
    )
  }
  @UiKitReactive.comp_col(
    id~,
    class="w-full rounded-lg border border-line overflow-hidden",
    bg=Some(pal.canvas),
    children=row_nodes,
  )
}

///|
fn spans_plain_text(
  spans : Array[@markdown.Span],
  cjk_spacing : Bool,
) -> String {
  let sb = StringBuilder()
  for sp in spans {
    sb.write_string(sp.text)
  }
  let raw = sb.to_string()
  if cjk_spacing {
    let (marked, _) = @markdown.mark_cjk_flanks(raw)
    @markdown.strip_cjk_marks(marked)
  } else {
    raw
  }
}

///|
fn[Msg, R] md_paragraph(
  text : String,
  class~ : String = "text-sm text-label",
) -> @Ui.ViewNode[Msg, R] {
  @Ui.ViewBuilder::make(@UiHostCore.NativeKind::Paragraph.tag())
  .prop_str("text", text)
  .prop_str("class", class)
  .text_child(text)
}

///|
fn[Msg, R] render_markdown_block_view(
  block : @markdown.Block,
  cjk_spacing : Bool,
) -> @Ui.ViewNode[Msg, R] {
  match block {
    H1(spans~, ..) =>
      @UiKitReactive.comp_text(
        spans_plain_text(spans, cjk_spacing),
        class="text-2xl font-bold text-label",
      )
    H2(spans~, ..) =>
      @UiKitReactive.comp_text(
        spans_plain_text(spans, cjk_spacing),
        class="text-xl font-bold text-label",
      )
    H3(spans~, ..) =>
      @UiKitReactive.comp_text(
        spans_plain_text(spans, cjk_spacing),
        class="text-lg font-semibold text-label",
      )
    P(spans~, ..) => md_paragraph(spans_plain_text(spans, cjk_spacing))
    Li(spans~, marker~, depth~, checked~, ..) => {
      let prefix = match checked {
        Some(true) => "[x] "
        Some(false) => "[ ] "
        None => marker + " "
      }
      let indent = (depth.to_double() * 14.0).max(0.0)
      @Ui.ViewBuilder::make(@UiHostCore.NativeKind::HStack.tag())
      .prop_str("class", "w-full gap-1")
      .prop_num("pad_left", indent)
      .children([
        md_paragraph(
          prefix + spans_plain_text(spans, cjk_spacing),
          class="text-sm text-label flex-1 min-w-0",
        ),
      ])
    }
    Quote(spans~, ..) =>
      @UiKitReactive.comp_col(
        class="bg-surface border-l-2 border-line rounded-[6px] px-3 py-2",
        children=[
          md_paragraph(
            spans_plain_text(spans, cjk_spacing),
            class="text-sm text-muted",
          ),
        ],
      )
    Callout(callout=callout_kind, spans~, ..) => {
      let tone = match callout_kind {
        Note => "info"
        Tip => "success"
        Important | Warning => "warning"
        Caution => "danger"
      }
      @UiKit.callout(
        [
          @UiKitReactive.comp_text(
            spans_plain_text(spans, cjk_spacing),
            class=@skin.part_class(@skin.default_design(), "callout.detail"),
          ),
        ],
        title=@markdown.callout_kind_name(callout_kind),
        tone~,
      )
    }
    Code(text~, language~, ..) => {
      let lang = if language != "" { language } else { "plain" }
      @UiKitReactive.comp_col(
        class="bg-surface border border-line rounded-[8px] p-2.5 gap-1",
        children=[
          @UiKitReactive.comp_text(
            lang,
            class="text-[12px] text-muted font-semibold",
          ),
          @UiKitReactive.comp_text(
            text,
            class="text-[12px] font-mono text-label",
          ),
        ],
      )
    }
    Hr(..) => @UiKitReactive.divider()
    Table(rows~, ..) => {
      let row_nodes : Array[@Ui.ViewNode[Msg, R]] = []
      for row_cells in rows {
        let cell_nodes : Array[@Ui.ViewNode[Msg, R]] = []
        for cell in row_cells {
          let cls = if cell.header {
            "flex-1 text-[12px] font-bold text-label"
          } else {
            "flex-1 text-[12px] text-muted"
          }
          cell_nodes.push(
            @UiKitReactive.comp_text(
              spans_plain_text(cell.spans, cjk_spacing),
              class=cls,
            ),
          )
        }
        row_nodes.push(
          @UiKitReactive.comp_row(
            class="w-full gap-2 px-2 py-1 bg-surface border border-line rounded-[6px]",
            children=cell_nodes,
          ),
        )
      }
      @UiKitReactive.comp_col(class="w-full gap-1", children=row_nodes)
    }
    Details(summary~, body~, ..) =>
      @UiKitReactive.comp_col(
        class="bg-surface border border-line rounded-[8px] p-3 gap-1",
        children=[
          @UiKitReactive.comp_text(
            spans_plain_text(summary, cjk_spacing),
            class="text-sm font-semibold text-label",
          ),
          @UiKitReactive.comp_text(body, class="text-[12px] text-muted"),
        ],
      )
    Math(source~, ..) =>
      @UiKitReactive.comp_text(
        source,
        class="text-sm font-mono text-label bg-surface px-2 py-1 rounded-[6px]",
      )
  }
}

///|
/// Render a Markdown string (with streaming repair & CJK flanking spacing) into an `@Ui.ViewNode`.
pub fn[Msg, R] markdown_document(
  source : String,
  streaming~ : Bool = false,
  cjk_spacing~ : Bool = true,
  class~ : String = "",
  id~ : String = "",
) -> @Ui.ViewNode[Msg, R] {
  let effective = if streaming {
    @markdown.repair_streaming(source)
  } else {
    source
  }
  let blocks = @markdown.parse_markdown(effective)
  let children = blocks.map(fn(b) { render_markdown_block_view(b, cjk_spacing) })
  @UiKitReactive.comp_col(id~, class="w-full gap-2 \{class}", children~)
}

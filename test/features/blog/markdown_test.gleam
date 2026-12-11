import components/icons
import features/blog/embed.{LinkCard}
import features/blog/images.{Size}
import features/blog/markdown.{Section}
import features/blog/markdown/inline.{type Image, Image}
import gleam/javascript/promise.{type Promise}
import gleam/list
import gleam/option.{None, Some}
import gleam/string
import lustre/attribute
import lustre/element
import lustre/element/html

fn render(markdown: String) -> Promise(String) {
  render_with(markdown, fn(src) { Image(src:, size: None, srcset: None) })
}

fn render_with(
  markdown: String,
  image: fn(String) -> Image,
) -> Promise(String) {
  let embed_view = fn(embed) {
    case embed {
      LinkCard(url:) -> html.a([attribute.href(url)], [])
      _ -> element.none()
    }
    |> promise.resolve
  }
  use elements <- promise.map(markdown.render(markdown, image, embed_view))

  list.map(elements, element.to_string) |> string.concat
}

fn heading(id: String) -> String {
  let anchor = icons.hashtag([attribute.aria_hidden(True)])

  "<h2 id=\""
  <> id
  <> "\"><span>Heading</span><a aria-label=\"Link to Heading\" href=\"#"
  <> id
  <> "\">"
  <> element.to_string(anchor)
  <> "</a></h2>"
}

fn callout(
  name: String,
  label: String,
  icon: icons.Icon(msg),
  body: String,
) -> String {
  "<div data-callout=\""
  <> name
  <> "\" role=\"note\"><p>"
  <> element.to_string(icon([attribute.aria_hidden(True)]))
  <> label
  <> "</p>"
  <> body
  <> "</div>"
}

pub fn embeds_are_collected_from_nested_blocks_test() {
  let markdown =
    "<LinkCard url=\"https://example.com/a\" />\n\n> <LinkCard url=\"https://example.com/b\" />\n\n<LinkCard />\n"

  let embeds = markdown.embeds(markdown)

  assert embeds
    == [LinkCard("https://example.com/a"), LinkCard("https://example.com/b")]
}

pub fn sections_get_same_ids_as_headings_test() {
  let markdown = "## A\n\n### B\n\n> ## A\n\n## A\n"

  let sections = markdown.sections(markdown)

  assert sections
    == [
      Section(level: 2, id: "a", title: "A"),
      Section(level: 3, id: "b", title: "B"),
      Section(level: 2, id: "a-1", title: "A"),
      Section(level: 2, id: "a-2", title: "A"),
    ]
}

pub fn duplicate_headings_get_unique_ids_test() {
  let markdown = "## Heading\n\n## Heading\n"

  use html <- promise.map(render(markdown))

  assert html == heading("heading") <> heading("heading-1")
}

pub fn quoted_headings_share_id_numbering_test() {
  let markdown = "## Heading\n\n> ## Heading\n"

  use html <- promise.map(render(markdown))

  assert html
    == heading("heading")
    <> "<blockquote>"
    <> heading("heading-1")
    <> "</blockquote>"
}

pub fn each_alert_type_becomes_its_own_callout_test() {
  let markdown =
    "> [!NOTE]\n> a\n\n> [!TIP]\n> b\n\n> [!IMPORTANT]\n> c\n\n> [!WARNING]\n> d\n\n> [!CAUTION]\n> e\n"

  use html <- promise.map(render(markdown))

  assert html
    == callout("note", "Note", icons.info_circle, "<p>a</p>")
    <> callout("tip", "Tip", icons.light_bulb, "<p>b</p>")
    <> callout("important", "Important", icons.chat_bubble_warning, "<p>c</p>")
    <> callout("warning", "Warning", icons.warning_triangle, "<p>d</p>")
    <> callout("caution", "Caution", icons.warning_hexagon, "<p>e</p>")
}

pub fn alert_marker_is_case_insensitive_test() {
  let markdown = "> [!note]\n> a\n"

  use html <- promise.map(render(markdown))

  assert html == callout("note", "Note", icons.info_circle, "<p>a</p>")
}

pub fn alert_content_may_start_after_blank_line_test() {
  let markdown = "> [!NOTE]\n>\n> a\n"

  use html <- promise.map(render(markdown))

  assert html == callout("note", "Note", icons.info_circle, "<p>a</p>")
}

pub fn alert_marker_followed_by_text_is_quote_test() {
  let markdown = "> [!NOTE] a\n"

  use html <- promise.map(render(markdown))

  assert html == "<blockquote><p>[!NOTE] a</p></blockquote>"
}

pub fn alert_without_content_is_quote_test() {
  let markdown = "> [!NOTE]\n"

  use html <- promise.map(render(markdown))

  assert html == "<blockquote><p>[!NOTE]</p></blockquote>"
}

pub fn unknown_alert_type_is_quote_test() {
  let markdown = "> [!INFO]\n> a\n"

  use html <- promise.map(render(markdown))

  assert html == "<blockquote><p>[!INFO]\na</p></blockquote>"
}

pub fn nested_alert_is_quote_test() {
  let markdown = "- > [!NOTE]\n  > a\n"

  use html <- promise.map(render(markdown))

  assert html == "<ul><li><blockquote><p>[!NOTE]\na</p></blockquote></li></ul>"
}

pub fn soft_break_between_japanese_is_removed_test() {
  let markdown = "あ\nい\n"

  use html <- promise.map(render(markdown))

  assert html == "<p>あい</p>"
}

pub fn soft_break_after_japanese_punctuation_is_removed_test() {
  let markdown = "あ。\na\n"

  use html <- promise.map(render(markdown))

  assert html == "<p>あ。a</p>"
}

pub fn soft_break_next_to_ascii_is_kept_test() {
  let markdown = "あ\na\n"

  use html <- promise.map(render(markdown))

  assert html == "<p>あ\na</p>"
}

pub fn tight_list_items_have_no_paragraphs_test() {
  let markdown = "- a\n- b\n"

  use html <- promise.map(render(markdown))

  assert html == "<ul><li>a</li><li>b</li></ul>"
}

pub fn loose_list_items_have_paragraphs_test() {
  let markdown = "- a\n\n- b\n"

  use html <- promise.map(render(markdown))

  assert html == "<ul><li><p>a</p></li><li><p>b</p></li></ul>"
}

pub fn table_is_scrollable_and_keeps_alignment_test() {
  let markdown = "| a |\n| :-: |\n| b |\n"

  use html <- promise.map(render(markdown))

  assert html
    == "<div class=\"overflow-x-auto\" tabindex=\"0\"><table><thead><tr><th style=\"text-align:center;\">a</th></tr></thead><tbody><tr><td style=\"text-align:center;\">b</td></tr></tbody></table></div>"
}

pub fn code_block_title_becomes_caption_test() {
  let markdown = "```ts title=\"index.ts\"\na\n```\n"

  use html <- promise.map(render(markdown))

  assert html
    == "<figure><figcaption>index.ts</figcaption><pre class=\"overflow-x-auto\" tabindex=\"0\"><code>a</code></pre></figure>"
}

pub fn emphasis_after_image_becomes_caption_test() {
  let markdown = "![a](https://example.com/a.png)\n_b_\n"

  use html <- promise.map(render(markdown))

  assert html
    == "<figure><img alt=\"a\" loading=\"lazy\" src=\"https://example.com/a.png\"><figcaption>b</figcaption></figure>"
}

pub fn image_reserves_size_and_offers_srcset_test() {
  let markdown = "![a](./a.webp)"
  let image = fn(_) {
    Image(
      src: "/blog/post/a.webp",
      size: Some(Size(width: 16, height: 9)),
      srcset: Some("/a.webp 16w"),
    )
  }

  use html <- promise.map(render_with(markdown, image))

  assert html
    == "<p><img alt=\"a\" height=\"9\" loading=\"lazy\" sizes=\"auto, (min-width: 45rem) 42rem, calc(100vw - 3rem)\" src=\"/blog/post/a.webp\" srcset=\"/a.webp 16w\" width=\"16\"></p>"
}

pub fn external_link_opens_in_new_tab_test() {
  let markdown = "[a](https://example.com)\n"
  let icon = icons.arrow_up_right([attribute.aria_hidden(True)])

  use html <- promise.map(render(markdown))

  assert html
    == "<p><a href=\"https://example.com\" rel=\"noopener\" target=\"_blank\">a"
    <> element.to_string(icon)
    <> "<span class=\"sr-only\"> (opens in a new tab)</span></a></p>"
}

pub fn internal_link_opens_in_same_tab_test() {
  let markdown = "[a](/b)\n"

  use html <- promise.map(render(markdown))

  assert html == "<p><a href=\"/b\">a</a></p>"
}

pub fn embed_tag_is_rendered_as_embed_test() {
  let markdown = "<LinkCard url=\"https://example.com\" />\n"

  use html <- promise.map(render(markdown))

  assert html == "<a href=\"https://example.com\"></a>"
}

pub fn multiline_embed_tag_is_rendered_as_embed_test() {
  let markdown = "<LinkCard\n  url=\"https://example.com\"\n/>\n"

  use html <- promise.map(render(markdown))

  assert html == "<a href=\"https://example.com\"></a>"
}

pub fn invalid_embed_shows_error_test() {
  let markdown = "<LinkCard />\n"

  use html <- promise.map(render(markdown))

  assert html
    == "<p class=\"text-sm text-danger\">&lt;LinkCard&gt; requires a url attribute.</p>"
}

pub fn raw_html_block_shows_error_test() {
  let markdown = "<div>\n</div>\n"

  use html <- promise.map(render(markdown))

  assert html
    == "<p class=\"text-sm text-danger\">&lt;div&gt;\n&lt;/div&gt; is not an embed.</p>"
}

pub fn html_comments_are_dropped_test() {
  let markdown = "<!-- a -->\n\nb <!-- c -->\n"

  use html <- promise.map(render(markdown))

  assert html == "<p>b </p>"
}

pub fn inline_html_is_escaped_test() {
  let markdown = "a <b>b</b>\n"

  use html <- promise.map(render(markdown))

  assert html == "<p>a &lt;b&gt;b&lt;/b&gt;</p>"
}

pub fn footnote_and_reference_link_to_each_other_test() {
  let markdown = "a[^1]\n\n[^1]: b\n"
  let back = icons.long_arrow_up_left([attribute.aria_hidden(True)])

  use html <- promise.map(render(markdown))

  assert html
    == "<p>a<sup><a aria-label=\"Footnote 1\" href=\"#fn-1\" id=\"fnref-1\">1</a></sup></p><section aria-label=\"Footnotes\"><ol><li id=\"fn-1\"><p>b</p><a aria-label=\"Back to reference 1\" href=\"#fnref-1\">"
    <> element.to_string(back)
    <> "</a></li></ol></section>"
}

pub fn replace_images_rewrites_only_listed_paths_test() {
  let markdown =
    "![a](./b.webp)\n![c](./d.webp \"e\")\n![f](https://example.com/g.webp)"
  let url = fn(path) {
    "https://example.com/post/" <> string.drop_start(path, 2)
  }

  let replaced = markdown.replace_images(markdown, ["./b.webp"], url)

  assert replaced
    == "![a](https://example.com/post/b.webp)\n![c](./d.webp \"e\")\n![f](https://example.com/g.webp)"
}

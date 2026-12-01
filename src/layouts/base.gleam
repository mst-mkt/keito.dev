import gleam/list
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import site

@external(javascript, "url:/styles/style.css", "default")
fn stylesheet_url() -> String

pub type Document {
  Document(
    title: String,
    head: List(Element(Nil)),
    open_graph: List(#(String, String)),
    left: List(Element(Nil)),
    content: List(Element(Nil)),
    right: List(Element(Nil)),
    dock: Element(Nil),
  )
}

pub fn render(document: Document) -> Element(Nil) {
  let Document(title:, head:, open_graph:, left:, content:, right:, dock:) =
    document

  let #(document_title, og_title) = case title {
    "" -> #(site.name, site.name)
    _ -> #(title <> " | " <> site.name, title)
  }
  let defaults = [
    #("og:type", "website"),
    #("og:title", og_title),
    #("og:site_name", site.name),
    #("og:image", site.origin <> "/ogp.png"),
    #("og:image:width", "2400"),
    #("og:image:height", "1260"),
  ]
  let open_graph =
    list.fold(open_graph, defaults, fn(properties, property) {
      list.key_set(properties, property.0, property.1)
    })
    |> list.map(fn(property) {
      html.meta([
        attribute.attribute("property", property.0),
        attribute.content(property.1),
      ])
    })

  html.html([attribute.lang("en")], [
    html.head([], [
      html.meta([attribute.charset("utf-8")]),
      html.meta([
        attribute.name("viewport"),
        attribute.content("width=device-width, initial-scale=1"),
      ]),
      html.meta([
        attribute.name("color-scheme"),
        attribute.content("light dark"),
      ]),
      html.title([], document_title),
      html.link([
        attribute.rel("icon"),
        attribute.type_("image/svg+xml"),
        attribute.href("https://serenity.keito.dev/%F0%9F%A7%B6/svg?square"),
      ]),
      html.link([
        attribute.rel("icon"),
        attribute.href("https://serenity.keito.dev/%F0%9F%A7%B6/ico?square"),
        attribute.attribute("sizes", "any"),
      ]),
      html.link([
        attribute.rel("stylesheet"),
        attribute.href(stylesheet_url()),
      ]),
      html.script(
        [
          attribute.type_("module"),
          attribute.src("/assets/client.js"),
        ],
        "",
      ),
      html.link([
        attribute.rel("webmention"),
        attribute.href("https://webmention.io/keito.dev/webmention"),
      ]),
      html.meta([
        attribute.name("twitter:card"),
        attribute.content("summary_large_image"),
      ]),
      ..list.append(open_graph, head)
    ]),
    html.body([], [
      html.div([attribute.class("flex justify-center gap-x-12 px-6 py-24")], [
        html.aside(
          [
            attribute.class(
              "sticky top-24 hidden w-3xs shrink-0 self-start empty:invisible xl:block",
            ),
          ],
          left,
        ),
        html.main([attribute.class("w-full max-w-2xl min-w-0")], content),
        html.aside(
          [
            attribute.class(
              "sticky top-24 hidden w-3xs shrink-0 self-start empty:invisible xl:block",
            ),
          ],
          right,
        ),
      ]),
      dock,
    ]),
  ])
}

pub fn shell(
  title: String,
  head head: List(Element(Nil)),
  body body: List(Element(Nil)),
) -> Element(Nil) {
  html.html([attribute.lang("en")], [
    html.head([], [
      html.meta([attribute.charset("utf-8")]),
      html.meta([
        attribute.name("viewport"),
        attribute.content("width=device-width, initial-scale=1"),
      ]),
      html.meta([
        attribute.name("color-scheme"),
        attribute.content("light dark"),
      ]),
      html.title([], title <> " | " <> site.name),
      og_property("og:title", title),
      og_property("og:site_name", site.name),
      og_property("og:image", site.origin <> "/ogp.png"),
      og_property("og:image:width", "2400"),
      og_property("og:image:height", "1260"),
      html.meta([
        attribute.name("twitter:card"),
        attribute.content("summary_large_image"),
      ]),
      html.link([
        attribute.rel("icon"),
        attribute.type_("image/svg+xml"),
        attribute.href("https://serenity.keito.dev/%F0%9F%A7%B6/svg?square"),
      ]),
      html.link([
        attribute.rel("icon"),
        attribute.href("https://serenity.keito.dev/%F0%9F%A7%B6/ico?square"),
        attribute.attribute("sizes", "any"),
      ]),
      html.link([
        attribute.rel("stylesheet"),
        attribute.href(stylesheet_url()),
      ]),
      html.link([
        attribute.rel("webmention"),
        attribute.href("https://webmention.io/keito.dev/webmention"),
      ]),
      html.script(
        [
          attribute.type_("module"),
          attribute.src("/assets/client.js"),
          attribute.attribute("blocking", "render"),
        ],
        "",
      ),
      ..head
    ]),
    html.body([], body),
  ])
}

fn og_property(name: String, content: String) -> Element(Nil) {
  html.meta([attribute.attribute("property", name), attribute.content(content)])
}

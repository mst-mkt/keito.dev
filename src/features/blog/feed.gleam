import features/blog/post.{type Post}
import gleam/list
import gleam/option
import gleam/time/calendar.{type Date}
import lib/date
import lib/xml
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import site

pub fn link() -> Element(msg) {
  html.link([
    attribute.rel("alternate"),
    attribute.type_("application/atom+xml"),
    attribute.title(site.name),
    attribute.href(post.feed_path),
  ])
}

pub fn atom(posts: List(Post)) -> String {
  let url = site.origin <> post.list_path
  let updated =
    list.map(posts, post.last_updated)
    |> list.max(calendar.naive_date_compare)
    |> option.from_result
    |> option.map(fn(updated) {
      xml.text_element("updated", timestamp(updated))
    })

  xml.element(
    "feed",
    [#("xmlns", "http://www.w3.org/2005/Atom")],
    list.flatten([
      [
        xml.text_element("title", site.name),
        xml.text_element("id", url),
        xml.element("link", [#("href", url)], []),
        xml.element(
          "link",
          [#("href", site.origin <> post.feed_path), #("rel", "self")],
          [],
        ),
      ],
      option.values([updated]),
      [
        xml.element("author", [], [
          xml.text_element("name", site.author),
          xml.text_element("uri", site.origin),
        ]),
      ],
      list.map(posts, entry_node),
    ]),
  )
  |> xml.document
}

fn entry_node(entry: Post) -> xml.Node {
  let url = site.origin <> post.page_path(entry.slug)
  let summary = option.map(entry.description, xml.text_element("summary", _))

  xml.element("entry", [], [
    xml.text_element("title", entry.title),
    xml.text_element("id", url),
    xml.element("link", [#("href", url)], []),
    xml.text_element("published", timestamp(entry.published_at)),
    xml.text_element("updated", timestamp(post.last_updated(entry))),
    ..option.values([summary])
  ])
}

fn timestamp(value: Date) -> String {
  date.to_rfc3339(value, post.utc_offset())
}

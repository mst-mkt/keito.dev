import features/blog/post.{type Post}
import features/blog/store
import gleam/http.{Get}
import gleam/http/response.{type Response}
import gleam/javascript/promise.{type Promise}
import gleam/list
import gleam/option
import gleam/time/calendar
import hinoto/body.{type Body}
import lib/date
import lib/xml
import routes
import server/context.{type Context}
import server/failure.{type Failure, Unavailable}
import server/respond
import server/route.{type Route}
import site

pub fn route() -> Route(Context, Nil) {
  route.new()
  |> route.on(Get, get)
}

fn get(context: Context, _: Nil) -> Promise(Result(Response(Body), Failure)) {
  use posts <- promise.map_try(
    store.list(context) |> failure.replace(with: Unavailable),
  )

  Ok(respond.content(200, respond.Atom(render_xml(posts))))
}

fn render_xml(posts: List(Post)) -> String {
  let url = routes.to_url(routes.Blog)
  let updated =
    list.map(posts, post.last_updated)
    |> list.max(calendar.naive_date_compare)
    |> option.from_result
    |> option.map(fn(updated) {
      xml.text_element("updated", date.to_rfc3339(updated, post.utc_offset()))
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
          [#("href", routes.to_url(routes.BlogAtomXml)), #("rel", "self")],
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
      list.map(posts, fn(blog_post) {
        let entry_url = routes.to_url(routes.BlogSlug(blog_post.slug))
        let summary =
          option.map(blog_post.description, xml.text_element("summary", _))

        xml.element("entry", [], [
          xml.text_element("title", blog_post.title),
          xml.text_element("id", entry_url),
          xml.element("link", [#("href", entry_url)], []),
          xml.text_element(
            "published",
            date.to_rfc3339(blog_post.published_at, post.utc_offset()),
          ),
          xml.text_element(
            "updated",
            date.to_rfc3339(post.last_updated(blog_post), post.utc_offset()),
          ),
          ..option.values([summary])
        ])
      }),
    ]),
  )
  |> xml.document
}

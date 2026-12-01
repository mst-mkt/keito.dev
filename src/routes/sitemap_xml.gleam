import features/blog/post.{type Post}
import features/blog/store
import gleam/http.{Get}
import gleam/http/response.{type Response}
import gleam/javascript/promise.{type Promise}
import gleam/list
import gleam/option.{type Option, None, Some}
import hinoto/body.{type Body}
import lib/date
import lib/xml
import routes
import server/context.{type Context}
import server/failure.{type Failure, Unavailable}
import server/respond
import server/route.{type Route}

pub fn route() -> Route(Context, Nil) {
  route.new()
  |> route.on(Get, get)
}

fn get(context: Context, _: Nil) -> Promise(Result(Response(Body), Failure)) {
  use posts <- promise.map_try(
    store.list(context) |> failure.replace(with: Unavailable),
  )

  Ok(respond.content(200, respond.Xml(render_xml(posts))))
}

fn render_xml(posts: List(Post)) -> String {
  let pages =
    [
      routes.Index,
      routes.Blog,
      routes.Links,
      routes.A6920af82f39417bB112Ced60f6d4ba7,
    ]
    |> list.map(url(_, None))
  let posts =
    list.map(posts, fn(entry) {
      url(
        routes.BlogSlug(entry.slug),
        Some(date.to_string(post.last_updated(entry))),
      )
    })

  xml.element(
    "urlset",
    [#("xmlns", "http://www.sitemaps.org/schemas/sitemap/0.9")],
    list.append(pages, posts),
  )
  |> xml.document
}

fn url(page: routes.Route, lastmod: Option(String)) -> xml.Node {
  xml.element("url", [], [
    xml.text_element("loc", routes.to_url(page)),
    ..option.values([option.map(lastmod, xml.text_element("lastmod", _))])
  ])
}

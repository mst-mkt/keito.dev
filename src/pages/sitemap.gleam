import features/blog/post.{type Post}
import features/blog/store
import features/links/link
import features/uuid
import gleam/http.{Get}
import gleam/http/request.{type Request}
import gleam/http/response.{type Response}
import gleam/javascript/promise.{type Promise}
import gleam/list
import gleam/option.{type Option, None, Some}
import hinoto/body.{type Body}
import layouts/base
import lib/date
import lib/xml as xml_builder
import server/context.{type Context}
import server/middleware
import server/respond

pub const path = "/sitemap.xml"

pub fn handle(req: Request(Body), context: Context) -> Promise(Response(Body)) {
  use <- middleware.require_methods(req, [Get])
  use posts <- promise.map(store.list(context))

  case posts {
    Ok(posts) -> respond.xml(200, xml(posts))
    Error(Nil) -> respond.text(503, "Service Unavailable")
  }
}

pub fn xml(posts: List(Post)) -> String {
  let page_urls =
    ["/", post.list_path, link.list_path, uuid.page_path]
    |> list.map(url_node(_, None))
  let post_urls =
    list.map(posts, fn(entry) {
      url_node(
        post.page_path(entry.slug),
        Some(date.to_string(post.last_updated(entry))),
      )
    })

  xml_builder.element(
    "urlset",
    [#("xmlns", "http://www.sitemaps.org/schemas/sitemap/0.9")],
    list.append(page_urls, post_urls),
  )
  |> xml_builder.document
}

fn url_node(path: String, lastmod: Option(String)) -> xml_builder.Node {
  xml_builder.element("url", [], [
    xml_builder.text_element("loc", base.origin <> path),
    ..option.values([
      option.map(lastmod, xml_builder.text_element("lastmod", _)),
    ])
  ])
}

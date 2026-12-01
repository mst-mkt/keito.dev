import components/text_link
import gleam/javascript/promise.{type Promise}
import gleam/option.{None}
import gleam/result
import gleam/uri
import layouts/base as base_layout
import lib/markdown
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import routes
import server/context.{type Context}
import server/failure.{type Failure}
import server/route.{type Route}

pub fn route() -> Route(Context, Nil) {
  route.page(
    load:,
    render: route.Render(
      html: render_html,
      markdown: render_markdown,
      terminal: render_terminal,
    ),
  )
}

fn load(context: Context, _: Nil) -> Promise(Result(String, Failure)) {
  let path = context.request.path

  promise.resolve(Ok(result.unwrap(uri.percent_decode(path), path)))
}

fn render_html(path: String) -> Element(Nil) {
  base_layout.Document(
    title: "Not Found",
    open_graph: [],
    head: [],
    content: [
      html.div([attribute.class("grid enter gap-y-8")], [
        html.h1([attribute.class("sr-only")], [html.text("Not Found")]),
        html.p([], [
          html.text("There is no page at "),
          html.code([attribute.class("font-mono text-sm wrap-anywhere")], [
            html.text(path),
          ]),
          html.text("."),
        ]),
        html.ul([attribute.class("flex flex-wrap gap-x-4 text-sm")], [
          html.li([], [
            text_link.view(
              text: "Home",
              href: routes.to_path(routes.Index),
              icon: None,
            ),
          ]),
          html.li([], [
            text_link.view(
              text: "Links",
              href: routes.to_path(routes.Links),
              icon: None,
            ),
          ]),
          html.li([], [
            text_link.view(
              text: "Blog",
              href: routes.to_path(routes.Blog),
              icon: None,
            ),
          ]),
        ]),
      ]),
    ],
    left: [],
    right: [],
    dock: element.none(),
  )
  |> base_layout.render
}

fn render_markdown(_: String) -> String {
  markdown.document([
    "# Not Found",
    "The page you requested does not exist.",
    markdown.list([
      markdown.link("Home", routes.to_url(routes.Index)),
      markdown.link("Blog", routes.to_url(routes.Blog)),
      markdown.link("Sitemap", routes.to_url(routes.SitemapXml)),
    ]),
  ])
}

fn render_terminal(_: String) -> String {
  "Not Found"
}

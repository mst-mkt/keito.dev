import components/button
import components/dock
import components/icons
import components/side_nav
import features/links/brand
import features/links/link.{type Link, display_url}
import features/links/store
import gleam/javascript/promise.{type Promise}
import gleam/list
import layouts/base as base_layout
import lib/cn.{cn}
import lib/markdown
import lib/terminal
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

fn load(context: Context, _: Nil) -> Promise(Result(List(Link), Failure)) {
  store.list(context.env) |> promise.map(Ok)
}

fn render_html(links: List(Link)) -> Element(Nil) {
  base_layout.Document(
    title: "Links",
    open_graph: [],
    head: [
      html.link([
        attribute.rel("canonical"),
        attribute.href(routes.to_url(routes.Links)),
      ]),
    ],
    content: [
      html.div([attribute.class("grid enter gap-y-12")], [
        html.h1([attribute.class("sr-only")], [html.text("Links")]),
        case links {
          [] ->
            html.p([attribute.class("text-muted")], [html.text("No links.")])
          _ ->
            html.ul(
              [
                attribute.aria_label("Links"),
                attribute.class("-mx-4 grid gap-y-1"),
              ],
              list.map(links, fn(link) {
                let icon = brand.icon(link.url)
                let display_url = display_url(link.url)

                html.li([attribute.class("relative")], [
                  html.a(
                    [
                      attribute.href(routes.to_path(routes.LinksId(link.id))),
                      attribute.class(
                        cn([
                          "peer grid grid-cols-[auto_1fr] items-center gap-x-3 gap-y-0.5",
                          "rounded-lg py-3 pr-16 pl-4",
                          "hover:bg-control",
                          "outline-0 outline-fg/25 outline-solid focus-visible:outline-3",
                          "transition-[color,background-color,outline-width] duration-100 ease-out",
                        ]),
                      ),
                    ],
                    [
                      icon([
                        attribute.aria_hidden(True),
                        attribute.class("size-5"),
                      ]),
                      html.span([attribute.class("truncate")], [
                        html.text(link.name),
                      ]),
                      html.span(
                        [
                          attribute.class(
                            "col-span-2 truncate text-sm text-subtle",
                          ),
                        ],
                        [html.text(display_url)],
                      ),
                    ],
                  ),
                  button.new()
                    |> button.variant(button.Ghost)
                    |> button.size(button.Icon)
                    |> button.class(
                      "absolute top-1/2 right-3 -translate-y-1/2 peer-hover:bg-bg",
                    )
                    |> button.view_link(
                      link.url,
                      [
                        attribute.target("_blank"),
                        attribute.rel("me noopener"),
                        attribute.aria_label("Open " <> link.name),
                        attribute.title(display_url),
                      ],
                      [icons.open_new_window([attribute.aria_hidden(True)])],
                    ),
                ])
              }),
            )
        },
      ]),
    ],
    left: [
      side_nav.view("Navigation", [
        side_nav.Item(
          "Back to top",
          routes.to_path(routes.Index),
          icons.fast_arrow_left,
        ),
      ]),
    ],
    right: [
      side_nav.view("Actions", [
        side_nav.Item(
          "Add link",
          routes.to_path(routes.AdminLinksNew),
          icons.plus,
        ),
      ]),
    ],
    dock: dock.view("Menu", [
      dock.Link("Home", routes.to_path(routes.Index), icons.home_simple_door),
      dock.Link("Add link", routes.to_path(routes.AdminLinksNew), icons.plus),
    ]),
  )
  |> base_layout.render
}

fn render_markdown(links: List(Link)) -> String {
  markdown.document([
    "# Links",
    case links {
      [] -> "No links."
      _ ->
        markdown.list(
          list.map(links, fn(link) { markdown.link(link.name, link.url) }),
        )
    },
  ])
}

fn render_terminal(links: List(Link)) -> String {
  terminal.document([
    [terminal.dim("mst-mkt/") <> terminal.bold("links")],
    case links {
      [] -> [terminal.dim("No links.")]
      _ ->
        terminal.table(
          list.map(links, fn(link) {
            [
              terminal.link(link.name, link.url),
              terminal.link(terminal.dim(display_url(link.url)), link.url),
            ]
          }),
        )
    },
  ])
}

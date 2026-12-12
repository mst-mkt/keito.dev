import components/dock
import components/icons
import components/side_nav
import features/blog/post.{type Post}
import features/blog/store
import gleam/int
import gleam/javascript/promise.{type Promise}
import gleam/list
import gleam/string
import gleam/time/calendar
import layouts/base as base_layout
import lib/cn.{cn}
import lib/date
import lib/markdown
import lib/terminal
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import routes
import server/context.{type Context}
import server/failure.{type Failure, Unavailable}
import server/route.{type Route}
import site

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

fn load(context: Context, _: Nil) -> Promise(Result(List(Post), Failure)) {
  store.list(context) |> failure.replace(with: Unavailable)
}

fn render_html(posts: List(Post)) -> Element(Nil) {
  base_layout.Document(
    title: "Blog",
    open_graph: [],
    head: [
      html.link([
        attribute.rel("canonical"),
        attribute.href(routes.to_url(routes.Blog)),
      ]),
      html.link([
        attribute.rel("alternate"),
        attribute.type_("application/atom+xml"),
        attribute.title(site.name),
        attribute.href(routes.to_path(routes.BlogAtomXml)),
      ]),
    ],
    content: [
      html.div([attribute.class("grid enter grid-cols-1 gap-y-10")], [
        html.h1([attribute.class("sr-only")], [html.text("Blog")]),
        ..case posts {
          [] -> [
            html.p([attribute.class("text-muted")], [html.text("No posts.")]),
          ]
          _ ->
            list.map(post.group_by_year(posts), fn(group) {
              let #(year, posts) = group

              html.section([attribute.class("grid grid-cols-1 gap-y-4")], [
                html.h2(
                  [
                    attribute.class(
                      "flex items-center gap-x-4 text-sm text-subtle after:h-px after:flex-1 after:bg-border",
                    ),
                  ],
                  [html.text(int.to_string(year))],
                ),
                html.ul(
                  [attribute.class("grid grid-cols-1 gap-y-3")],
                  list.map(posts, fn(entry) {
                    let published_at = entry.published_at
                    let month = calendar.month_to_int(published_at.month)
                    let time =
                      html.time(
                        [
                          attribute.attribute(
                            "datetime",
                            date.to_string(published_at),
                          ),
                          attribute.class(
                            "shrink-0 font-mono text-xs text-muted tabular-nums",
                          ),
                        ],
                        [
                          html.span([attribute.class("text-fg/40")], [
                            html.text(int.to_string(published_at.year) <> "."),
                          ]),
                          html.text(
                            string.pad_start(int.to_string(month), 2, "0")
                            <> "."
                            <> string.pad_start(
                              int.to_string(published_at.day),
                              2,
                              "0",
                            ),
                          ),
                        ],
                      )

                    html.li([], [
                      html.a(
                        [
                          attribute.href(
                            routes.to_path(routes.BlogSlug(entry.slug)),
                          ),
                          attribute.class(
                            cn([
                              "group flex items-center gap-x-4 rounded-sm",
                              "outline-offset-4 focus-visible:outline-2 focus-visible:outline-fg",
                            ]),
                          ),
                        ],
                        [
                          time,
                          html.span(
                            [
                              attribute.class(
                                "flex min-w-0 grow items-center gap-x-2",
                              ),
                            ],
                            [
                              html.img([
                                attribute.src(post.emoji_url(
                                  entry.emoji,
                                  post.Svg,
                                )),
                                attribute.alt(""),
                                attribute.class(
                                  "size-4 shrink-0 opacity-60 transition-opacity group-hover:opacity-100",
                                ),
                              ]),
                              html.span(
                                [
                                  attribute.lang("ja"),
                                  attribute.class(
                                    "truncate text-sm text-muted transition-colors group-hover:text-fg group-focus-visible:text-fg",
                                  ),
                                ],
                                [html.text(entry.title)],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ])
                  }),
                ),
              ])
            })
        }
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
      side_nav.view("Feed", [
        side_nav.Item(
          "Subscribe to feed",
          routes.to_path(routes.BlogAtomXml),
          icons.rss_feed,
        ),
      ]),
    ],
    dock: dock.view("Menu", [
      dock.Link("Home", routes.to_path(routes.Index), icons.home_simple_door),
      dock.Link(
        "Subscribe to feed",
        routes.to_path(routes.BlogAtomXml),
        icons.rss_feed,
      ),
    ]),
  )
  |> base_layout.render
}

fn render_markdown(posts: List(Post)) -> String {
  markdown.document([
    "# Blog",
    case posts {
      [] -> "No posts."
      _ ->
        markdown.list(
          list.map(posts, fn(entry) {
            date.to_string(entry.published_at)
            <> " "
            <> markdown.link(
              entry.title,
              routes.to_url(routes.BlogSlug(entry.slug)),
            )
          }),
        )
    },
  ])
}

fn render_terminal(posts: List(Post)) -> String {
  terminal.document([
    [terminal.dim("mst-mkt/") <> terminal.bold("blog")],
    case posts {
      [] -> [terminal.dim("No posts.")]
      _ ->
        terminal.table(
          list.map(posts, fn(entry) {
            [
              terminal.dim(date.to_string(entry.published_at)),
              terminal.link(
                entry.title,
                routes.to_url(routes.BlogSlug(entry.slug)),
              ),
            ]
          }),
        )
    },
  ])
}

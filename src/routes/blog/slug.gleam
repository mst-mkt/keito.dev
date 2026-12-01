import components/dock
import components/icons
import components/side_nav
import features/blog/embed
import features/blog/post.{type Post}
import features/blog/share
import features/blog/store.{type Article}
import gleam/int
import gleam/javascript/promise.{type Promise}
import gleam/list
import gleam/option.{None, Some}
import gleam/time/calendar
import layouts/base as base_layout
import lib/cn.{cn}
import lib/date
import lib/json_ld
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import routes
import server/context.{type Context}
import server/failure.{type Failure, NotFound, Unavailable}
import server/route.{type Route}
import site

@external(javascript, "url:/styles/markdown.css", "default")
fn markdown_stylesheet_url() -> String

pub fn route() -> Route(Context, String) {
  route.page(
    load:,
    render: route.Render(
      html: render_html,
      markdown: render_markdown,
      terminal: render_terminal,
    ),
  )
}

fn load(
  context: Context,
  slug: String,
) -> Promise(Result(#(Post, Article, Element(Nil), String), Failure)) {
  use entry <- promise.try_await(
    store.get(context, slug) |> failure.replace(with: NotFound),
  )

  let article =
    store.article(context, slug) |> failure.replace(with: Unavailable)
  let source = store.source(context, slug) |> failure.replace(with: Unavailable)
  let event_card = case entry.event {
    Some(event) -> embed.view(context, embed.LinkCard(event.url))
    None -> promise.resolve(element.none())
  }

  use article <- promise.try_await(article)
  use source <- promise.try_await(source)
  use event_card <- promise.map(event_card)

  Ok(#(entry, article, event_card, source))
}

fn render_html(data: #(Post, Article, Element(Nil), String)) -> Element(Nil) {
  let #(entry, article, event_card, _) = data
  let url = routes.to_url(routes.BlogSlug(entry.slug))
  let og_image = routes.to_url(routes.BlogSlugOgPng(entry.slug))
  let sections =
    list.filter(article.sections, fn(section) { section.level <= 3 })
  let contents =
    html.ul(
      [attribute.lang("ja"), attribute.class("grid gap-y-2 text-sm")],
      list.map(sections, fn(section) {
        html.li([attribute.classes([#("pl-3", section.level == 3)])], [
          html.a(
            [
              attribute.href("#" <> section.id),
              attribute.class(
                "rounded-sm text-subtle outline-offset-4 transition-colors hover:text-fg focus-visible:text-fg focus-visible:outline-2 focus-visible:outline-fg",
              ),
            ],
            [html.text(section.title)],
          ),
        ])
      }),
    )

  base_layout.Document(
    title: entry.title,
    open_graph: [
      #("og:type", "article"),
      #("og:image", og_image),
      #("og:url", url),
      #("article:published_time", date.to_string(entry.published_at)),
      ..option.values([
        option.map(entry.updated_at, fn(updated_at) {
          #("article:modified_time", date.to_string(updated_at))
        }),
        option.map(entry.description, fn(description) {
          #("og:description", description)
        }),
      ])
    ],
    head: [
      html.link([
        attribute.rel("canonical"),
        attribute.href(routes.to_url(routes.BlogSlug(entry.slug))),
      ]),
      case entry.description {
        Some(description) ->
          html.meta([
            attribute.name("description"),
            attribute.content(description),
          ])
        None -> element.none()
      },
      html.link([
        attribute.rel("alternate"),
        attribute.type_("application/atom+xml"),
        attribute.title(site.name),
        attribute.href(routes.to_path(routes.BlogAtomXml)),
      ]),
      html.link([
        attribute.rel("alternate"),
        attribute.type_("text/markdown"),
        attribute.href(routes.to_path(routes.BlogSlug(entry.slug))),
      ]),
      html.link([
        attribute.rel("stylesheet"),
        attribute.href(markdown_stylesheet_url()),
      ]),
      json_ld.script([
        json_ld.BlogPosting(
          headline: entry.title,
          url:,
          image: og_image,
          language: "ja",
          published_at: date.to_string(entry.published_at),
          modified_at: date.to_string(post.last_updated(entry)),
          description: entry.description,
          author: json_ld.PersonReference(
            id: site.origin <> "/#person",
            name: site.author,
            url: routes.to_url(routes.Index),
          ),
        ),
      ]),
    ],
    content: [
      html.article(
        [
          attribute.lang("ja"),
          attribute.class("grid enter grid-cols-1 gap-y-12"),
        ],
        [
          html.header([attribute.class("grid grid-cols-1 gap-y-4")], [
            html.img([
              attribute.src(post.emoji_url(entry.emoji, post.Svg)),
              attribute.alt(""),
              attribute.class("my-6 size-16"),
            ]),
            html.h1([attribute.class("text-3xl font-bold")], [
              html.text(entry.title),
            ]),
            case entry.description {
              Some(description) ->
                html.p([attribute.class("text-muted")], [
                  html.text(description),
                ])
              None -> element.none()
            },
            case entry.event {
              Some(event) ->
                html.div([attribute.class("grid grid-cols-1 gap-y-3")], [
                  html.p(
                    [
                      attribute.class(
                        "flex items-baseline gap-x-2 text-xs text-subtle",
                      ),
                    ],
                    [
                      icons.map_pin([
                        attribute.aria_hidden(True),
                        attribute.class("size-4 shrink-0 cap-center"),
                      ]),
                      html.a(
                        [
                          attribute.href(event.url),
                          attribute.class(
                            "rounded-xs outline-offset-2 transition-colors hover:text-fg focus-visible:text-fg focus-visible:outline-2 focus-visible:outline-fg",
                          ),
                        ],
                        [html.text(event.name)],
                      ),
                    ],
                  ),
                  event_card,
                ])
              None -> element.none()
            },
            html.p(
              [
                attribute.class(
                  "flex flex-wrap gap-x-4 gap-y-2 text-xs text-subtle",
                ),
              ],
              option.values([
                Some(#(icons.edit_pencil, "作成日", entry.published_at)),
                option.map(entry.updated_at, fn(updated_at) {
                  #(icons.refresh, "最終更新日", updated_at)
                }),
              ])
                |> list.map(fn(field) {
                  let #(icon, label, value) = field

                  html.span([attribute.class("flex items-baseline gap-x-2")], [
                    icon([
                      attribute.aria_hidden(True),
                      attribute.class("size-4 cap-center"),
                    ]),
                    html.span([attribute.class("sr-only")], [
                      html.text(label),
                    ]),
                    html.time(
                      [attribute.attribute("datetime", date.to_string(value))],
                      [
                        html.text(
                          int.to_string(value.year)
                          <> "年"
                          <> int.to_string(calendar.month_to_int(value.month))
                          <> "月"
                          <> int.to_string(value.day)
                          <> "日",
                        ),
                      ],
                    ),
                  ])
                }),
            ),
          ]),
          element.unsafe_raw_html(
            "",
            "div",
            [attribute.class("markdown")],
            article.content,
          ),
          share.view(entry),
        ],
      ),
    ],
    left: [
      side_nav.view("Navigation", [
        side_nav.Item(
          "Back to top",
          routes.to_path(routes.Index),
          icons.fast_arrow_left,
        ),
        side_nav.Item(
          "Post list",
          routes.to_path(routes.Blog),
          icons.nav_arrow_left,
        ),
      ]),
    ],
    right: case sections {
      [] -> []
      _ -> [
        html.nav(
          [
            attribute.aria_label("Table of contents"),
            attribute.class(
              cn([
                "-mx-2 -my-6 max-h-[calc(100dvh-6rem)] px-2 py-6",
                "scrollbar-none overflow-y-auto overscroll-contain",
                "mask-y-from-[calc(100%-1.5rem)]",
              ]),
            ),
          ],
          [contents],
        ),
      ]
    },
    dock: dock.view("Menu", [
      dock.Link("Home", routes.to_path(routes.Index), icons.home_simple_door),
      dock.Link("Post list", routes.to_path(routes.Blog), icons.list),
      ..case sections {
        [] -> []
        _ -> [
          dock.Panel("Table of contents", [contents], icons.align_left),
        ]
      }
    ]),
  )
  |> base_layout.render
}

fn render_markdown(data: #(Post, Article, Element(Nil), String)) -> String {
  let #(_, _, _, source) = data

  source
}

fn render_terminal(data: #(Post, Article, Element(Nil), String)) -> String {
  let #(_, _, _, source) = data

  source
}

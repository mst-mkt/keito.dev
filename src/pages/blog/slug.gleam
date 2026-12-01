import components/dock
import components/icons
import components/side_nav.{Item}
import features/blog/embed.{LinkCard}
import features/blog/feed
import features/blog/markdown.{type Section}
import features/blog/post.{type Post}
import features/blog/share
import features/blog/store.{type Article}
import gleam/http.{Get}
import gleam/http/request.{type Request}
import gleam/http/response.{type Response}
import gleam/int
import gleam/javascript/promise.{type Promise}
import gleam/list
import gleam/option.{None, Some}
import gleam/time/calendar.{type Date}
import hinoto/body.{type Body}
import layouts/base
import lib/cn.{cn}
import lib/date
import lib/json_ld
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html
import pages/blog/source
import pages/not_found
import server/context.{type Context}
import server/format.{Html, Markdown, Terminal}
import server/middleware
import server/respond
import site

@external(javascript, "url:/styles/markdown.css", "default")
fn markdown_stylesheet_url() -> String

pub fn handle(
  req: Request(Body),
  context: Context,
  slug: String,
) -> Promise(Response(Body)) {
  use <- middleware.require_methods(req, [Get])
  use format <- format.negotiate(req)

  case format {
    Markdown | Terminal -> source.handle(req, context, slug)
    Html -> handle_page(req, context, slug)
  }
}

fn handle_page(
  req: Request(Body),
  context: Context,
  slug: String,
) -> Promise(Response(Body)) {
  use found <- promise.await(store.get(context, slug))

  case found {
    Ok(entry) -> {
      let event_card = case entry.event {
        Some(event) -> embed.view(context, LinkCard(event.url))
        None -> promise.resolve(element.none())
      }
      use article <- promise.await(store.article(context, slug))
      use event_card <- promise.map(event_card)

      case article {
        Ok(article) -> respond.html(200, view(entry, article, event_card))
        Error(Nil) -> respond.text(503, "Service Unavailable")
      }
    }
    Error(Nil) -> not_found.handle(req, context)
  }
}

fn view(
  entry: Post,
  article: Article,
  event_card: Element(Nil),
) -> Element(Nil) {
  let sections =
    list.filter(article.sections, fn(section) { section.level <= 3 })
  let og_image = site.origin <> post.og_image_path(entry.slug)
  base.Document(
    title: entry.title,
    open_graph: [
      #("og:type", "article"),
      #("og:image", og_image),
      #("og:url", site.origin <> post.page_path(entry.slug)),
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
    left: [
      side_nav.view("Navigation", [
        Item("Back to top", "/", icons.fast_arrow_left),
        Item("Post list", post.list_path, icons.nav_arrow_left),
      ]),
    ],
    content: [
      html.article(
        [
          attribute.lang("ja"),
          attribute.class("grid enter grid-cols-1 gap-y-12"),
        ],
        [
          view_header(entry, event_card),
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
    right: view_contents(sections),
    dock: dock.view("Menu", [
      dock.Link("Home", "/", icons.home_simple_door),
      dock.Link("Post list", post.list_path, icons.list),
      ..case sections {
        [] -> []
        _ -> [
          dock.Panel(
            "Table of contents",
            [view_sections(sections)],
            icons.align_left,
          ),
        ]
      }
    ]),
    head: [
      html.link([
        attribute.rel("canonical"),
        attribute.href(site.origin <> post.page_path(entry.slug)),
      ]),
      feed.link(),
      html.link([
        attribute.rel("alternate"),
        attribute.type_("text/markdown"),
        attribute.href(post.page_path(entry.slug)),
      ]),
      html.link([
        attribute.rel("stylesheet"),
        attribute.href(markdown_stylesheet_url()),
      ]),
      ..view_meta(entry, og_image)
    ],
  )
  |> base.render
}

fn view_meta(entry: Post, og_image: String) -> List(Element(Nil)) {
  option.values([
    option.map(entry.description, fn(description) {
      html.meta([attribute.name("description"), attribute.content(description)])
    }),
    Some(
      json_ld.script([
        json_ld.BlogPosting(
          headline: entry.title,
          url: site.origin <> post.page_path(entry.slug),
          image: og_image,
          language: "ja",
          published_at: date.to_string(entry.published_at),
          modified_at: date.to_string(post.last_updated(entry)),
          description: entry.description,
          author: json_ld.PersonReference(
            id: site.origin <> "/#person",
            name: site.author,
            url: site.origin <> "/",
          ),
        ),
      ]),
    ),
  ])
}

fn view_header(entry: Post, event_card: Element(Nil)) -> Element(Nil) {
  html.header([attribute.class("grid grid-cols-1 gap-y-4")], [
    html.img([
      attribute.src(post.emoji_url(entry.emoji, post.Svg)),
      attribute.alt(""),
      attribute.class("my-6 size-16"),
    ]),
    html.h1([attribute.class("text-3xl font-bold")], [html.text(entry.title)]),
    case entry.description {
      Some(description) ->
        html.p([attribute.class("text-muted")], [html.text(description)])
      None -> element.none()
    },
    case entry.event {
      Some(event) ->
        html.div([attribute.class("grid grid-cols-1 gap-y-3")], [
          html.p(
            [
              attribute.class("flex items-baseline gap-x-2 text-xs text-subtle"),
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
      [attribute.class("flex flex-wrap gap-x-4 gap-y-2 text-xs text-subtle")],
      [
        view_date(icons.edit_pencil, "作成日", entry.published_at),
        case entry.updated_at {
          Some(updated_at) -> view_date(icons.refresh, "最終更新日", updated_at)
          None -> element.none()
        },
      ],
    ),
  ])
}

fn view_date(
  icon: fn(List(Attribute(Nil))) -> Element(Nil),
  label: String,
  value: Date,
) -> Element(Nil) {
  html.span([attribute.class("flex items-baseline gap-x-2")], [
    icon([attribute.aria_hidden(True), attribute.class("size-4 cap-center")]),
    html.span([attribute.class("sr-only")], [html.text(label)]),
    html.time([attribute.attribute("datetime", date.to_string(value))], [
      html.text(
        int.to_string(value.year)
        <> "年"
        <> int.to_string(calendar.month_to_int(value.month))
        <> "月"
        <> int.to_string(value.day)
        <> "日",
      ),
    ]),
  ])
}

fn view_contents(sections: List(Section)) -> List(Element(Nil)) {
  case sections {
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
        [view_sections(sections)],
      ),
    ]
  }
}

fn view_sections(sections: List(Section)) -> Element(Nil) {
  html.ul(
    [attribute.lang("ja"), attribute.class("grid gap-y-2 text-sm")],
    list.map(sections, view_section),
  )
}

fn view_section(section: Section) -> Element(Nil) {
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
}

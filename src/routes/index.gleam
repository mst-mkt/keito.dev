import components/avatar
import components/icons
import components/text_link
import features/blog/post.{type Post}
import features/blog/store as blog_store
import features/links/link.{type Link}
import features/links/store
import gleam/int
import gleam/javascript/promise.{type Promise}
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/string
import gleam/time/calendar
import layouts/base as base_layout
import lib/cn.{cn}
import lib/date
import lib/json_ld
import lib/markdown
import lib/terminal
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import routes
import server/context.{type Context}
import server/failure.{type Failure}
import server/route.{type Route}
import site

const yarn = [
  "\u{001b}[49m \u{001b}[38;2;179;8;8m▄\u{001b}[48;2;255;62;62m\u{001b}[38;2;255;62;62m▀\u{001b}[48;2;179;8;8m\u{001b}[38;2;179;8;8m▀\u{001b}[48;2;255;62;62m\u{001b}[38;2;255;62;62m▀\u{001b}[48;2;179;8;8m\u{001b}[38;2;179;8;8m▀\u{001b}[49m\u{001b}[38;2;255;62;62m▄ \u{001b}[0m",
  "\u{001b}[48;2;234;37;48m\u{001b}[38;2;234;37;48m▀\u{001b}[48;2;179;8;8m\u{001b}[38;2;179;8;8m▀\u{001b}[48;2;255;62;62m\u{001b}[38;2;255;62;62m▀\u{001b}[48;2;179;8;8m\u{001b}[38;2;179;8;8m▀\u{001b}[48;2;255;62;62m\u{001b}[38;2;255;62;62m▀\u{001b}[48;2;179;8;8m▀\u{001b}[48;2;255;62;62m\u{001b}[38;2;179;8;8m▀\u{001b}[48;2;179;8;8m\u{001b}[38;2;255;62;62m▀\u{001b}[0m",
  "\u{001b}[48;2;234;37;48m\u{001b}[38;2;234;37;48m▀\u{001b}[48;2;179;8;8m\u{001b}[38;2;179;8;8m▀\u{001b}[48;2;255;62;62m\u{001b}[38;2;255;62;62m▀\u{001b}[48;2;179;8;8m▀\u{001b}[48;2;255;62;62m\u{001b}[38;2;179;8;8m▀\u{001b}[48;2;179;8;8m\u{001b}[38;2;255;62;62m▀\u{001b}[48;2;255;62;62m\u{001b}[38;2;179;8;8m▀\u{001b}[48;2;179;8;8m\u{001b}[38;2;255;62;62m▀\u{001b}[0m",
  "\u{001b}[49m\u{001b}[38;2;234;37;48m▄▀\u{001b}[48;2;234;37;48m\u{001b}[38;2;179;8;8m▀\u{001b}[48;2;164;0;0m\u{001b}[38;2;255;62;62m▀\u{001b}[48;2;234;37;48m\u{001b}[38;2;179;8;8m▀\u{001b}[48;2;164;0;0m\u{001b}[38;2;255;62;62m▀\u{001b}[49m\u{001b}[38;2;179;8;8m▀ \u{001b}[0m",
  "\u{001b}[49m\u{001b}[38;2;234;37;48m▀\u{001b}[38;2;255;62;62m▄▄▄▄▄▄▀\u{001b}[0m",
]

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

fn load(
  context: Context,
  _: Nil,
) -> Promise(Result(#(List(Link), List(Post)), Failure)) {
  let posts = blog_store.list(context)
  use links <- promise.await(store.list(context.env))
  use posts <- promise.map(posts)
  let today = date.today(post.utc_offset())
  let recent_posts =
    result.unwrap(posts, [])
    |> post.recent(at: today)
    |> list.take(5)

  Ok(#(links, recent_posts))
}

fn render_html(data: #(List(Link), List(Post))) -> Element(Nil) {
  let #(links, recent_posts) = data

  base_layout.Document(
    title: "",
    open_graph: [],
    head: [
      html.link([
        attribute.rel("canonical"),
        attribute.href(routes.to_url(routes.Index)),
      ]),
      html.link([
        attribute.rel("sitemap"),
        attribute.type_("application/xml"),
        attribute.href(routes.to_path(routes.SitemapXml)),
      ]),
      json_ld.script([
        json_ld.Person(
          id: site.origin <> "/#person",
          name: site.author,
          alternate_name: "keito",
          url: routes.to_url(routes.Index),
          image: site.origin <> "/avatar.png",
          description: "Software engineer interested in web frontend, microblogging, JavaScript toolchains, Linux desktop, Nix, Nushell, and more.",
          job_title: "Software engineer",
          works_for: json_ld.Organization("Hatena", "https://hatena.co.jp/"),
          affiliation: json_ld.CollegeOrUniversity(
            "INIAD",
            "https://www.iniad.org/",
          ),
          same_as: list.map(links, fn(link) { link.url }),
        ),
        json_ld.WebSite(
          id: site.origin <> "/#website",
          name: site.name,
          url: routes.to_url(routes.Index),
          author: json_ld.PersonReference(
            id: site.origin <> "/#person",
            name: site.author,
            url: routes.to_url(routes.Index),
          ),
        ),
      ]),
      ..list.map(links, fn(link) {
        html.link([attribute.rel("me"), attribute.href(link.url)])
      })
    ],
    content: [
      html.div([attribute.class("h-card grid enter grid-cols-1 gap-y-12")], [
        html.header([attribute.class("grid gap-y-4")], [
          avatar.view(),
          html.hgroup([], [
            html.h1([attribute.class("p-name text-2xl font-bold")], [
              html.text(site.author),
            ]),
            html.p([attribute.class("text-muted")], [
              html.text("keito /keːto/"),
            ]),
          ]),
        ]),
        html.div([attribute.class("p-note")], [
          html.p([], [
            html.text("Software engineer."),
            html.br([]),
            html.text(
              "Interested in web frontend, microblogging, JavaScript toolchains, Linux desktop, Nix, Nushell, and more.",
            ),
          ]),
          html.p([], [
            html.text("Computer science undergraduate at "),
            text_link.view(
              text: "INIAD",
              href: "https://www.iniad.org/",
              icon: Some(icons.iniad),
            ),
            html.text("."),
            html.br([]),
            html.text("Working part-time at "),
            text_link.view(
              text: "Hatena",
              href: "https://hatena.co.jp/",
              icon: Some(icons.hatena),
            ),
            html.text("."),
          ]),
          html.p([], [
            html.text("Building and maintaining "),
            text_link.view(
              text: "Nuten",
              href: "https://nuten.keito.dev/",
              icon: Some(icons.nuten),
            ),
            html.text(", "),
            text_link.view(
              text: "mixi2-application-sdk-ts",
              href: "https://github.com/mst-mkt/mixi2-application-sdk-ts",
              icon: Some(icons.mixi2_application_sdk_ts),
            ),
            html.text(", "),
            text_link.view(
              text: "autopair.nu",
              href: "https://github.com/mst-mkt/autopair.nu",
              icon: Some(icons.autopair_nu),
            ),
            html.text(", "),
            text_link.view(
              text: "omniwm.nix",
              href: "https://github.com/mst-mkt/omniwm.nix",
              icon: None,
            ),
            html.text(", and more."),
          ]),
        ]),
        html.div([attribute.class("grid gap-y-3")], [
          html.ul(
            [attribute.aria_label("Links"), attribute.class("grid gap-y-1")],
            list.map(
              [
                #("GitHub", "mst-mkt", "github"),
                #("Twitter", "mst_mkt_", "twitter"),
                #("Discord", "mst_mkt", "discord"),
                #("mixi2", "mst_mkt", "mixi2"),
              ],
              fn(account) {
                let #(service, name, id) = account

                html.li([], [
                  html.a(
                    [
                      attribute.href(routes.to_path(routes.LId(id))),
                      attribute.class(
                        "group flex items-center gap-x-3 rounded-sm outline-offset-4 focus-visible:outline-2 focus-visible:outline-fg",
                      ),
                    ],
                    [
                      html.span([], [html.text(service)]),
                      html.span(
                        [
                          attribute.aria_hidden(True),
                          attribute.class(
                            "flex-1 border-t border-dashed border-border transition-colors group-hover:border-muted group-focus-visible:border-muted",
                          ),
                        ],
                        [],
                      ),
                      html.span(
                        [
                          attribute.class(
                            "text-subtle transition-colors group-hover:text-fg group-focus-visible:text-fg",
                          ),
                        ],
                        [html.text(name)],
                      ),
                    ],
                  ),
                ])
              },
            ),
          ),
          html.a(
            [
              attribute.href(routes.to_path(routes.Links)),
              attribute.class(
                cn([
                  "flex w-fit items-baseline gap-x-1 justify-self-end rounded-sm text-sm",
                  "text-subtle transition-colors hover:text-fg focus-visible:text-fg",
                  "outline-offset-4 focus-visible:outline-2 focus-visible:outline-fg",
                ]),
              ),
            ],
            [
              html.text("links"),
              icons.arrow_up_right([
                attribute.aria_hidden(True),
                attribute.class("size-3.5 cap-center"),
              ]),
            ],
          ),
        ]),
        case recent_posts {
          [] -> element.none()
          _ ->
            html.div([attribute.class("grid grid-cols-1 gap-y-3")], [
              html.ul(
                [
                  attribute.aria_label("Posts"),
                  attribute.class("grid grid-cols-1 gap-y-3"),
                ],
                list.map(recent_posts, fn(entry) {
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
              html.a(
                [
                  attribute.href(routes.to_path(routes.Blog)),
                  attribute.class(
                    cn([
                      "flex w-fit items-baseline gap-x-1 justify-self-end rounded-sm text-sm",
                      "text-subtle transition-colors hover:text-fg focus-visible:text-fg",
                      "outline-offset-4 focus-visible:outline-2 focus-visible:outline-fg",
                    ]),
                  ),
                ],
                [
                  html.text("blog"),
                  icons.arrow_up_right([
                    attribute.aria_hidden(True),
                    attribute.class("size-3.5 cap-center"),
                  ]),
                ],
              ),
            ])
        },
        html.data(
          [
            attribute.class("u-url u-uid"),
            attribute.value(routes.to_url(routes.Index)),
            attribute.hidden(True),
          ],
          [],
        ),
        html.data(
          [
            attribute.class("u-photo"),
            attribute.value(site.origin <> "/avatar.png"),
            attribute.hidden(True),
          ],
          [],
        ),
      ]),
    ],
    left: [],
    right: [],
    dock: element.none(),
  )
  |> base_layout.render
}

fn render_markdown(data: #(List(Link), List(Post))) -> String {
  let #(_, recent_posts) = data
  markdown.document([
    "# mst-mkt",
    "keito /keːto/",
    markdown.paragraph([
      "Software engineer.",
      "Interested in web frontend, microblogging, JavaScript toolchains, Linux desktop, Nix, Nushell, and more.",
    ]),
    markdown.paragraph([
      "Computer science undergraduate at "
        <> markdown.link("INIAD", "https://www.iniad.org/")
        <> ".",
      "Working part-time at "
        <> markdown.link("Hatena", "https://hatena.co.jp/")
        <> ".",
    ]),
    "Building and maintaining "
      <> markdown.link("Nuten", "https://nuten.keito.dev/")
      <> ", "
      <> markdown.link(
      "mixi2-application-sdk-ts",
      "https://github.com/mst-mkt/mixi2-application-sdk-ts",
    )
      <> ", "
      <> markdown.link("autopair.nu", "https://github.com/mst-mkt/autopair.nu")
      <> ", "
      <> markdown.link("omniwm.nix", "https://github.com/mst-mkt/omniwm.nix")
      <> ", and more.",
    markdown.list(
      list.map(
        [
          #("GitHub", "mst-mkt", "github"),
          #("Twitter", "mst_mkt_", "twitter"),
          #("Discord", "mst_mkt", "discord"),
          #("mixi2", "mst_mkt", "mixi2"),
        ],
        fn(account) {
          let #(service, name, id) = account

          markdown.link(service, link.short_url(id)) <> ": " <> name
        },
      ),
    ),
    markdown.link("More links", routes.to_url(routes.Links)),
    ..case recent_posts {
      [] -> []
      posts -> [
        markdown.list(
          list.map(posts, fn(entry) {
            date.to_string(entry.published_at)
            <> " "
            <> markdown.link(
              entry.title,
              routes.to_url(routes.BlogSlug(entry.slug)),
            )
          }),
        ),
        markdown.link("More posts", routes.to_url(routes.Blog)),
      ]
    }
  ])
}

fn render_terminal(data: #(List(Link), List(Post))) -> String {
  let #(_, recent_posts) = data
  terminal.document([
    terminal.beside(yarn, [
      "",
      terminal.bold(site.author),
      terminal.dim("keito /keːto/"),
    ]),
    terminal.paragraph([
      "Software engineer.",
      "Interested in web frontend, microblogging, JavaScript toolchains, Linux desktop, Nix, Nushell, and more.",
    ]),
    terminal.paragraph([
      "Computer science undergraduate at "
        <> terminal.link(terminal.underline("INIAD"), "https://www.iniad.org/")
        <> ".",
      "Working part-time at "
        <> terminal.link(terminal.underline("Hatena"), "https://hatena.co.jp/")
        <> ".",
    ]),
    terminal.paragraph([
      "Building and maintaining "
      <> terminal.link(terminal.underline("Nuten"), "https://nuten.keito.dev/")
      <> ", "
      <> terminal.link(
        terminal.underline("mixi2-application-sdk-ts"),
        "https://github.com/mst-mkt/mixi2-application-sdk-ts",
      )
      <> ", "
      <> terminal.link(
        terminal.underline("autopair.nu"),
        "https://github.com/mst-mkt/autopair.nu",
      )
      <> ", "
      <> terminal.link(
        terminal.underline("omniwm.nix"),
        "https://github.com/mst-mkt/omniwm.nix",
      )
      <> ", and more.",
    ]),
    list.map(
      [
        #("GitHub", "mst-mkt", "github"),
        #("Twitter", "mst_mkt_", "twitter"),
        #("Discord", "mst_mkt", "discord"),
        #("mixi2", "mst_mkt", "mixi2"),
      ],
      fn(account) {
        let #(service, name, id) = account
        let url = link.short_url(id)

        terminal.leader(
          terminal.link(service, url),
          terminal.link(terminal.dim(name), url),
        )
      },
    ),
    ..case recent_posts {
      [] -> []
      posts -> [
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
        ),
      ]
    }
  ])
}

import components/button
import components/dock
import components/icons
import components/qr_code
import components/side_nav
import features/links/link.{type Link, display_url, short_url}
import features/links/nfc
import features/links/store
import gleam/javascript/promise.{type Promise}
import layouts/base as base_layout
import lib/markdown
import lib/qr
import lib/terminal
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import routes
import server/context.{type Context}
import server/failure.{type Failure, NotFound}
import server/route.{type Route}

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

fn load(context: Context, id: String) -> Promise(Result(Link, Failure)) {
  store.get(context.env, id) |> failure.replace(with: NotFound)
}

fn render_html(link: Link) -> Element(Nil) {
  let short_url = short_url(link.id)

  base_layout.Document(
    title: link.name,
    open_graph: [],
    head: [
      html.link([
        attribute.rel("canonical"),
        attribute.href(routes.to_url(routes.LinksId(link.id))),
      ]),
    ],
    content: [
      html.div([attribute.class("grid enter gap-y-8")], [
        html.div(
          [
            attribute.class(
              "flex flex-col gap-x-6 gap-y-4 sm:flex-row sm:items-center",
            ),
          ],
          [
            html.div([attribute.class("shrink-0 sm:w-50")], [
              qr_code.view(label: "QR code for " <> short_url, text: short_url),
            ]),
            html.dl([attribute.class("grid gap-y-3")], [
              html.div([], [
                html.dt([attribute.class("text-xs text-subtle")], [
                  html.text("Name"),
                ]),
                html.dd([], [
                  html.h1([attribute.class("wrap-break-word")], [
                    html.text(link.name),
                  ]),
                ]),
              ]),
              html.div([], [
                html.dt([attribute.class("text-xs text-subtle")], [
                  html.text("Destination"),
                ]),
                html.dd([attribute.class("wrap-anywhere")], [
                  html.text(display_url(link.url)),
                ]),
              ]),
              html.div([], [
                html.dt([attribute.class("text-xs text-subtle")], [
                  html.text("Short URL"),
                ]),
                html.dd([attribute.class("font-mono text-sm wrap-anywhere")], [
                  html.text(display_url(short_url)),
                ]),
              ]),
            ]),
          ],
        ),
        html.div([attribute.class("grid gap-y-3")], [
          html.div([attribute.class("flex flex-wrap gap-2")], [
            button.new()
              |> button.class("grow basis-36")
              |> button.view_link(
                link.url,
                [attribute.target("_blank"), attribute.rel("me noopener")],
                [
                  icons.open_new_window([attribute.aria_hidden(True)]),
                  html.text("Open link"),
                ],
              ),
            nfc.view(short_url),
          ]),
          html.a(
            [
              attribute.href(routes.to_path(routes.LinksIdWallet(link.id))),
              attribute.rel("nofollow"),
              attribute.class(
                "my-2 justify-self-center rounded-full outline-0 outline-fg/25 outline-solid focus-visible:outline-3",
              ),
            ],
            [
              html.img([
                attribute.src("/add-to-google-wallet.svg"),
                attribute.alt("Add to Google Wallet"),
                attribute.width(283),
                attribute.height(50),
              ]),
            ],
          ),
        ]),
      ]),
    ],
    left: [
      side_nav.view("Navigation", [
        side_nav.Item(
          "Back to top",
          routes.to_path(routes.Index),
          icons.fast_arrow_left,
        ),
        side_nav.Item(
          "All links",
          routes.to_path(routes.Links),
          icons.nav_arrow_left,
        ),
      ]),
    ],
    right: [
      side_nav.view("Actions", [
        side_nav.Item(
          "Edit",
          routes.to_path(routes.AdminLinksIdEdit(link.id)),
          icons.edit_pencil,
        ),
        side_nav.Item(
          "Delete",
          routes.to_path(routes.AdminLinksIdDelete(link.id)),
          icons.trash,
        ),
      ]),
    ],
    dock: dock.view("Menu", [
      dock.Link("Home", routes.to_path(routes.Index), icons.home_simple_door),
      dock.Link("All links", routes.to_path(routes.Links), icons.list),
      dock.Link(
        "Edit",
        routes.to_path(routes.AdminLinksIdEdit(link.id)),
        icons.edit_pencil,
      ),
      dock.Link(
        "Delete",
        routes.to_path(routes.AdminLinksIdDelete(link.id)),
        icons.trash,
      ),
    ]),
  )
  |> base_layout.render
}

fn render_markdown(link: Link) -> String {
  let short_url = short_url(link.id)

  markdown.document([
    "# " <> link.name,
    markdown.list([
      "Link: " <> markdown.link(display_url(link.url), link.url),
      "Short link: " <> markdown.link(display_url(short_url), short_url),
    ]),
  ])
}

fn render_terminal(link: Link) -> String {
  let short_url = short_url(link.id)

  terminal.document([
    [
      terminal.bold(link.name),
      terminal.link(terminal.dim(display_url(link.url)), link.url),
    ],
    case qr.modules(short_url) {
      Ok(modules) -> qr.blocks(modules)
      Error(_) -> []
    },
    [terminal.link(short_url, short_url)],
  ])
}

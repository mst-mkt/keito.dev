import components/button
import components/dock
import components/icons
import components/qr_code
import components/side_nav.{Item}
import features/links/link.{type Link}
import features/links/nfc
import features/links/store
import gleam/http.{Get}
import gleam/http/request.{type Request}
import gleam/http/response.{type Response}
import gleam/javascript/promise.{type Promise}
import hinoto/body.{type Body}
import layouts/base
import lib/md
import lib/qr
import lib/terminal
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import pages/not_found
import server/context.{type Context}
import server/format.{Html, Markdown, Terminal}
import server/middleware
import server/respond
import site

pub fn handle(
  req: Request(Body),
  context: Context,
  id: String,
) -> Promise(Response(Body)) {
  use <- middleware.require_methods(req, [Get])
  use format <- format.negotiate(req)
  use found <- promise.await(store.get(context.env, id))

  case found, format {
    Ok(current), Markdown ->
      promise.resolve(respond.markdown(200, markdown_view(current)))
    Ok(current), Terminal ->
      promise.resolve(respond.text(200, text_view(current)))
    Ok(current), Html ->
      promise.resolve(respond.html(200, view(context, current)))
    Error(_), _ -> not_found.handle(req, context)
  }
}

@internal
pub fn markdown_view(current: Link) -> String {
  let short_url = link.short_url(current.id)

  md.document([
    "# " <> current.name,
    md.list([
      "Link: " <> md.link(link.display_url(current.url), current.url),
      "Short link: " <> md.link(link.display_url(short_url), short_url),
    ]),
  ])
}

fn text_view(current: Link) -> String {
  let short_url = link.short_url(current.id)

  terminal.document([
    [
      terminal.bold(current.name),
      terminal.link(terminal.dim(link.display_url(current.url)), current.url),
    ],
    case qr.modules(short_url) {
      Ok(modules) -> qr.blocks(modules)
      Error(_) -> []
    },
    [terminal.link(short_url, short_url)],
  ])
}

fn view(context: Context, current: Link) -> Element(Nil) {
  let short_url = link.short_url(current.id)

  base.Document(
    title: current.name,
    open_graph: [],
    left: [
      side_nav.view("Navigation", [
        Item("Back to top", "/", icons.fast_arrow_left),
        Item("All links", link.list_path, icons.nav_arrow_left),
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
                    html.text(current.name),
                  ]),
                ]),
              ]),
              html.div([], [
                html.dt([attribute.class("text-xs text-subtle")], [
                  html.text("Destination"),
                ]),
                html.dd([attribute.class("wrap-anywhere")], [
                  html.text(link.display_url(current.url)),
                ]),
              ]),
              html.div([], [
                html.dt([attribute.class("text-xs text-subtle")], [
                  html.text("Short URL"),
                ]),
                html.dd([attribute.class("font-mono text-sm wrap-anywhere")], [
                  html.text(link.display_url(short_url)),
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
                current.url,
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
              attribute.href(link.wallet_path(current.id)),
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
    right: [
      side_nav.view("Actions", [
        Item("Edit", link.edit_path(current.id), icons.edit_pencil),
        Item("Delete", link.delete_path(current.id), icons.trash),
      ]),
    ],
    dock: dock.view("Menu", [
      dock.Link("Home", "/", icons.home_simple_door),
      dock.Link("All links", link.list_path, icons.list),
      dock.Link("Edit", link.edit_path(current.id), icons.edit_pencil),
      dock.Link("Delete", link.delete_path(current.id), icons.trash),
    ]),
    head: [
      html.link([
        attribute.rel("canonical"),
        attribute.href(site.origin <> link.page_path(current.id)),
      ]),
    ],
  )
  |> base.render(context.assets)
}

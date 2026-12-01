import components/button
import components/dock
import components/icons
import components/side_nav
import features/links/link.{type Link, display_url, short_url}
import features/links/store
import gleam/javascript/promise.{type Promise}
import layouts/base as base_layout
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import routes
import server/access
import server/context.{type Context}
import server/failure.{type Failure, NotFound}
import server/form
import server/route.{type Route}

pub fn route() -> Route(Context, String) {
  route.form(load:, submit:, render_html:)
  |> route.guard(with: access.require)
}

fn load(context: Context, id: String) -> Promise(Result(Link, Failure)) {
  store.get(context.env, id) |> failure.replace(with: NotFound)
}

fn submit(
  context: Context,
  id: String,
  _: List(#(String, String)),
) -> Promise(Result(form.Submission(Link), Failure)) {
  use link <- promise.try_await(
    store.get(context.env, id) |> failure.replace(with: NotFound),
  )
  use _ <- promise.map(store.delete(context.env, link.id))

  Ok(form.Accepted(redirect_to: routes.to_path(routes.Links)))
}

fn render_html(link: Link) -> Element(Nil) {
  base_layout.Document(
    title: "Delete " <> link.name,
    open_graph: [],
    head: [],
    content: [
      html.div([attribute.class("grid enter gap-y-8")], [
        html.h1([attribute.class("sr-only")], [
          html.text("Delete " <> link.name),
        ]),
        html.p([], [
          html.text("The short URL for " <> link.name <> ", "),
          html.code([attribute.class("font-mono text-sm wrap-anywhere")], [
            html.text(display_url(short_url(link.id))),
          ]),
          html.text(
            ", will stop working, including QR codes that have already been shared.",
          ),
        ]),
        html.form(
          [attribute.method("post"), attribute.class("flex min-w-0 gap-x-3")],
          [
            button.new()
              |> button.variant(button.Danger)
              |> button.class("min-w-0")
              |> button.view([attribute.type_("submit")], [
                icons.trash([attribute.aria_hidden(True)]),
                html.span([attribute.class("truncate")], [
                  html.text("Delete " <> link.name),
                ]),
              ]),
            button.new()
              |> button.view_link(routes.to_path(routes.LinksId(link.id)), [], [
                html.text("Cancel"),
              ]),
          ],
        ),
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
          "Back to " <> link.name,
          routes.to_path(routes.LinksId(link.id)),
          icons.nav_arrow_left,
        ),
      ]),
    ],
    right: [],
    dock: dock.view("Menu", [
      dock.Link("Home", routes.to_path(routes.Index), icons.home_simple_door),
      dock.Link(
        "Back to " <> link.name,
        routes.to_path(routes.LinksId(link.id)),
        icons.arrow_left,
      ),
    ]),
  )
  |> base_layout.render
}

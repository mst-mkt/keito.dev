import components/dock
import components/icons
import components/side_nav
import features/uuid/uuid
import gleam/javascript/promise.{type Promise}
import gleam/list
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

fn load(_: Context, _: Nil) -> Promise(Result(Nil, Failure)) {
  promise.resolve(Ok(Nil))
}

fn render_html(_: Nil) -> Element(Nil) {
  base_layout.Document(
    title: uuid.value,
    open_graph: [],
    head: [
      html.link([
        attribute.rel("canonical"),
        attribute.href(routes.to_url(routes.A6920af82f39417bB112Ced60f6d4ba7)),
      ]),
      html.link([
        attribute.rel("alternate"),
        attribute.type_("text/plain"),
        attribute.href(routes.to_path(routes.UuidTxt)),
      ]),
    ],
    content: [
      html.div([attribute.class("grid enter gap-y-8")], [
        html.h1([attribute.class("font-mono break-all")], [
          html.text(uuid.value),
        ]),
        html.dl(
          [attribute.class("grid grid-cols-[auto_1fr] gap-x-6 gap-y-2")],
          list.flat_map(uuid.fields, fn(field) {
            [
              html.dt([attribute.class("text-muted")], [html.text(field.0)]),
              html.dd([attribute.class("min-w-0 wrap-break-word")], [
                html.text(field.1),
              ]),
            ]
          }),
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
      ]),
    ],
    right: [
      side_nav.view("Related", [
        side_nav.Item(
          "Plain text",
          routes.to_path(routes.UuidTxt),
          icons.align_left,
        ),
        side_nav.Item(
          "Source post",
          routes.to_path(routes.UuidSource),
          icons.twitter,
        ),
      ]),
    ],
    dock: dock.view("Menu", [
      dock.Link("Home", routes.to_path(routes.Index), icons.home_simple_door),
      dock.Link("Plain text", routes.to_path(routes.UuidTxt), icons.align_left),
      dock.Link("Source post", routes.to_path(routes.UuidSource), icons.twitter),
    ]),
  )
  |> base_layout.render
}

fn render_markdown(_: Nil) -> String {
  markdown.document([
    "# " <> uuid.value,
    markdown.list(
      list.map(uuid.fields, fn(field) { field.0 <> ": " <> field.1 }),
    ),
    markdown.link("Source post", uuid.source_url),
  ])
}

fn render_terminal(_: Nil) -> String {
  uuid.text(routes.to_url(routes.A6920af82f39417bB112Ced60f6d4ba7))
}

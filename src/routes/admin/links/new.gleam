import components/dock
import components/icons
import components/side_nav
import components/text_link
import features/links/link.{type Draft, type Errors}
import features/links/link_form
import features/links/submission
import gleam/javascript/promise.{type Promise}
import gleam/option.{None}
import layouts/base as base_layout
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import routes
import server/access
import server/context.{type Context}
import server/failure.{type Failure}
import server/form
import server/route.{type Route}

pub type Editing {
  Editing(draft: Draft, errors: Errors)
}

pub fn route() -> Route(Context, Nil) {
  route.form(load:, submit:, render_html:)
  |> route.guard(with: access.require)
}

fn load(_: Context, _: Nil) -> Promise(Result(Editing, Failure)) {
  promise.resolve(Ok(Editing(link.empty_draft, link.no_errors)))
}

fn submit(
  context: Context,
  _: Nil,
  fields: List(#(String, String)),
) -> Promise(Result(form.Submission(Editing), Failure)) {
  let draft = submission.draft(fields)
  use submitted <- promise.map(submission.submit(
    context.env,
    draft,
    replacing: None,
  ))

  case submitted {
    Ok(saved) ->
      Ok(form.Accepted(redirect_to: routes.to_path(routes.LinksId(saved.id))))
    Error(errors) -> Ok(form.Rejected(Editing(draft, errors)))
  }
}

fn render_html(editing: Editing) -> Element(Nil) {
  let Editing(draft:, errors:) = editing

  base_layout.Document(
    title: "New link",
    open_graph: [],
    head: [],
    content: [
      html.div([attribute.class("grid enter gap-y-8")], [
        html.h1([attribute.class("sr-only")], [html.text("New link")]),
        html.p([attribute.class("text-muted")], [
          html.text("Add a link to "),
          text_link.view(
            text: routes.to_path(routes.Links),
            href: routes.to_path(routes.Links),
            icon: None,
          ),
          html.text(". It gets a short URL at "),
          html.code([attribute.class("font-mono text-sm")], [
            html.text(link.display_url(link.short_url("<id>"))),
          ]),
          html.text("."),
        ]),
        link_form.view(draft, errors, "Add link"),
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
    right: [],
    dock: dock.view("Menu", [
      dock.Link("Home", routes.to_path(routes.Index), icons.home_simple_door),
      dock.Link("All links", routes.to_path(routes.Links), icons.list),
    ]),
  )
  |> base_layout.render
}

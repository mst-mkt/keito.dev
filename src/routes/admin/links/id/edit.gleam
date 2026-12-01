import components/dock
import components/icons
import components/side_nav
import components/text_link
import features/links/link.{
  type Draft, type Errors, type Link, display_url, no_errors, short_url,
  to_draft,
}
import features/links/link_form
import features/links/store
import features/links/submission
import gleam/javascript/promise.{type Promise}
import gleam/option.{None, Some}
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

pub type Editing {
  Editing(link: Link, draft: Draft, errors: Errors)
}

pub fn route() -> Route(Context, String) {
  route.form(load:, submit:, render_html:)
  |> route.guard(with: access.require)
}

fn load(context: Context, id: String) -> Promise(Result(Editing, Failure)) {
  use link <- promise.try_await(
    store.get(context.env, id) |> failure.replace(with: NotFound),
  )

  promise.resolve(Ok(Editing(link, to_draft(link), no_errors)))
}

fn submit(
  context: Context,
  id: String,
  fields: List(#(String, String)),
) -> Promise(Result(form.Submission(Editing), Failure)) {
  use link <- promise.try_await(
    store.get(context.env, id) |> failure.replace(with: NotFound),
  )
  let draft = submission.draft(fields)
  use submitted <- promise.map(submission.submit(
    context.env,
    draft,
    replacing: Some(link.id),
  ))

  case submitted {
    Ok(saved) ->
      Ok(form.Accepted(redirect_to: routes.to_path(routes.LinksId(saved.id))))
    Error(errors) -> Ok(form.Rejected(Editing(link, draft, errors)))
  }
}

fn render_html(editing: Editing) -> Element(Nil) {
  let Editing(link:, draft:, errors:) = editing

  base_layout.Document(
    title: "Edit " <> link.name,
    open_graph: [],
    head: [],
    content: [
      html.div([attribute.class("grid enter gap-y-8")], [
        html.h1([attribute.class("sr-only")], [
          html.text("Edit " <> link.name),
        ]),
        html.p([attribute.class("text-muted")], [
          html.text("Editing "),
          text_link.view(
            text: link.name,
            href: routes.to_path(routes.LinksId(link.id)),
            icon: None,
          ),
          html.text(" "),
          html.span([attribute.class("text-subtle")], [
            html.text("(" <> display_url(short_url(link.id)) <> ")"),
          ]),
          html.text("."),
        ]),
        link_form.view(draft, errors, "Save changes"),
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
    right: [
      side_nav.view("Actions", [
        side_nav.Item(
          "Delete",
          routes.to_path(routes.AdminLinksIdDelete(link.id)),
          icons.trash,
        ),
      ]),
    ],
    dock: dock.view("Menu", [
      dock.Link("Home", routes.to_path(routes.Index), icons.home_simple_door),
      dock.Link(
        "Back to " <> link.name,
        routes.to_path(routes.LinksId(link.id)),
        icons.arrow_left,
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

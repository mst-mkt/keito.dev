import gleam/http.{type Method, Delete, Get, Head, Post}
import gleam/http/request.{type Request}
import gleam/http/response.{type Response}
import gleam/javascript/promise.{type Promise}
import gleam/string
import hinoto/body.{type Body, EmptyBody, StringBody}
import lustre/element/html
import server/failure.{Forbidden}
import server/form
import server/route.{type Route}

const browser = "Mozilla/5.0 (X11; Linux x86_64)"

const curl = "curl/8.11.1"

fn page() -> Route(Nil, Nil) {
  route.page(
    load: fn(_, _) { promise.resolve(Ok("content")) },
    render: route.Render(
      html: fn(data) { html.p([], [html.text(data)]) },
      markdown: fn(data) { "markdown " <> data },
      terminal: fn(data) { "terminal " <> data },
    ),
  )
}

fn form_page() -> Route(Nil, Nil) {
  route.form(
    load: fn(_, _) { promise.resolve(Ok("")) },
    submit: fn(_, _, fields) {
      case fields {
        [#("id", "")] -> form.Rejected("ID is required.")
        [#("id", id), ..] -> form.Accepted(redirect_to: "/links/" <> id)
        _ -> form.Rejected("")
      }
      |> Ok
      |> promise.resolve
    },
    render_html: fn(error) { html.p([], [html.text(error)]) },
  )
}

fn new_request(
  method: Method,
  headers: List(#(String, String)),
) -> Request(Body) {
  request.Request(..request.new(), method:, headers:)
  |> request.set_path("/blog")
  |> request.set_body(EmptyBody)
}

fn serve(
  route: Route(Nil, Nil),
  req: Request(Body),
) -> Promise(Response(Body)) {
  use served <- promise.map(route.serve(route, req, Nil, Nil))
  let assert Ok(res) = served

  res
}

fn text(res: Response(Body)) -> String {
  let assert StringBody(text) = res.body

  text
}

pub fn browser_receives_html_test() {
  let req =
    new_request(Get, [
      #("user-agent", browser),
      #("accept", "text/html,application/xhtml+xml,*/*;q=0.8"),
    ])

  use res <- promise.map(serve(page(), req))

  assert response.get_header(res, "content-type")
    == Ok("text/html; charset=utf-8")
}

pub fn markdown_is_served_when_preferred_test() {
  let req =
    new_request(Get, [
      #("user-agent", browser),
      #("accept", "text/markdown, text/html;q=0.9"),
    ])

  use res <- promise.map(serve(page(), req))

  assert response.get_header(res, "content-type")
    == Ok("text/markdown; charset=utf-8")
  assert text(res) == "markdown content"
}

pub fn terminal_client_receives_plain_text_test() {
  let req = new_request(Get, [#("user-agent", curl), #("accept", "*/*")])

  use res <- promise.map(serve(page(), req))

  assert response.get_header(res, "content-type")
    == Ok("text/plain; charset=utf-8")
  assert text(res) == "terminal content"
}

pub fn terminal_client_can_ask_for_markdown_test() {
  let req =
    new_request(Get, [#("user-agent", curl), #("accept", "text/markdown")])

  use res <- promise.map(serve(page(), req))

  assert text(res) == "markdown content"
}

pub fn page_advertises_other_formats_test() {
  let req =
    new_request(Get, [#("user-agent", browser), #("accept", "text/html")])

  use res <- promise.map(serve(page(), req))

  assert response.get_header(res, "link")
    == Ok("</blog>; rel=\"alternate\"; type=\"text/markdown\"")
  assert response.get_header(res, "vary") == Ok("accept, user-agent")
}

pub fn head_request_is_answered_like_get_test() {
  let req = new_request(Head, [#("user-agent", curl)])

  use res <- promise.map(serve(page(), req))

  assert res.status == 200
  assert response.get_header(res, "content-type")
    == Ok("text/plain; charset=utf-8")
}

pub fn unsupported_method_is_answered_with_allowed_methods_test() {
  let req = new_request(Delete, [])

  use served <- promise.map(route.serve(page(), req, Nil, Nil))
  let assert Error(failure) = served
  let res = failure.to_response(failure)

  assert res.status == 405
  assert response.get_header(res, "allow") == Ok("GET, HEAD")
}

pub fn failed_guard_stops_request_before_loading_test() {
  let guarded =
    route.page(
      load: fn(_, _) { panic as "load must not run" },
      render: route.Render(
        html: fn(_) { html.p([], []) },
        markdown: fn(_) { "" },
        terminal: fn(_) { "" },
      ),
    )
    |> route.guard(with: fn(_) { Error(Forbidden) })
  let req = new_request(Get, [])

  use served <- promise.map(route.serve(guarded, req, Nil, Nil))

  assert served == Error(Forbidden)
}

pub fn accepted_form_redirects_to_result_test() {
  let req =
    new_request(Post, [])
    |> request.set_body(StringBody("id=github&name=GitHub"))

  use res <- promise.map(serve(form_page(), req))

  assert res.status == 303
  assert response.get_header(res, "location") == Ok("/links/github")
}

pub fn rejected_form_is_rendered_again_as_bad_request_test() {
  let req = new_request(Post, []) |> request.set_body(StringBody("id="))

  use res <- promise.map(serve(form_page(), req))

  assert res.status == 400
  assert string.contains(text(res), "<p>ID is required.</p>")
}

pub fn form_is_always_served_as_html_test() {
  let req = new_request(Get, [#("accept", "text/markdown")])

  use res <- promise.map(serve(form_page(), req))

  assert response.get_header(res, "content-type")
    == Ok("text/html; charset=utf-8")
}

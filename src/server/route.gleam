import gleam/http.{type Method, Get, Head, Post}
import gleam/http/request.{type Request}
import gleam/http/response.{type Response}
import gleam/javascript/promise.{type Promise}
import gleam/list
import gleam/pair
import hinoto/body.{type Body}
import lustre/element.{type Element}
import server/failure.{type Failure, MethodNotAllowed}
import server/form.{type Submission}
import server/negotiation
import server/respond

pub opaque type Route(context, params) {
  Route(
    guards: List(fn(context) -> Result(Nil, Failure)),
    handlers: List(#(Method, Handler(context, params))),
  )
}

type Handler(context, params) =
  fn(Request(Body), context, params) -> Promise(Result(Response(Body), Failure))

pub type Render(data) {
  Render(
    html: fn(data) -> Element(Nil),
    markdown: fn(data) -> String,
    terminal: fn(data) -> String,
  )
}

type Format {
  Html
  Markdown
  Terminal
}

pub fn new() -> Route(context, params) {
  Route(guards: [], handlers: [])
}

pub fn page(
  load load: fn(context, params) -> Promise(Result(data, Failure)),
  render render: Render(data),
) -> Route(context, params) {
  new()
  |> add_handler(Get, fn(req, context, params) {
    use data <- promise.map_try(load(context, params))

    Ok(render_page(req, data, render))
  })
}

pub fn form(
  load load: fn(context, params) -> Promise(Result(data, Failure)),
  submit submit: fn(context, params, List(#(String, String))) ->
    Promise(Result(Submission(data), Failure)),
  render_html render_html: fn(data) -> Element(Nil),
) -> Route(context, params) {
  new()
  |> add_handler(Get, fn(_, context, params) {
    use data <- promise.map_try(load(context, params))

    Ok(respond.content(200, respond.Html(render_html(data))))
  })
  |> add_handler(Post, fn(req, context, params) {
    form.submit(req, submit(context, params, _), render_html)
  })
}

pub fn on(
  route: Route(context, params),
  method: Method,
  handler: fn(context, params) -> Promise(Result(Response(Body), Failure)),
) -> Route(context, params) {
  add_handler(route, method, fn(_, context, params) { handler(context, params) })
}

pub fn guard(
  route: Route(context, params),
  with guard: fn(context) -> Result(Nil, Failure),
) -> Route(context, params) {
  Route(..route, guards: [guard, ..route.guards])
}

pub fn serve(
  route: Route(context, params),
  req: Request(Body),
  context: context,
  params: params,
) -> Promise(Result(Response(Body), Failure)) {
  let guard_result = list.try_each(route.guards, fn(guard) { guard(context) })

  case guard_result, list.key_find(route.handlers, req.method) {
    Error(failure), _ -> promise.resolve(Error(failure))
    Ok(Nil), Ok(handler) -> handler(req, context, params)
    Ok(Nil), Error(Nil) -> {
      let allowed_methods = list.map(route.handlers, pair.first)

      promise.resolve(Error(MethodNotAllowed(allowed_methods)))
    }
  }
}

fn add_handler(
  route: Route(context, params),
  method: Method,
  handler: Handler(context, params),
) -> Route(context, params) {
  let handlers = list.key_set(route.handlers, method, handler)
  let handlers = case method {
    Get -> list.key_set(handlers, Head, handler)
    _ -> handlers
  }

  Route(..route, handlers:)
}

fn render_page(
  req: Request(Body),
  data: data,
  render: Render(data),
) -> Response(Body) {
  let offers = case negotiation.is_terminal(req) {
    True -> [
      #("text/plain", Terminal),
      #("text/html", Html),
      #("text/markdown", Markdown),
    ]
    False -> [#("text/html", Html), #("text/markdown", Markdown)]
  }
  let #(media_type, format) = negotiation.choose(req, offers)
  let content = case format {
    Html -> respond.Html(render.html(data))
    Markdown -> respond.Markdown(render.markdown(data))
    Terminal -> respond.Text(render.terminal(data))
  }

  respond.content(200, content)
  |> negotiation.set_headers(req, offers, media_type)
}

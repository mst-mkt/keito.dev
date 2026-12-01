import gleam/http/request.{type Request}
import gleam/http/response.{type Response}
import gleam/javascript/promise.{type Promise}
import gleam/result
import gleam/uri
import hinoto/body.{type Body}
import lustre/element.{type Element}
import server/failure.{type Failure, BadRequest}
import server/respond

pub type Submission(data) {
  Accepted(redirect_to: String)
  Rejected(data)
}

pub fn submit(
  req: Request(Body),
  action: fn(List(#(String, String))) ->
    Promise(Result(Submission(data), Failure)),
  render: fn(data) -> Element(Nil),
) -> Promise(Result(Response(Body), Failure)) {
  use fields <- promise.try_await(read_fields(req))
  use submission <- promise.map_try(action(fields))

  case submission {
    Accepted(redirect_to:) -> respond.redirect(303, to: redirect_to)
    Rejected(data) -> respond.content(400, respond.Html(render(data)))
  }
  |> Ok
}

fn read_fields(
  req: Request(Body),
) -> Promise(Result(List(#(String, String)), Failure)) {
  use content <- promise.map(body.read_text(req.body))

  content
  |> result.replace_error(Nil)
  |> result.try(uri.parse_query)
  |> result.replace_error(BadRequest)
}

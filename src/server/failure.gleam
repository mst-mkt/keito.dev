import gleam/http.{type Method}
import gleam/http/response.{type Response}
import gleam/javascript/promise.{type Promise}
import gleam/list
import gleam/result
import gleam/string
import hinoto/body.{type Body}
import server/respond

pub type Failure {
  NotFound
  Forbidden
  Unavailable
  BadRequest
  MethodNotAllowed(allowed: List(Method))
}

pub fn replace(
  loaded: Promise(Result(value, error)),
  with failure: Failure,
) -> Promise(Result(value, Failure)) {
  promise.map(loaded, result.replace_error(_, failure))
}

pub fn to_response(failure: Failure) -> Response(Body) {
  let #(status, reason) = case failure {
    NotFound -> #(404, "Not Found")
    Forbidden -> #(403, "Forbidden")
    Unavailable -> #(503, "Service Unavailable")
    BadRequest -> #(400, "Bad Request")
    MethodNotAllowed(_) -> #(405, "Method Not Allowed")
  }
  let res = respond.content(status, respond.Text(reason))

  case failure {
    MethodNotAllowed(allowed) ->
      response.set_header(
        res,
        "allow",
        list.map(allowed, http.method_to_string) |> string.join(", "),
      )
    _ -> res
  }
}

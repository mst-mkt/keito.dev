import gleam/http.{type Method, Get, Post}
import gleam/http/request.{type Request}
import gleam/javascript/promise.{type Promise}
import hinoto/body.{type Body, EmptyBody}
import server/csrf
import server/failure.{type Failure, Forbidden}

fn new_request(method: Method, origin: Result(String, Nil)) -> Request(Body) {
  let req =
    request.new()
    |> request.set_method(method)
    |> request.set_header("host", "keito.dev")
    |> request.set_body(EmptyBody)

  case origin {
    Ok(origin) -> request.set_header(req, "origin", origin)
    Error(Nil) -> req
  }
}

fn protect(req: Request(Body)) -> Promise(Result(Nil, Failure)) {
  csrf.protect(req, fn() { promise.resolve(Ok(Nil)) })
}

pub fn cross_origin_post_is_forbidden_test() {
  let req = new_request(Post, Ok("https://example.com"))

  use result <- promise.map(protect(req))

  assert result == Error(Forbidden)
}

pub fn same_origin_post_is_allowed_test() {
  let req = new_request(Post, Ok("https://keito.dev"))

  use result <- promise.map(protect(req))

  assert result == Ok(Nil)
}

pub fn post_without_origin_is_allowed_for_non_browser_clients_test() {
  let req = new_request(Post, Error(Nil))

  use result <- promise.map(protect(req))

  assert result == Ok(Nil)
}

pub fn cross_origin_get_is_allowed_test() {
  let req = new_request(Get, Ok("https://example.com"))

  use result <- promise.map(protect(req))

  assert result == Ok(Nil)
}

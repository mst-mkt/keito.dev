import gleam/http/response
import gleam/int
import gleam/javascript/promise.{type Promise}
import hinoto.{type JsResponse}
import hinoto/body.{type JsTypedArray, TypedArrayBody}
import hinoto/runtime/workers

type Cache

pub fn get(name: String, key: String) -> Promise(Result(JsTypedArray, Nil)) {
  use cache <- promise.await(open(name))
  use found <- promise.await(match(cache, key))

  case found {
    Ok(response) -> bytes(response) |> promise.map(Ok)
    Error(Nil) -> promise.resolve(Error(Nil))
  }
}

pub fn put(
  name: String,
  key: String,
  body: JsTypedArray,
  content_type: String,
  ttl: Int,
) -> Promise(Nil) {
  let response =
    response.new(200)
    |> response.set_header("content-type", content_type)
    |> response.set_header("cache-control", "max-age=" <> int.to_string(ttl))
    |> response.set_body(TypedArrayBody(body))
    |> workers.to_workers_response

  use cache <- promise.await(open(name))
  do_put(cache, key, response)
}

@external(javascript, "./cache.ffi.ts", "open")
fn open(name: String) -> Promise(Cache)

@external(javascript, "./cache.ffi.ts", "match")
fn match(cache: Cache, key: String) -> Promise(Result(JsResponse, Nil))

@external(javascript, "./cache.ffi.ts", "put")
fn do_put(cache: Cache, key: String, response: JsResponse) -> Promise(Nil)

@external(javascript, "./cache.ffi.ts", "bytes")
fn bytes(response: JsResponse) -> Promise(JsTypedArray)

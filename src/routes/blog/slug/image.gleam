import features/blog/images
import gleam/bool
import gleam/dict
import gleam/http.{Get}
import gleam/http/response.{type Response, Response}
import gleam/javascript/promise.{type Promise}
import gleam/list
import gleam/result
import hinoto/body.{type Body, EmptyBody, ReadableStreamBody}
import lib/stream
import server/context.{type Context}
import server/failure.{type Failure, NotFound, Unavailable}
import server/route.{type Route}

pub fn route() -> Route(Context, #(String, String)) {
  route.new()
  |> route.on(Get, get)
}

fn get(
  context: Context,
  params: #(String, String),
) -> Promise(Result(Response(Body), Failure)) {
  let #(slug, path) = params
  use sizes <- promise.await(images.sizes(context, slug))
  use <- bool.guard(
    result.map(sizes, dict.has_key(_, "./" <> path)) != Ok(True),
    promise.resolve(Error(NotFound)),
  )
  let headers =
    list.filter(context.request.headers, fn(header) {
      list.contains(["if-none-match", "if-modified-since"], header.0)
    })
  use found <- promise.map_try(
    images.get(context, slug, path, headers)
    |> failure.replace(with: Unavailable),
  )

  case found {
    Response(status: 304, headers:, ..) ->
      Response(status: 304, headers:, body: EmptyBody)
      |> response.set_header("cache-control", "public, max-age=86400")
    Response(status: 200, headers:, body:) ->
      Response(
        status: 200,
        headers:,
        body: ReadableStreamBody(stream.from_fetch_body(body)),
      )
      |> response.set_header("cache-control", "public, max-age=86400")
    Response(status:, headers:, body:) ->
      Response(
        status:,
        headers:,
        body: ReadableStreamBody(stream.from_fetch_body(body)),
      )
  }
  |> Ok
}

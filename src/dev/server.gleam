import features/blog/og_card
import gleam/http.{Get}
import gleam/http/request
import gleam/http/response.{type Response}
import gleam/javascript/promise.{type Promise}
import gleam/list
import gleam/option
import gleam/result
import hinoto.{type JsRequest, type JsResponse}
import hinoto/body.{type Body}
import hinoto/runtime/workers.{type WorkersContext}
import pages/story
import platform/cloudflare/env.{type Env}
import server
import server/context.{type Context}
import server/failure.{type Failure, Unavailable}
import server/respond
import server/route.{type Route}

pub fn fetch(
  js_request: JsRequest,
  env: Env,
  ctx: WorkersContext,
) -> Promise(JsResponse) {
  server.serve(js_request, env, ctx, handle)
}

fn handle(context: Context) -> Promise(Result(Response(Body), Failure)) {
  let req = context.request

  case request.path_segments(req) {
    ["story", "og.png"] -> route.serve(og_png(), req, context, Nil)
    ["story", ..segments] -> route.serve(story.route(), req, context, segments)
    _ -> server.handle(context)
  }
}

fn og_png() -> Route(Context, Nil) {
  route.new()
  |> route.on(Get, fn(context: Context, _) {
    let query = request.get_query(context.request) |> result.unwrap([])
    let param = fn(name) { list.key_find(query, name) }
    let card =
      og_card.OgCard(
        title: param("title") |> result.unwrap(""),
        emoji: param("emoji") |> result.unwrap(""),
        description: param("description") |> option.from_result,
      )
    use png <- promise.map_try(
      og_card.render(card) |> failure.replace(with: Unavailable),
    )

    Ok(respond.content(200, respond.Png(png)))
  })
}

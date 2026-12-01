import dev/story/routes as story_routes
import gleam/http/request
import gleam/http/response.{type Response}
import gleam/javascript/promise.{type Promise}
import hinoto.{type JsRequest, type JsResponse}
import hinoto/body.{type Body}
import hinoto/runtime/workers.{type WorkersContext}
import platform/cloudflare/env.{type Env}
import server
import server/context.{type Context}
import server/failure.{type Failure}
import server/route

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
    ["story", "og.png"] -> route.serve(story_routes.og_png(), req, context, Nil)
    ["story", ..segments] ->
      route.serve(story_routes.viewer(), req, context, segments)
    _ -> server.handle(context)
  }
}

import gleam/http/request
import gleam/javascript/promise.{type Promise}
import hinoto.{type JsRequest, type JsResponse}
import hinoto/runtime/workers.{type WorkersContext}
import pages/blog/slug/og
import pages/story
import platform/cloudflare/env.{type Env}
import server
import server/middleware
import server/router

pub fn fetch(
  js_request: JsRequest,
  env: Env,
  ctx: WorkersContext,
) -> Promise(JsResponse) {
  use req, context <- server.serve(js_request, env, ctx)

  case request.path_segments(req) {
    ["story", "og.png"] -> {
      use req <- middleware.apply(req)
      og.preview(req)
    }
    ["story", ..segments] -> {
      use req <- middleware.apply(req)
      story.handle(req, context, segments)
    }
    _ -> router.route(req, context)
  }
}

import gleam/http/request
import gleam/javascript/promise.{type Promise}
import hinoto.{type JsRequest, type JsResponse}
import hinoto/runtime/workers.{type WorkersContext}
import lib/assets.{type Assets}
import pages/blog/slug/og
import pages/story
import platform/cloudflare/env.{type Env}
import server
import server/middleware
import server/router

pub fn handler(
  assets: Assets,
) -> fn(JsRequest, Env, WorkersContext) -> Promise(JsResponse) {
  use req, context <- server.serve(assets)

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

import gleam/http/request.{type Request}
import gleam/http/response.{type Response}
import gleam/javascript/promise.{type Promise}
import hinoto.{type JsRequest, type JsResponse}
import hinoto/body.{type Body}
import hinoto/runtime/workers.{type WorkersContext}
import lib/assets.{type Assets}
import platform/cloudflare/env.{type Env}
import server/context.{type Context, Context}
import server/router

pub fn handler(
  assets: Assets,
) -> fn(JsRequest, Env, WorkersContext) -> Promise(JsResponse) {
  serve(assets, router.route)
}

pub fn serve(
  assets: Assets,
  route: fn(Request(Body), Context) -> Promise(Response(Body)),
) -> fn(JsRequest, Env, WorkersContext) -> Promise(JsResponse) {
  fn(request, env, ctx) {
    let context = Context(env:, ctx:, assets:)
    let serve =
      workers.serve(fn(hinoto) {
        use req <- hinoto.handle(hinoto)
        route(req, context)
      })
    serve(request, ctx)
  }
}

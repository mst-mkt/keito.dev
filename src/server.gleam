import gleam/http/request.{type Request}
import gleam/http/response.{type Response}
import gleam/javascript/promise.{type Promise}
import hinoto.{type JsRequest, type JsResponse}
import hinoto/body.{type Body}
import hinoto/runtime/workers.{type WorkersContext}
import platform/cloudflare/env.{type Env}
import server/context.{type Context, Context}
import server/router

pub fn fetch(
  js_request: JsRequest,
  env: Env,
  ctx: WorkersContext,
) -> Promise(JsResponse) {
  serve(js_request, env, ctx, router.route)
}

pub fn serve(
  js_request: JsRequest,
  env: Env,
  ctx: WorkersContext,
  route: fn(Request(Body), Context) -> Promise(Response(Body)),
) -> Promise(JsResponse) {
  let context = Context(env:, ctx:)
  let serve =
    workers.serve(fn(hinoto) {
      use req <- hinoto.handle(hinoto)
      route(req, context)
    })

  serve(js_request, ctx)
}

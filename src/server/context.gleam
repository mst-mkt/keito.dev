import gleam/http/request.{type Request}
import hinoto/body.{type Body}
import hinoto/runtime/workers.{type WorkersContext}
import platform/cloudflare/env.{type Env}

pub type Context {
  Context(request: Request(Body), env: Env, ctx: WorkersContext)
}

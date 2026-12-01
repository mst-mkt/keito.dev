import hinoto/runtime/workers.{type WorkersContext}
import platform/cloudflare/env.{type Env}

pub type Context {
  Context(env: Env, ctx: WorkersContext)
}

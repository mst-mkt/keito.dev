import hinoto/runtime/workers.{type WorkersContext}
import lib/assets.{type Assets}
import platform/cloudflare/env.{type Env}

pub type Context {
  Context(env: Env, ctx: WorkersContext, assets: Assets)
}

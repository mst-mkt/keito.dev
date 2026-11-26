import bindings/env.{type Env}
import hinoto/runtime/workers.{type WorkersContext}
import lib/assets.{type Assets}

pub type Context {
  Context(env: Env, ctx: WorkersContext, assets: Assets)
}

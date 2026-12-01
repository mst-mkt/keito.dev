import gleam/bool
import gleam/http/request
import platform/vite/env as vite_env
import server/context.{type Context}
import server/failure.{type Failure, Forbidden}

const assertion_header = "cf-access-jwt-assertion"

pub fn require(context: Context) -> Result(Nil, Failure) {
  use <- bool.guard(vite_env.is_dev(), Ok(Nil))

  case request.get_header(context.request, assertion_header) {
    Ok(_) -> Ok(Nil)
    Error(Nil) -> Error(Forbidden)
  }
}

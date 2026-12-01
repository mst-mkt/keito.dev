import features/links/store
import gleam/http.{Get}
import gleam/http/response.{type Response}
import gleam/javascript/promise.{type Promise}
import hinoto/body.{type Body}
import server/context.{type Context}
import server/failure.{type Failure, NotFound}
import server/respond
import server/route.{type Route}

pub fn route() -> Route(Context, String) {
  route.new()
  |> route.on(Get, get)
}

fn get(
  context: Context,
  id: String,
) -> Promise(Result(Response(Body), Failure)) {
  use link <- promise.map_try(
    store.get(context.env, id) |> failure.replace(with: NotFound),
  )

  Ok(respond.redirect(302, to: link.url))
}

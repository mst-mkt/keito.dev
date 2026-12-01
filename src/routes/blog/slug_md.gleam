import features/blog/store
import gleam/http.{Get}
import gleam/http/response.{type Response}
import gleam/javascript/promise.{type Promise}
import hinoto/body.{type Body}
import server/context.{type Context}
import server/failure.{type Failure, NotFound, Unavailable}
import server/respond
import server/route.{type Route}

pub fn route() -> Route(Context, String) {
  route.new()
  |> route.on(Get, get)
}

fn get(
  context: Context,
  slug: String,
) -> Promise(Result(Response(Body), Failure)) {
  use _ <- promise.try_await(
    store.get(context, slug) |> failure.replace(with: NotFound),
  )
  use source <- promise.map_try(
    store.source(context, slug) |> failure.replace(with: Unavailable),
  )

  Ok(respond.content(200, respond.Markdown(source)))
}

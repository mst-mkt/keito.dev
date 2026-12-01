import features/blog/og_card
import features/blog/store
import gleam/http.{Get}
import gleam/http/response.{type Response}
import gleam/javascript/promise.{type Promise}
import hinoto/body.{type Body}
import lib/duration
import platform/cloudflare/cache
import platform/cloudflare/execution_context
import routes
import server/context.{type Context}
import server/failure.{type Failure, NotFound, Unavailable}
import server/respond
import server/route.{type Route}
import site

pub fn route() -> Route(Context, String) {
  route.new()
  |> route.on(Get, get)
}

fn get(
  context: Context,
  slug: String,
) -> Promise(Result(Response(Body), Failure)) {
  use entry <- promise.try_await(
    store.get(context, slug) |> failure.replace(with: NotFound),
  )
  let card = og_card.from_post(entry)
  let key =
    site.origin
    <> routes.to_path(routes.BlogSlugOgPng(slug))
    <> "?"
    <> og_card.to_query(card)

  use cached <- promise.await(
    cache.get("og-image", key) |> promise.rescue(fn(_) { Error(Nil) }),
  )

  let png = case cached {
    Ok(png) -> promise.resolve(Ok(png))
    Error(Nil) -> {
      use rendered <- promise.map(og_card.render(card))

      case rendered {
        Ok(png) ->
          cache.put("og-image", key, png, "image/png", duration.days(30))
          |> execution_context.wait_until(context.ctx, _)
        Error(Nil) -> Nil
      }
      rendered
    }
  }
  use png <- promise.map_try(png |> failure.replace(with: Unavailable))

  respond.content(200, respond.Png(png))
  |> response.set_header("cache-control", "public, max-age=86400")
  |> Ok
}

import features/links/store
import features/links/wallet
import gleam/http.{Get}
import gleam/http/response.{type Response}
import gleam/javascript/promise.{type Promise}
import gleam/string
import hinoto/body.{type Body}
import platform/cloudflare/env
import plinth/javascript/console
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
  use link <- promise.try_await(
    store.get(context.env, id) |> failure.replace(with: NotFound),
  )
  use signed <- promise.map(wallet.save_url(
    issuer_id: env.google_wallet_issuer_id(context.env),
    service_account: env.google_wallet_service_account(context.env),
    private_key: env.google_wallet_private_key(context.env),
    link:,
  ))

  case signed {
    Ok(url) ->
      respond.redirect(302, to: url)
      |> response.set_header("cache-control", "no-store")
    Error(error) -> {
      console.error(
        "Google Wallet: " <> link.id <> ": " <> string.inspect(error),
      )
      respond.content(
        500,
        respond.Text("Failed to create a Google Wallet pass."),
      )
    }
  }
  |> Ok
}

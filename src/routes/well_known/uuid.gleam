import features/uuid/uuid
import gleam/http.{Get}
import gleam/http/response.{type Response}
import gleam/javascript/promise.{type Promise}
import hinoto/body.{type Body}
import routes
import server/context.{type Context}
import server/failure.{type Failure}
import server/respond
import server/route.{type Route}

pub fn route() -> Route(Context, Nil) {
  route.new()
  |> route.on(Get, get)
}

fn get(_: Context, _: Nil) -> Promise(Result(Response(Body), Failure)) {
  promise.resolve(
    Ok(respond.content(
      200,
      respond.Text(
        uuid.text(routes.to_url(routes.A6920af82f39417bB112Ced60f6d4ba7)),
      ),
    )),
  )
}

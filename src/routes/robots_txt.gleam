import gleam/http.{Get}
import gleam/http/response.{type Response}
import gleam/javascript/promise.{type Promise}
import gleam/string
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
  [
    "User-agent: *",
    "Content-Signal: search=yes, ai-input=yes, ai-train=yes",
    "Allow: /",
    "Disallow: /_/",
    "Disallow: /links/*/wallet",
    "Sitemap: " <> routes.to_url(routes.SitemapXml),
    "",
  ]
  |> string.join("\n")
  |> respond.Text
  |> respond.content(200, _)
  |> Ok
  |> promise.resolve
}

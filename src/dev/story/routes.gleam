import dev/story/page.{type Module}
import dev/story/viewer
import features/blog/og_card
import gleam/http.{Get}
import gleam/http/request
import gleam/javascript/array.{type Array}
import gleam/javascript/promise
import gleam/list
import gleam/option
import gleam/result
import server/context.{type Context}
import server/failure.{NotFound, Unavailable}
import server/respond
import server/route.{type Route}

@external(javascript, "virtual:stories", "modules")
fn story_modules() -> Array(Module)

pub fn viewer() -> Route(Context, List(String)) {
  route.new()
  |> route.on(Get, fn(context: Context, segments) {
    let query = request.get_query(context.request) |> result.unwrap([])

    promise.resolve(case array.to_list(story_modules()) {
      [] -> Error(NotFound)
      [#(first_module, _), ..] as modules ->
        Ok(case page.resolve(modules, segments) {
          Ok(resolved) ->
            respond.content(
              200,
              respond.Html(viewer.view(modules, resolved, query)),
            )
          Error(Nil) -> respond.redirect(302, to: page.docs_path(first_module))
        })
    })
  })
}

pub fn og_png() -> Route(Context, Nil) {
  route.new()
  |> route.on(Get, fn(context: Context, _) {
    let query = request.get_query(context.request) |> result.unwrap([])
    let param = fn(name) { list.key_find(query, name) }
    let card =
      og_card.OgCard(
        title: param("title") |> result.unwrap(""),
        emoji: param("emoji") |> result.unwrap(""),
        description: param("description") |> option.from_result,
      )
    use png <- promise.map_try(
      og_card.render(card) |> failure.replace(with: Unavailable),
    )

    Ok(respond.content(200, respond.Png(png)))
  })
}

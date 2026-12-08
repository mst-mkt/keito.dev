import features/blog/embed/api/cache
import features/blog/embed/api/remote
import features/blog/embed/components/slide.{type Slide, Link, Slide}
import gleam/dynamic/decode.{type Decoder}
import gleam/fetch.{type FetchBody}
import gleam/http/response.{type Response}
import gleam/int
import gleam/javascript/promise.{type Promise}
import gleam/json
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/string
import gleam/uri
import lib/html_entity
import lib/url
import platform/cloudflare/html_head.{type Head}
import server/context.{type Context}

pub fn fetch(
  context: Context,
  url: String,
  host: String,
) -> Promise(Result(Slide, Nil)) {
  use body <- promise.map(
    cache.get(context, "slidev:" <> url, fn() {
      remote.get(deck(url), read_page)
    }),
  )

  cache.parse(body, decoder(url, host))
}

@internal
pub fn deck(slide: String) -> String {
  let last =
    uri.parse(slide)
    |> result.map(fn(parsed) { uri.path_segments(parsed.path) })
    |> result.try(list.last)

  case result.try(last, int.parse) {
    Ok(_) -> url.resolve("./", against: slide) |> result.unwrap(slide)
    Error(Nil) -> slide
  }
}

fn read_page(response: Response(FetchBody)) -> Promise(Result(String, Nil)) {
  use head <- promise.map(html_head.read(response.body))

  Ok(encode_page(head, response.headers))
}

@internal
pub fn encode_page(head: Head, headers: List(#(String, String))) -> String {
  let meta = fn(name) {
    list.find_map(head.metas, fn(meta) {
      case meta.property == Some(name) {
        True -> option.to_result(meta.content, Nil)
        False -> Error(Nil)
      }
    })
  }
  let title =
    meta("og:title") |> result.lazy_or(fn() { list.first(head.titles) })

  json.object([
    #("slidev", json.bool(result.is_ok(meta("slidev:version")))),
    #("title", json.nullable(option.from_result(title), json.string)),
    #("embeddable", json.bool(embeddable(headers))),
  ])
  |> json.to_string
}

fn embeddable(headers: List(#(String, String))) -> Bool {
  let frame_ancestors =
    list.key_find(headers, "content-security-policy")
    |> result.map(fn(policy) {
      string.contains(string.lowercase(policy), "frame-ancestors")
    })

  list.key_find(headers, "x-frame-options") == Error(Nil)
  && frame_ancestors != Ok(True)
}

@internal
pub fn decoder(url: String, host: String) -> Decoder(Slide) {
  use slidev <- decode.field("slidev", decode.bool)
  use title <- decode.field("title", decode.optional(decode.string))
  use embeddable <- decode.field("embeddable", decode.bool)
  let title = case option.map(title, html_entity.decode) {
    Some(title) ->
      case string.ends_with(title, " - Slidev") {
        True -> string.drop_end(title, string.length(" - Slidev"))
        False -> title
      }
    None -> host
  }

  case slidev, embeddable {
    False, _ -> decode.failure(Link(url:, title:, host:), "Slidev deck")
    True, True ->
      decode.success(Slide(title:, player: embedded(url), width: 16, height: 9))
    True, False -> decode.success(Link(url:, title:, host:))
  }
}

fn embedded(url: String) -> String {
  case uri.parse(url) {
    Ok(uri.Uri(query: Some(query), ..) as parsed) ->
      uri.Uri(..parsed, query: Some(query <> "&embedded=true"))
      |> uri.to_string
    Ok(parsed) ->
      uri.Uri(..parsed, query: Some("embedded=true")) |> uri.to_string
    Error(Nil) -> url
  }
}

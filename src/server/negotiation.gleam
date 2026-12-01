import gleam/float
import gleam/http/request.{type Request}
import gleam/http/response.{type Response}
import gleam/int
import gleam/list
import gleam/pair
import gleam/result
import gleam/string
import hinoto/body.{type Body}

const terminal_clients = ["curl/", "wget/", "httpie/", "xh/"]

pub fn is_terminal(req: Request(Body)) -> Bool {
  let user_agent =
    request.get_header(req, "user-agent")
    |> result.unwrap("")
    |> string.lowercase

  list.any(terminal_clients, string.starts_with(user_agent, _))
}

pub fn choose(
  req: Request(Body),
  offers: List(#(String, offer)),
) -> #(String, offer) {
  let assert [first_offer, ..other_offers] = offers
    as "offers must not be empty"
  let accepted_ranges = parse_accept(req)
  let offer_quality = fn(offer) { quality(accepted_ranges, pair.first(offer)) }

  use best_offer, offer <- list.fold(other_offers, first_offer)
  case offer_quality(offer) >. offer_quality(best_offer) {
    True -> offer
    False -> best_offer
  }
}

pub fn set_headers(
  res: Response(Body),
  req: Request(Body),
  offers: List(#(String, offer)),
  selected_media_type: String,
) -> Response(Body) {
  let alternate_links =
    offers
    |> list.map(pair.first)
    |> list.filter(fn(media_type) { media_type != selected_media_type })
    |> list.map(fn(media_type) {
      "<" <> req.path <> ">; rel=\"alternate\"; type=\"" <> media_type <> "\""
    })

  case alternate_links {
    [] -> res
    _ ->
      res
      |> response.set_header("vary", "accept, user-agent")
      |> response.set_header("link", string.join(alternate_links, ", "))
  }
}

fn parse_accept(req: Request(Body)) -> List(#(String, Float)) {
  let accept_header = request.get_header(req, "accept") |> result.unwrap("*/*")
  use range <- list.map(string.split(accept_header, ","))
  let assert [media_range, ..parameters] = string.split(range, ";")

  #(string.lowercase(string.trim(media_range)), parse_quality(parameters))
}

fn parse_quality(parameters: List(String)) -> Float {
  list.find_map(parameters, fn(parameter) {
    case string.trim(parameter) {
      "q=" <> value ->
        float.parse(value)
        |> result.lazy_or(fn() { int.parse(value) |> result.map(int.to_float) })
      _ -> Error(Nil)
    }
  })
  |> result.unwrap(1.0)
}

fn quality(
  accepted_ranges: List(#(String, Float)),
  media_type: String,
) -> Float {
  let #(top_level_type, _) =
    string.split_once(media_type, "/") |> result.unwrap(#(media_type, ""))

  [media_type, top_level_type <> "/*", "*/*"]
  |> list.find_map(list.key_find(accepted_ranges, _))
  |> result.unwrap(0.0)
}

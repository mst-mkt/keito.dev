import features/blog/embed/api/slidev as api
import features/blog/embed/components/slide.{type Slide, Link, Slide}
import gleam/json
import gleam/option.{None, Some}
import gleam/result
import platform/cloudflare/html_head.{type Head, type Meta, Head, Meta}

const url = "https://talks.mk.gg/2026/vuefes-japan/1"

const host = "talks.mk.gg"

const title = "Astro is the new WordPress"

fn decode(
  head: Head,
  headers: List(#(String, String)),
) -> Result(Slide, json.DecodeError) {
  json.parse(api.encode_page(head, headers), api.decoder(url, host))
}

fn deck() -> Head {
  Head(
    base: None,
    titles: [title],
    metas: [property("slidev:version", "52.1.0")],
    links: [],
  )
}

fn property(property: String, content: String) -> Meta {
  Meta(name: None, property: Some(property), content: Some(content))
}

pub fn deck_is_embedded_as_player_test() {
  let result = decode(deck(), [])

  assert result
    == Ok(Slide(title:, player: url <> "?embedded=true", width: 16, height: 9))
}

pub fn embedded_query_is_appended_to_existing_query_test() {
  let url = url <> "?clicks=2"

  let assert Ok(Slide(player:, ..)) =
    json.parse(api.encode_page(deck(), []), api.decoder(url, host))

  assert player == url <> "&embedded=true"
}

pub fn deck_refusing_x_frame_options_is_linked_test() {
  let headers = [#("x-frame-options", "SAMEORIGIN")]

  let result = decode(deck(), headers)

  assert result == Ok(Link(url:, title:, host:))
}

pub fn deck_refusing_frame_ancestors_is_linked_test() {
  let headers = [#("content-security-policy", "frame-ancestors 'self'")]

  let result = decode(deck(), headers)

  assert result == Ok(Link(url:, title:, host:))
}

pub fn csp_without_frame_ancestors_does_not_refuse_embedding_test() {
  let headers = [#("content-security-policy", "default-src 'self'")]

  let result = decode(deck(), headers)

  assert result
    == Ok(Slide(title:, player: url <> "?embedded=true", width: 16, height: 9))
}

pub fn page_without_slidev_version_is_rejected_test() {
  let head = Head(..deck(), metas: [])

  let result = decode(head, [])

  assert result.is_error(result)
}

pub fn slidev_suffix_is_removed_from_title_test() {
  let head = Head(..deck(), titles: [title <> " - Slidev"])

  let assert Ok(Slide(title:, ..)) = decode(head, [])

  assert title == "Astro is the new WordPress"
}

pub fn og_title_takes_precedence_over_title_test() {
  let head = Head(..deck(), metas: [property("og:title", "OG"), ..deck().metas])

  let assert Ok(Slide(title:, ..)) = decode(head, [])

  assert title == "OG"
}

pub fn html_entities_in_title_are_decoded_test() {
  let head = Head(..deck(), titles: ["A &amp; B"])

  let assert Ok(Slide(title:, ..)) = decode(head, [])

  assert title == "A & B"
}

pub fn untitled_deck_falls_back_to_host_test() {
  let head = Head(..deck(), titles: [])

  let assert Ok(Slide(title:, ..)) = decode(head, [])

  assert title == host
}

pub fn slide_number_is_dropped_to_fetch_deck_root_test() {
  let deck = api.deck(url)

  assert deck == "https://talks.mk.gg/2026/vuefes-japan/"
}

pub fn deck_root_is_fetched_as_is_test() {
  let deck = api.deck("https://talks.mk.gg/2026/vuefes-japan/")

  assert deck == "https://talks.mk.gg/2026/vuefes-japan/"
}

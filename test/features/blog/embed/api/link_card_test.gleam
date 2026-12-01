import features/blog/embed/api/link_card as api
import features/blog/embed/components/link_card.{type LinkCard, LinkCard}
import gleam/json
import gleam/option.{None, Some}
import platform/cloudflare/html_head.{type Head, type Meta, Head, Link, Meta}

const url = "https://www.example.com/posts/1"

fn decode(head: Head) -> Result(LinkCard, json.DecodeError) {
  json.parse(api.encode_head(head), api.decoder(url))
}

fn empty() -> Head {
  Head(base: None, titles: [], metas: [], links: [])
}

fn property(property: String, content: String) -> Meta {
  Meta(name: None, property: Some(property), content: Some(content))
}

pub fn og_title_takes_precedence_over_title_test() {
  let head =
    Head(..empty(), titles: ["Title"], metas: [property("og:title", "OG")])

  let assert Ok(LinkCard(title:, ..)) = decode(head)

  assert title == "OG"
}

pub fn first_title_is_used_without_og_title_test() {
  let head = Head(..empty(), titles: ["Title", "Other"])

  let assert Ok(LinkCard(title:, ..)) = decode(head)

  assert title == "Title"
}

pub fn title_is_trimmed_test() {
  let head = Head(..empty(), titles: ["\n  Title\n"])

  let assert Ok(LinkCard(title:, ..)) = decode(head)

  assert title == "Title"
}

pub fn untitled_page_falls_back_to_url_test() {
  let head = empty()

  let assert Ok(LinkCard(title:, ..)) = decode(head)

  assert title == url
}

pub fn empty_og_title_is_ignored_test() {
  let head =
    Head(..empty(), titles: ["Title"], metas: [property("og:title", "")])

  let assert Ok(LinkCard(title:, ..)) = decode(head)

  assert title == "Title"
}

pub fn description_is_read_from_meta_name_test() {
  let head =
    Head(..empty(), metas: [
      Meta(name: Some("description"), property: None, content: Some("Text")),
    ])

  let assert Ok(LinkCard(description:, ..)) = decode(head)

  assert description == Some("Text")
}

pub fn html_entities_are_decoded_test() {
  let head = Head(..empty(), metas: [property("og:title", "A &amp; B")])

  let assert Ok(LinkCard(title:, ..)) = decode(head)

  assert title == "A & B"
}

pub fn relative_image_is_resolved_against_page_url_test() {
  let head = Head(..empty(), metas: [property("og:image", "/ogp.png")])

  let assert Ok(LinkCard(image:, ..)) = decode(head)

  assert image == Some("https://www.example.com/ogp.png")
}

pub fn image_is_resolved_against_base_element_test() {
  let head =
    Head(..empty(), base: Some("/assets/"), metas: [
      property("og:image", "ogp.png"),
    ])

  let assert Ok(LinkCard(image:, ..)) = decode(head)

  assert image == Some("https://www.example.com/assets/ogp.png")
}

pub fn shortcut_icon_is_used_as_icon_test() {
  let head =
    Head(..empty(), links: [
      Link(rel: Some("Shortcut Icon"), href: Some("/favicon.ico")),
    ])

  let assert Ok(LinkCard(icon:, ..)) = decode(head)

  assert icon == Some("https://www.example.com/favicon.ico")
}

pub fn stylesheet_link_is_not_icon_test() {
  let head =
    Head(..empty(), links: [
      Link(rel: Some("stylesheet"), href: Some("/style.css")),
    ])

  let assert Ok(LinkCard(icon:, ..)) = decode(head)

  assert icon == None
}

pub fn meta_property_is_case_insensitive_test() {
  let head = Head(..empty(), metas: [property("OG:Title", "OG")])

  let assert Ok(LinkCard(title:, ..)) = decode(head)

  assert title == "OG"
}

pub fn site_name_falls_back_to_host_test() {
  let head = empty()

  let assert Ok(LinkCard(site:, ..)) = decode(head)

  assert site == "www.example.com"
}

import features/blog/post.{type Post, Event, Post}
import gleam/json
import gleam/option.{None, Some}
import gleam/result
import gleam/time/calendar.{
  type Date, Date, December, February, January, March, November,
}

fn new_post(slug: String, published_at: Date) -> Post {
  Post(
    slug:,
    title: slug,
    emoji: "🧶",
    description: None,
    published_at:,
    updated_at: None,
    event: None,
  )
}

pub fn decoder_test() {
  let body =
    json.object([
      #("slug", json.string("a")),
      #("title", json.string("A")),
      #("emoji", json.string("🛫")),
      #("description", json.string("B")),
      #("publishedAt", json.string("2025-11-15")),
      #("updatedAt", json.string("2025-12-07")),
      #(
        "event",
        json.object([
          #("name", json.string("C")),
          #("url", json.string("https://example.com")),
        ]),
      ),
    ])
    |> json.to_string

  let result = json.parse(body, post.decoder())

  assert result
    == Ok(Post(
      slug: "a",
      title: "A",
      emoji: "🛫",
      description: Some("B"),
      published_at: Date(2025, November, 15),
      updated_at: Some(Date(2025, December, 7)),
      event: Some(Event(name: "C", url: "https://example.com")),
    ))
}

pub fn decoder_defaults_test() {
  let body =
    json.object([
      #("slug", json.string("a")),
      #("title", json.string("a")),
      #("publishedAt", json.string("2025-11-15")),
    ])
    |> json.to_string

  let result = json.parse(body, post.decoder())

  assert result == Ok(new_post("a", Date(2025, November, 15)))
}

pub fn image_url_test() {
  assert post.image_url("a", "./b.webp") == "/blog/a/b.webp"
  assert post.image_url("a", "https://example.com/b.webp")
    == "https://example.com/b.webp"
}

pub fn decoder_rejects_invalid_date_test() {
  let body =
    json.object([
      #("slug", json.string("a")),
      #("title", json.string("a")),
      #("publishedAt", json.string("2025-02-30")),
    ])
    |> json.to_string

  let decoded = json.parse(body, post.decoder())

  assert result.is_error(decoded)
}

pub fn group_by_year_test() {
  let posts = [
    new_post("c", Date(2026, January, 1)),
    new_post("b", Date(2025, December, 31)),
    new_post("a", Date(2025, January, 1)),
  ]

  let groups = post.group_by_year(posts)

  assert groups
    == [
      #(2026, [new_post("c", Date(2026, January, 1))]),
      #(2025, [
        new_post("b", Date(2025, December, 31)),
        new_post("a", Date(2025, January, 1)),
      ]),
    ]
}

pub fn recent_test() {
  let posts = [
    new_post("c", Date(2026, November, 3)),
    new_post("b", Date(2025, November, 17)),
    new_post("a", Date(2025, November, 16)),
  ]

  let recent = post.recent(posts, at: Date(2026, November, 17))

  assert recent
    == [
      new_post("c", Date(2026, November, 3)),
      new_post("b", Date(2025, November, 17)),
    ]
}

pub fn recent_leap_day_test() {
  let posts = [
    new_post("b", Date(2027, March, 1)),
    new_post("a", Date(2027, February, 28)),
  ]

  let recent = post.recent(posts, at: Date(2028, February, 29))

  assert recent == [new_post("b", Date(2027, March, 1))]
}

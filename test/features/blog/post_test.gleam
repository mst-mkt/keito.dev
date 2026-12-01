import features/blog/post.{type Post, Event, Post}
import gleam/json
import gleam/list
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

pub fn decoder_reads_index_entry_test() {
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

pub fn decoder_fills_optional_fields_test() {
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

pub fn relative_image_is_served_from_post_test() {
  let src = "./images/b.webp"

  let url = post.image_url("a", src)

  assert url == "/blog/a/images/b.webp"
}

pub fn absolute_image_is_kept_test() {
  let src = "https://example.com/b.webp"

  let url = post.image_url("a", src)

  assert url == src
}

pub fn last_updated_falls_back_to_published_date_test() {
  let entry = new_post("a", Date(2025, January, 1))

  let updated = post.last_updated(entry)

  assert updated == Date(2025, January, 1)
}

pub fn last_updated_prefers_updated_date_test() {
  let entry =
    Post(
      ..new_post("a", Date(2025, January, 1)),
      updated_at: Some(Date(2025, March, 1)),
    )

  let updated = post.last_updated(entry)

  assert updated == Date(2025, March, 1)
}

pub fn posts_are_grouped_by_year_in_order_test() {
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

pub fn recent_posts_are_within_one_year_test() {
  let posts = [
    new_post("c", Date(2026, November, 3)),
    new_post("b", Date(2025, November, 17)),
    new_post("a", Date(2025, November, 16)),
  ]

  let recent = post.recent(posts, at: Date(2026, November, 17))

  assert list.map(recent, fn(entry) { entry.slug }) == ["c", "b"]
}

pub fn one_year_before_leap_day_is_end_of_february_test() {
  let posts = [
    new_post("b", Date(2027, March, 1)),
    new_post("a", Date(2027, February, 28)),
  ]

  let recent = post.recent(posts, at: Date(2028, February, 29))

  assert list.map(recent, fn(entry) { entry.slug }) == ["b"]
}

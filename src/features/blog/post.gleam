import gleam/dynamic/decode.{type Decoder}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/order
import gleam/time/calendar.{type Date, Date}
import gleam/time/duration.{type Duration}
import gleam/uri
import lib/date

pub type Post {
  Post(
    slug: String,
    title: String,
    emoji: String,
    description: Option(String),
    published_at: Date,
    updated_at: Option(Date),
    event: Option(Event),
  )
}

pub type Event {
  Event(name: String, url: String)
}

pub const list_path = "/blog"

pub const feed_path = "/blog/atom.xml"

pub fn page_path(slug: String) -> String {
  list_path <> "/" <> slug
}

pub fn og_image_path(slug: String) -> String {
  page_path(slug) <> "/og.png"
}

pub fn image_url(slug: String, src: String) -> String {
  case src {
    "./" <> path -> page_path(slug) <> "/" <> path
    _ -> src
  }
}

pub fn decoder() -> Decoder(Post) {
  use slug <- decode.field("slug", decode.string)
  use title <- decode.field("title", decode.string)
  use emoji <- decode.optional_field("emoji", "🧶", decode.string)
  use description <- decode.optional_field(
    "description",
    None,
    decode.map(decode.string, Some),
  )
  use published_at <- decode.field("publishedAt", date_decoder())
  use updated_at <- decode.optional_field(
    "updatedAt",
    None,
    decode.map(date_decoder(), Some),
  )
  use event <- decode.optional_field(
    "event",
    None,
    decode.map(event_decoder(), Some),
  )

  decode.success(Post(
    slug:,
    title:,
    emoji:,
    description:,
    published_at:,
    updated_at:,
    event:,
  ))
}

fn date_decoder() -> Decoder(Date) {
  use text <- decode.then(decode.string)

  case date.parse(text) {
    Ok(parsed) -> decode.success(parsed)
    Error(Nil) -> decode.failure(Date(1970, calendar.January, 1), "Date")
  }
}

fn event_decoder() -> Decoder(Event) {
  use name <- decode.field("name", decode.string)
  use url <- decode.field("url", decode.string)

  decode.success(Event(name:, url:))
}

pub fn utc_offset() -> Duration {
  duration.hours(9)
}

pub fn last_updated(entry: Post) -> Date {
  option.unwrap(entry.updated_at, entry.published_at)
}

pub fn recent(posts: List(Post), at today: Date) -> List(Post) {
  let one_year_ago = Date(..today, year: today.year - 1)

  list.filter(posts, fn(entry) {
    calendar.naive_date_compare(entry.published_at, one_year_ago) != order.Lt
  })
}

pub type EmojiFormat {
  Svg
  Png(size: Int)
}

pub fn emoji_url(emoji: String, format: EmojiFormat) -> String {
  let path = case format {
    Svg -> "/svg"
    Png(size:) -> "/png?size=" <> int.to_string(size)
  }

  "https://serenity.keito.dev/" <> uri.percent_encode(emoji) <> path
}

pub fn group_by_year(posts: List(Post)) -> List(#(Int, List(Post))) {
  list.chunk(posts, fn(entry) { entry.published_at.year })
  |> list.filter_map(fn(posts) {
    case posts {
      [first, ..] -> Ok(#(first.published_at.year, posts))
      [] -> Error(Nil)
    }
  })
}

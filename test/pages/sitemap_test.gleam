import features/blog/post.{Post}
import gleam/option.{None, Some}
import gleam/time/calendar.{Date, December, January, November}
import pages/sitemap

pub fn xml_test() {
  let posts = [
    Post(
      slug: "b",
      title: "B",
      emoji: "🧶",
      description: None,
      published_at: Date(2025, November, 15),
      updated_at: Some(Date(2025, December, 7)),
      event: None,
    ),
    Post(
      slug: "a",
      title: "A",
      emoji: "🧶",
      description: None,
      published_at: Date(2025, January, 1),
      updated_at: None,
      event: None,
    ),
  ]

  let xml = sitemap.xml(posts)

  assert xml
    == "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n"
    <> "<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">"
    <> "<url><loc>https://keito.dev/</loc></url>"
    <> "<url><loc>https://keito.dev/blog</loc></url>"
    <> "<url><loc>https://keito.dev/links</loc></url>"
    <> "<url><loc>https://keito.dev/a6920af8-2f39-417b-b112-ced60f6d4ba7</loc></url>"
    <> "<url><loc>https://keito.dev/blog/b</loc><lastmod>2025-12-07</lastmod></url>"
    <> "<url><loc>https://keito.dev/blog/a</loc><lastmod>2025-01-01</lastmod></url>"
    <> "</urlset>"
}

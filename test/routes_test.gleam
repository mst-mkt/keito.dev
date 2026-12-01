import gleam/list
import gleam/uri
import routes.{
  A6920af82f39417bB112Ced60f6d4ba7, AdminLinksIdDelete, AdminLinksIdEdit,
  AdminLinksNew, Blog, BlogAtomXml, BlogSlug, BlogSlugImage, BlogSlugMd,
  BlogSlugOgPng, Index, LId, Links, LinksId, LinksIdWallet, RobotsTxt,
  SitemapXml, Uuid, UuidSource, UuidTxt, WellKnownUuid, Yarn,
}

fn parse(path: String) -> Result(routes.Route, Nil) {
  routes.parse(uri.path_segments(path))
}

pub fn every_generated_path_leads_back_to_its_route_test() {
  let all = [
    Index,
    Blog,
    BlogAtomXml,
    BlogSlug("a"),
    BlogSlugMd("a"),
    BlogSlugOgPng("a"),
    BlogSlugImage("a", "images/b.webp"),
    Links,
    LinksId("github"),
    LinksIdWallet("github"),
    LId("github"),
    AdminLinksNew,
    AdminLinksIdEdit("github"),
    AdminLinksIdDelete("github"),
    Uuid,
    A6920af82f39417bB112Ced60f6d4ba7,
    UuidSource,
    UuidTxt,
    WellKnownUuid,
    Yarn,
    RobotsTxt,
    SitemapXml,
  ]

  let parsed = list.map(all, fn(route) { parse(routes.to_path(route)) })

  assert parsed == list.map(all, Ok)
}

pub fn md_suffix_serves_post_source_test() {
  let path = "/blog/a.md"

  let route = parse(path)

  assert route == Ok(BlogSlugMd("a"))
}

pub fn unknown_path_matches_no_route_test() {
  let path = "/links/github/unknown"

  let route = parse(path)

  assert route == Error(Nil)
}

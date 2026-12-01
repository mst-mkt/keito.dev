import gleam/string
import site

pub type Route {
  // index
  Index

  // blog
  Blog
  BlogAtomXml
  BlogSlug(slug: String)
  BlogSlugMd(slug: String)
  BlogSlugOgPng(slug: String)
  BlogSlugImage(slug: String, image: String)

  // links
  Links
  LinksId(id: String)
  LinksIdWallet(id: String)
  LId(id: String)
  AdminLinksNew
  AdminLinksIdEdit(id: String)
  AdminLinksIdDelete(id: String)

  // uuid
  Uuid
  A6920af82f39417bB112Ced60f6d4ba7
  UuidSource
  UuidTxt
  WellKnownUuid

  // emoji
  Yarn

  // others
  RobotsTxt
  SitemapXml
}

pub fn to_path(route: Route) -> String {
  case route {
    Index -> "/"

    Blog -> "/blog"
    BlogAtomXml -> "/blog/atom.xml"
    BlogSlug(slug) -> "/blog/" <> slug
    BlogSlugMd(slug) -> "/blog/" <> slug <> ".md"
    BlogSlugOgPng(slug) -> "/blog/" <> slug <> "/og.png"
    BlogSlugImage(slug, image) -> "/blog/" <> slug <> "/" <> image

    Links -> "/links"
    LinksId(id) -> "/links/" <> id
    LinksIdWallet(id) -> "/links/" <> id <> "/wallet"
    LId(id) -> "/l/" <> id
    AdminLinksNew -> "/_/links/new"
    AdminLinksIdEdit(id) -> "/_/links/" <> id <> "/edit"
    AdminLinksIdDelete(id) -> "/_/links/" <> id <> "/delete"

    Uuid -> "/uuid"
    A6920af82f39417bB112Ced60f6d4ba7 -> "/a6920af8-2f39-417b-b112-ced60f6d4ba7"
    UuidSource -> "/uuid/source"
    UuidTxt -> "/uuid.txt"
    WellKnownUuid -> "/.well-known/uuid"

    Yarn -> "/yarn"

    RobotsTxt -> "/robots.txt"
    SitemapXml -> "/sitemap.xml"
  }
}

pub fn to_url(route: Route) -> String {
  site.origin <> to_path(route)
}

pub fn parse(segments: List(String)) -> Result(Route, Nil) {
  case segments {
    [] -> Ok(Index)

    ["blog"] -> Ok(Blog)
    ["blog", "atom.xml"] -> Ok(BlogAtomXml)
    ["blog", slug] ->
      case string.ends_with(slug, ".md") {
        True -> Ok(BlogSlugMd(string.drop_end(slug, 3)))
        False -> Ok(BlogSlug(slug))
      }
    ["blog", slug, "og.png"] -> Ok(BlogSlugOgPng(slug))
    ["blog", slug, ..image] -> Ok(BlogSlugImage(slug, string.join(image, "/")))

    ["links"] -> Ok(Links)
    ["links", id] -> Ok(LinksId(id))
    ["links", id, "wallet"] -> Ok(LinksIdWallet(id))
    ["l", id] -> Ok(LId(id))
    ["_", "links", "new"] -> Ok(AdminLinksNew)
    ["_", "links", id, "edit"] -> Ok(AdminLinksIdEdit(id))
    ["_", "links", id, "delete"] -> Ok(AdminLinksIdDelete(id))

    ["uuid"] -> Ok(Uuid)
    ["a6920af8-2f39-417b-b112-ced60f6d4ba7"] ->
      Ok(A6920af82f39417bB112Ced60f6d4ba7)
    ["uuid", "source"] -> Ok(UuidSource)
    ["uuid.txt"] -> Ok(UuidTxt)
    [".well-known", "uuid"] -> Ok(WellKnownUuid)

    ["yarn"] -> Ok(Yarn)

    ["robots.txt"] -> Ok(RobotsTxt)
    ["sitemap.xml"] -> Ok(SitemapXml)

    _ -> Error(Nil)
  }
}

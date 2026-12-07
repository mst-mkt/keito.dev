import features/blog/embed/api/hex_package as api
import features/blog/embed/components/package.{Hex, Package}
import gleam/json
import gleam/option.{None, Some}

const url = "https://hex.pm/packages/budoux"

const description =
  "Gleam port of BudouX, a standalone, small, and language-neutral phrase segmenter that provides beautiful and legible line breaks"

pub fn decoder_reads_package_with_weekly_downloads_test() {
  let body =
    json.object([
      #("name", json.string("budoux")),
      #("latest_version", json.string("1.0.0")),
      #("latest_stable_version", json.string("1.0.0")),
      #("meta", json.object([#("description", json.string(description))])),
      #(
        "downloads",
        json.object([
          #("all", json.int(133)),
          #("day", json.int(1)),
          #("recent", json.int(133)),
          #("week", json.int(26)),
        ]),
      ),
    ])
    |> json.to_string

  let result = json.parse(body, api.decoder(url))

  assert result
    == Ok(Package(
      registry: Hex,
      url:,
      name: "budoux",
      version: "1.0.0",
      description: Some(description),
      downloads: 26,
    ))
}

pub fn stable_version_is_preferred_over_prerelease_test() {
  let body =
    json.object([
      #("name", json.string("budoux")),
      #("latest_version", json.string("2.0.0-rc.1")),
      #("latest_stable_version", json.string("1.0.0")),
    ])
    |> json.to_string

  let assert Ok(Package(version:, ..)) = json.parse(body, api.decoder(url))

  assert version == "1.0.0"
}

pub fn prerelease_only_package_uses_latest_version_test() {
  let body =
    json.object([
      #("name", json.string("budoux")),
      #("latest_version", json.string("0.1.0-rc.1")),
      #("latest_stable_version", json.null()),
    ])
    |> json.to_string

  let assert Ok(Package(version:, ..)) = json.parse(body, api.decoder(url))

  assert version == "0.1.0-rc.1"
}

pub fn package_without_description_has_none_test() {
  let body =
    json.object([
      #("name", json.string("budoux")),
      #("latest_version", json.string("1.0.0")),
      #("meta", json.object([#("description", json.null())])),
    ])
    |> json.to_string

  let assert Ok(Package(description:, ..)) = json.parse(body, api.decoder(url))

  assert description == None
}

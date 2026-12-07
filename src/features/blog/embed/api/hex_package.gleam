import features/blog/embed/api/cache
import features/blog/embed/api/remote
import features/blog/embed/components/package.{type Package, Hex, Package}
import gleam/dynamic/decode.{type Decoder}
import gleam/http/request.{type Request}
import gleam/javascript/promise.{type Promise}
import gleam/option.{None}
import server/context.{type Context}

pub fn fetch(
  context: Context,
  url: String,
  name: String,
) -> Promise(Result(Package, Nil)) {
  use body <- promise.map(
    cache.get(context, "hex_package:" <> name, fn() {
      remote.send(api(name), remote.read_text)
    }),
  )

  cache.parse(body, decoder(url))
}

fn api(name: String) -> Request(String) {
  request.new()
  |> request.set_host("hex.pm")
  |> request.set_path("/api/packages/" <> name)
  |> request.set_header("user-agent", "mst-mkt/keito.dev")
}

@internal
pub fn decoder(url: String) -> Decoder(Package) {
  use name <- decode.field("name", decode.string)
  use latest <- decode.field("latest_version", decode.string)
  use stable <- decode.optional_field(
    "latest_stable_version",
    None,
    decode.optional(decode.string),
  )
  use description <- decode.optional_field(
    "meta",
    None,
    decode.optional_field(
      "description",
      None,
      decode.optional(decode.string),
      decode.success,
    ),
  )
  use downloads <- decode.optional_field(
    "downloads",
    0,
    decode.optional_field("week", 0, decode.int, decode.success),
  )

  decode.success(Package(
    registry: Hex,
    url:,
    name:,
    version: option.unwrap(stable, latest),
    description:,
    downloads:,
  ))
}

import gleam/dynamic/decode
import gleam/javascript/promise.{type Promise}
import gleam/result

@external(javascript, "./web_share.ffi.ts", "isSupported")
pub fn is_supported() -> Bool

pub fn share(
  title title: String,
  url url: String,
) -> Promise(Result(Nil, String)) {
  do_share(title, url)
  |> promise.map(Ok)
  |> promise.rescue(fn(error) {
    decode.run(error, decode.at(["name"], decode.string))
    |> result.unwrap("")
    |> Error
  })
}

@external(javascript, "./web_share.ffi.ts", "share")
fn do_share(title: String, url: String) -> Promise(Nil)

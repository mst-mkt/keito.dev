import gleam/javascript/promise.{type Promise}

pub type Reader

pub fn reader() -> Result(Reader, Nil) {
  case is_supported() {
    True -> Ok(new_reader())
    False -> Error(Nil)
  }
}

pub fn write_url(reader: Reader, url: String) -> Promise(Nil) {
  write(reader, "url", url)
}

@external(javascript, "./ndef.ffi.ts", "write")
fn write(reader: Reader, record_type: String, data: String) -> Promise(Nil)

@external(javascript, "./ndef.ffi.ts", "isSupported")
fn is_supported() -> Bool

@external(javascript, "./ndef.ffi.ts", "newReader")
fn new_reader() -> Reader

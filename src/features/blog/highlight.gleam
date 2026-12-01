import gleam/dict
import gleam/dynamic.{type Dynamic}
import gleam/dynamic/decode.{type Decoder}
import gleam/javascript/promise.{type Promise}
import gleam/list
import gleam/result
import gleam/string
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

@external(javascript, "./highlight.ffi.ts", "highlight")
fn tokens(code: String, lang: String) -> Promise(Dynamic)

const properties = [
  #("color", "color"),
  #("--shiki-light-font-style", "font-style"),
  #("--shiki-light-font-weight", "font-weight"),
  #("--shiki-light-text-decoration", "text-decoration"),
]

pub type Token {
  Token(content: String, styles: List(#(String, String)))
}

pub fn highlight(code: String, lang: String) -> Promise(List(List(Token))) {
  tokens(code, lang)
  |> promise.map(fn(tokens) {
    decode.run(tokens, decoder())
    |> result.lazy_unwrap(fn() { plain(code) })
  })
  |> promise.rescue(fn(_) { plain(code) })
}

pub fn plain(code: String) -> List(List(Token)) {
  string.split(code, "\n") |> list.map(fn(line) { [Token(line, [])] })
}

pub fn view(lines: List(List(Token))) -> List(Element(msg)) {
  lines
  |> list.map(
    list.map(_, fn(token) {
      case token.styles {
        [] -> html.text(token.content)
        styles ->
          html.span([attribute.styles(styles)], [html.text(token.content)])
      }
    }),
  )
  |> list.intersperse([html.text("\n")])
  |> list.flatten
}

@internal
pub fn decoder() -> Decoder(List(List(Token))) {
  let token = {
    use content <- decode.field("content", decode.string)
    use style <- decode.field(
      "htmlStyle",
      decode.dict(decode.string, decode.string),
    )
    let styles =
      list.filter_map(properties, fn(property) {
        dict.get(style, property.0)
        |> result.map(fn(value) { #(property.1, value) })
      })

    decode.success(Token(content:, styles:))
  }

  decode.list(decode.list(token))
}

import gleam/http/response.{type Response}
import gleam/json
import hinoto/body.{
  type Body, type JsTypedArray, EmptyBody, StringBody, TypedArrayBody,
}
import lustre/element.{type Element}

pub type Content {
  Html(Element(Nil))
  Markdown(String)
  Text(String)
  Json(json.Json)
  Xml(String)
  Atom(String)
  Png(JsTypedArray)
}

pub fn content(status: Int, content: Content) -> Response(Body) {
  let #(content_type, body) = case content {
    Html(document) -> #(
      "text/html; charset=utf-8",
      StringBody(element.to_document_string(document)),
    )
    Markdown(markdown) -> #(
      "text/markdown; charset=utf-8",
      StringBody(markdown),
    )
    Text(text) -> #("text/plain; charset=utf-8", StringBody(text))
    Json(value) -> #(
      "application/json; charset=utf-8",
      StringBody(json.to_string(value)),
    )
    Xml(xml) -> #("application/xml; charset=utf-8", StringBody(xml))
    Atom(atom) -> #("application/atom+xml; charset=utf-8", StringBody(atom))
    Png(png) -> #("image/png", TypedArrayBody(png))
  }

  response.new(status)
  |> response.set_header("content-type", content_type)
  |> response.set_body(body)
}

pub fn redirect(status: Int, to location: String) -> Response(Body) {
  response.new(status)
  |> response.set_header("location", location)
  |> response.set_body(EmptyBody)
}

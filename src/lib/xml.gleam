import gleam/list
import gleam/string

pub opaque type Node {
  Element(
    name: String,
    attributes: List(#(String, String)),
    children: List(Node),
  )
  Text(String)
}

pub fn element(
  name: String,
  attributes: List(#(String, String)),
  children: List(Node),
) -> Node {
  Element(name:, attributes:, children:)
}

pub fn text(content: String) -> Node {
  Text(content)
}

pub fn text_element(name: String, content: String) -> Node {
  Element(name:, attributes: [], children: [Text(content)])
}

pub fn document(root: Node) -> String {
  "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n" <> to_string(root)
}

pub fn to_string(node: Node) -> String {
  case node {
    Text(content) -> escape(content)
    Element(name:, attributes:, children: []) ->
      "<" <> name <> attributes_to_string(attributes) <> "/>"
    Element(name:, attributes:, children:) ->
      "<"
      <> name
      <> attributes_to_string(attributes)
      <> ">"
      <> string.concat(list.map(children, to_string))
      <> "</"
      <> name
      <> ">"
  }
}

fn attributes_to_string(attributes: List(#(String, String))) -> String {
  attributes
  |> list.map(fn(attribute) {
    " " <> attribute.0 <> "=\"" <> escape(attribute.1) <> "\""
  })
  |> string.concat
}

fn escape(content: String) -> String {
  content
  |> string.replace("&", "&amp;")
  |> string.replace("<", "&lt;")
  |> string.replace(">", "&gt;")
  |> string.replace("\"", "&quot;")
  |> string.replace("'", "&apos;")
}

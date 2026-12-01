import lib/xml

pub fn text_is_escaped_test() {
  let node = xml.text_element("title", "<A & 'B'>")

  let rendered = xml.to_string(node)

  assert rendered == "<title>&lt;A &amp; &apos;B&apos;&gt;</title>"
}

pub fn attribute_value_is_escaped_test() {
  let node = xml.element("link", [#("href", "/a?b=1&c=\"2\"")], [])

  let rendered = xml.to_string(node)

  assert rendered == "<link href=\"/a?b=1&amp;c=&quot;2&quot;\"/>"
}

pub fn element_without_children_is_self_closing_test() {
  let node = xml.element("br", [], [])

  let rendered = xml.to_string(node)

  assert rendered == "<br/>"
}

pub fn document_starts_with_xml_declaration_test() {
  let root = xml.element("feed", [], [xml.text("a")])

  let rendered = xml.document(root)

  assert rendered
    == "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n<feed>a</feed>"
}

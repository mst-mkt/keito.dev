import lib/markdown

pub fn link_text_cannot_break_link_syntax_test() {
  let text = "a [b] \\c"

  let link = markdown.link(text, "https://example.com/")

  assert link == "[a \\[b\\] \\\\c](https://example.com/)"
}

pub fn document_separates_blocks_with_blank_line_test() {
  let blocks = ["# Title", markdown.list(["a", "b"])]

  let document = markdown.document(blocks)

  assert document == "# Title\n\n- a\n- b\n"
}

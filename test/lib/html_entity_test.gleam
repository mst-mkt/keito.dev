import lib/html_entity

pub fn named_references_are_decoded_test() {
  let text = "&lt;Tips &amp; Tricks&gt;"

  let result = html_entity.decode(text)

  assert result == "<Tips & Tricks>"
}

pub fn decimal_references_are_decoded_test() {
  let text = "a&#8212;b"

  let result = html_entity.decode(text)

  assert result == "a—b"
}

pub fn hex_references_are_decoded_test() {
  let text = "a&#x2014;b"

  let result = html_entity.decode(text)

  assert result == "a—b"
}

pub fn references_are_decoded_only_once_test() {
  let text = "&amp;lt;"

  let result = html_entity.decode(text)

  assert result == "&lt;"
}

pub fn unknown_reference_is_kept_test() {
  let text = "&copy; 2026"

  let result = html_entity.decode(text)

  assert result == "&copy; 2026"
}

pub fn unterminated_reference_is_kept_test() {
  let text = "AT&T & co"

  let result = html_entity.decode(text)

  assert result == "AT&T & co"
}

pub fn signed_numeric_reference_is_kept_test() {
  let text = "&#+65; &#x-41;"

  let result = html_entity.decode(text)

  assert result == "&#+65; &#x-41;"
}

pub fn surrogate_codepoint_is_kept_test() {
  let text = "&#xD800;"

  let result = html_entity.decode(text)

  assert result == "&#xD800;"
}

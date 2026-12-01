import features/links/link.{Draft, Errors, Link}
import gleam/option.{None, Some}
import gleam/string

pub fn id_is_trimmed_and_lowercased_test() {
  let input = "  My-Link_v1.2 "

  let result = link.parse_id(input)

  assert result == Ok("my-link_v1.2")
}

pub fn blank_id_is_rejected_test() {
  let input = "   "

  let result = link.parse_id(input)

  assert result == Error("ID is required.")
}

pub fn id_with_unsafe_characters_is_rejected_test() {
  let input = "my link"

  let result = link.parse_id(input)

  assert result
    == Error("ID can only contain a-z, 0-9, \"-\", \"_\", and \".\".")
}

pub fn reserved_id_is_rejected_test() {
  let input = "new"

  let result = link.parse_id(input)

  assert result == Error("\"new\" is a reserved ID.")
}

pub fn non_http_url_is_rejected_test() {
  let input = "javascript:alert(1)"

  let result = link.parse_url(input)

  assert result == Error("URL must be an absolute http(s) URL.")
}

pub fn url_without_scheme_is_rejected_test() {
  let input = "example.com/path"

  let result = link.parse_url(input)

  assert result == Error("URL must be an absolute http(s) URL.")
}

pub fn url_is_trimmed_and_percent_encoded_test() {
  let input = " https://example.com/a b/日本 "

  let result = link.parse_url(input)

  assert result == Ok("https://example.com/a%20b/%E6%97%A5%E6%9C%AC")
}

fn url_of_length(bytes: Int) -> String {
  let prefix = "https://example.com/"

  prefix <> string.repeat("a", bytes - string.byte_size(prefix))
}

pub fn url_up_to_600_bytes_is_accepted_test() {
  let input = url_of_length(600)

  let result = link.parse_url(input)

  assert result == Ok(input)
}

pub fn url_over_600_bytes_is_rejected_test() {
  let input = url_of_length(601)

  let result = link.parse_url(input)

  assert result == Error("URL is too long.")
}

pub fn blank_name_defaults_to_id_test() {
  let draft = Draft(id: "github", name: " ", url: "https://github.com")

  let result = link.parse(draft)

  assert result
    == Ok(Link(id: "github", name: "github", url: "https://github.com"))
}

pub fn name_over_80_characters_is_rejected_test() {
  let draft =
    Draft(id: "a", name: string.repeat("あ", 81), url: "https://example.com")

  let result = link.parse(draft)

  assert result
    == Error(Errors(..link.no_errors, name: Some("Name is too long.")))
}

pub fn all_field_errors_are_reported_together_test() {
  let draft = Draft(id: "", name: "", url: "")

  let result = link.parse(draft)

  assert result
    == Error(Errors(
      id: Some("ID is required."),
      name: None,
      url: Some("URL must be an absolute http(s) URL."),
    ))
}

pub fn display_url_drops_scheme_and_trailing_slash_test() {
  let url = "https://example.com/path/"

  let result = link.display_url(url)

  assert result == "example.com/path"
}

pub fn display_url_is_percent_decoded_test() {
  let url = "https://example.com/%E6%97%A5%E6%9C%AC"

  let result = link.display_url(url)

  assert result == "example.com/日本"
}

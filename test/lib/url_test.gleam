import lib/url

pub fn relative_url_is_resolved_against_base_test() {
  let result = url.resolve("../c", against: "https://example.com/a/b")

  assert result == Ok("https://example.com/c")
}

pub fn relative_base_is_rejected_test() {
  let result = url.resolve("../c", against: "/a/b")

  assert result == Error(Nil)
}

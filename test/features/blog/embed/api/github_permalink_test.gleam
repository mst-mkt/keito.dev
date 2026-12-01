import features/blog/embed/api/github_permalink as api
import features/blog/embed/components/github_permalink.{Range, WholeFile}

pub fn range_includes_preceding_lines_for_highlighting_test() {
  let text = "a\nb\nc\nd\n"

  let result = api.select(text, Range(2, 3))

  assert result == Ok(#("a\nb\nc", 1))
}

pub fn range_beyond_end_of_file_is_rejected_test() {
  let text = "a\nb\n"

  let result = api.select(text, Range(3, 3))

  assert result == Error(Nil)
}

pub fn whole_file_drops_trailing_newline_test() {
  let text = "a\nb\n"

  let result = api.select(text, WholeFile)

  assert result == Ok(#("a\nb", 0))
}

pub fn extension_alias_maps_to_language_test() {
  let path = "lib/Foo.pm"

  let language = api.language(path)

  assert language == "perl"
}

pub fn file_without_extension_has_no_language_test() {
  let path = "v1.2/Makefile"

  let language = api.language(path)

  assert language == ""
}

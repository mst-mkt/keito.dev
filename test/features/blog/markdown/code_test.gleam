import features/blog/markdown/code

pub fn language_is_first_word_of_info_string_test() {
  let info = "ts title=\"index.ts\""

  let language = code.language(info)

  assert language == "ts"
}

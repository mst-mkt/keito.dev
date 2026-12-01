import features/blog/markdown/heading

pub fn slug_lowercases_and_drops_symbols_test() {
  let text = "Hello, World!"

  let slug = heading.slug(text)

  assert slug == "hello-world"
}

pub fn slug_keeps_non_ascii_letters_test() {
  let text = "Café"

  let slug = heading.slug(text)

  assert slug == "café"
}

import features/links/brand.{GitHub}

pub fn domain_is_recognized_test() {
  let url = "https://github.com/mst-mkt"

  let result = brand.from_url(url)

  assert result == Ok(GitHub)
}

pub fn subdomain_is_recognized_test() {
  let url = "https://gist.github.com/mst-mkt"

  let result = brand.from_url(url)

  assert result == Ok(GitHub)
}

pub fn host_is_case_insensitive_test() {
  let url = "https://GitHub.com/mst-mkt"

  let result = brand.from_url(url)

  assert result == Ok(GitHub)
}

pub fn domain_with_shared_suffix_is_not_recognized_test() {
  let url = "https://notgithub.com"

  let result = brand.from_url(url)

  assert result == Error(Nil)
}

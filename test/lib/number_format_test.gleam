import lib/number_format

pub fn number_below_thousand_is_unchanged_test() {
  let result = number_format.compact(999)

  assert result == "999"
}

pub fn thousands_use_k_suffix_test() {
  let result = number_format.compact(52_300)

  assert result == "52.3k"
}

pub fn millions_use_m_suffix_test() {
  let result = number_format.compact(1_234_567)

  assert result == "1.2M"
}

pub fn zero_tenth_is_omitted_test() {
  let result = number_format.compact(1000)

  assert result == "1k"
}

pub fn tenth_is_truncated_not_rounded_test() {
  let result = number_format.compact(999_999)

  assert result == "999.9k"
}

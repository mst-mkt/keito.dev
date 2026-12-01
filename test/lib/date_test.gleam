import gleam/time/calendar.{Date, February, January}
import gleam/time/duration
import lib/date

pub fn parse_reads_iso_date_test() {
  let text = "2028-02-29"

  let parsed = date.parse(text)

  assert parsed == Ok(Date(2028, February, 29))
}

pub fn parse_rejects_nonexistent_date_test() {
  let text = "2027-02-29"

  let parsed = date.parse(text)

  assert parsed == Error(Nil)
}

pub fn parse_rejects_other_formats_test() {
  let text = "2025/11/15"

  let parsed = date.parse(text)

  assert parsed == Error(Nil)
}

pub fn to_string_pads_to_iso_date_test() {
  let value = Date(2025, January, 5)

  let text = date.to_string(value)

  assert text == "2025-01-05"
}

pub fn to_rfc3339_is_midnight_at_offset_test() {
  let value = Date(2025, January, 5)

  let text = date.to_rfc3339(value, duration.hours(9))

  assert text == "2025-01-05T00:00:00+09:00"
}

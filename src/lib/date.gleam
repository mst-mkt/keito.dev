import gleam/int
import gleam/list
import gleam/pair
import gleam/result
import gleam/string
import gleam/time/calendar.{type Date, Date, TimeOfDay}
import gleam/time/duration.{type Duration}
import gleam/time/timestamp

pub fn parse(text: String) -> Result(Date, Nil) {
  case string.split(text, "-") |> list.try_map(int.parse) {
    Ok([year, month, day]) -> {
      use month <- result.try(calendar.month_from_int(month))
      let date = Date(year:, month:, day:)

      case calendar.is_valid_date(date) {
        True -> Ok(date)
        False -> Error(Nil)
      }
    }
    _ -> Error(Nil)
  }
}

pub fn to_string(date: Date) -> String {
  let month = calendar.month_to_int(date.month)

  string.pad_start(int.to_string(date.year), 4, "0")
  <> "-"
  <> string.pad_start(int.to_string(month), 2, "0")
  <> "-"
  <> string.pad_start(int.to_string(date.day), 2, "0")
}

pub fn to_rfc3339(date: Date, offset: Duration) -> String {
  timestamp.from_calendar(date:, time: TimeOfDay(0, 0, 0, 0), offset:)
  |> timestamp.to_rfc3339(offset)
}

pub fn today(offset: Duration) -> Date {
  timestamp.system_time()
  |> timestamp.to_calendar(offset)
  |> pair.first
}

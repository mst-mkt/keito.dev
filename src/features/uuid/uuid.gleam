import gleam/list
import gleam/string

pub const value = "a6920af8-2f39-417b-b112-ced60f6d4ba7"

pub const source_url =
  "https://twitter.com/mimifuwacc/status/2075568279989723404"

pub const fields = [
  #("Version", "4"),
  #("Owned-By", "mst-mkt (Twitter: @mst_mkt_)"),
  #("Issued-By", "mimifuwacc (Twitter: @mimifuwacc)"),
  #("Issued-At", "2026-07-10T13:10:14.800Z"),
]

const hosts = ["uuid.keito.dev", value <> ".keito.dev"]

pub fn text(page_url: String) -> String {
  [#("UUID", value), ..fields]
  |> list.append([#("Source", source_url), #("Page", page_url)])
  |> list.map(fn(field) { field.0 <> ": " <> field.1 <> "\n" })
  |> string.concat
}

pub fn is_host(host: String) -> Bool {
  list.contains(hosts, host)
}

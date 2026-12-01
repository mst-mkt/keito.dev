import features/uuid/uuid

pub fn text_lists_fields_as_headers_test() {
  let page_url = "https://keito.dev/a6920af8-2f39-417b-b112-ced60f6d4ba7"

  let text = uuid.text(page_url)

  assert text
    == "UUID: a6920af8-2f39-417b-b112-ced60f6d4ba7\n"
    <> "Version: 4\n"
    <> "Owned-By: mst-mkt (Twitter: @mst_mkt_)\n"
    <> "Issued-By: mimifuwacc (Twitter: @mimifuwacc)\n"
    <> "Issued-At: 2026-07-10T13:10:14.800Z\n"
    <> "Source: https://twitter.com/mimifuwacc/status/2075568279989723404\n"
    <> "Page: https://keito.dev/a6920af8-2f39-417b-b112-ced60f6d4ba7\n"
}

pub fn uuid_subdomain_is_uuid_host_test() {
  let host = "uuid.keito.dev"

  let result = uuid.is_host(host)

  assert result
}

pub fn value_subdomain_is_uuid_host_test() {
  let host = "a6920af8-2f39-417b-b112-ced60f6d4ba7.keito.dev"

  let result = uuid.is_host(host)

  assert result
}

pub fn apex_domain_is_not_uuid_host_test() {
  let host = "keito.dev"

  let result = uuid.is_host(host)

  assert !result
}

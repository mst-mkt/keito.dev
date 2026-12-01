import components/dock_client
import features/blog/share_client
import features/links/link_form_client
import features/links/nfc_client
import gleam/list

const enhancers = [
  dock_client.enhance,
  share_client.enhance,
  link_form_client.enhance,
  nfc_client.enhance,
]

pub fn main() -> Nil {
  list.each(enhancers, fn(enhance) { enhance() })
}

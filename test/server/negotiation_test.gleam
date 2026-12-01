import gleam/http/request.{type Request}
import hinoto/body.{type Body, EmptyBody}
import server/negotiation

const offers = [#("text/html", "html"), #("text/markdown", "markdown")]

fn new_request(headers: List(#(String, String))) -> Request(Body) {
  request.Request(..request.new(), headers:)
  |> request.set_body(EmptyBody)
}

pub fn browser_accept_header_chooses_html_test() {
  let req =
    new_request([
      #(
        "accept",
        "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
      ),
    ])

  let chosen = negotiation.choose(req, offers)

  assert chosen == #("text/html", "html")
}

pub fn higher_quality_wins_test() {
  let req = new_request([#("accept", "text/markdown, text/html;q=0.9")])

  let chosen = negotiation.choose(req, offers)

  assert chosen == #("text/markdown", "markdown")
}

pub fn specific_range_overrides_wildcard_test() {
  let req = new_request([#("accept", "text/markdown;q=0.5, text/*;q=0.8")])

  let chosen = negotiation.choose(req, offers)

  assert chosen == #("text/html", "html")
}

pub fn media_range_is_case_insensitive_test() {
  let req = new_request([#("accept", "Text/Markdown")])

  let chosen = negotiation.choose(req, offers)

  assert chosen == #("text/markdown", "markdown")
}

pub fn first_offer_is_default_without_accept_header_test() {
  let req = new_request([])

  let chosen = negotiation.choose(req, offers)

  assert chosen == #("text/html", "html")
}

pub fn first_offer_is_fallback_when_nothing_is_acceptable_test() {
  let req = new_request([#("accept", "application/json")])

  let chosen = negotiation.choose(req, offers)

  assert chosen == #("text/html", "html")
}

pub fn curl_is_terminal_test() {
  let req = new_request([#("user-agent", "curl/8.11.1")])

  let terminal = negotiation.is_terminal(req)

  assert terminal
}

pub fn terminal_detection_ignores_case_test() {
  let req = new_request([#("user-agent", "Curl/8.11.1")])

  let terminal = negotiation.is_terminal(req)

  assert terminal
}

pub fn browser_is_not_terminal_test() {
  let req = new_request([#("user-agent", "Mozilla/5.0 (X11; Linux x86_64)")])

  let terminal = negotiation.is_terminal(req)

  assert !terminal
}

pub fn missing_user_agent_is_not_terminal_test() {
  let req = new_request([])

  let terminal = negotiation.is_terminal(req)

  assert !terminal
}

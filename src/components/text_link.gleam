import components/icons.{type Icon}
import gleam/option.{type Option, None, Some}
import lib/cn.{cn}
import lib/story.{type Story}
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

pub fn view(
  text text: String,
  href href: String,
  icon icon: Option(Icon(msg)),
) -> Element(msg) {
  html.a(
    [
      attribute.href(href),
      attribute.class(
        cn([
          "rounded-xs underline decoration-border decoration-1 underline-offset-4",
          "transition-colors hover:decoration-fg focus-visible:decoration-fg",
          "outline-offset-2 focus-visible:outline-2 focus-visible:outline-fg",
        ]),
      ),
    ],
    [
      case icon {
        Some(icon) ->
          icon([
            attribute.aria_hidden(True),
            attribute.class("mr-1 ml-0.5 inline size-[1.25em] cap-center"),
          ])
        None -> element.none()
      },
      html.text(text),
    ],
  )
}

@internal
pub fn stories() -> List(Story) {
  [
    story.new("default", {
      use text <- story.text("text", "keito.dev")

      story.render(
        html.p([], [
          html.text("Visit "),
          view(text:, href: "#", icon: None),
          html.text("."),
        ]),
      )
    }),
    story.new("icon", {
      use text <- story.text("text", "Hatena")

      story.render(
        html.p([], [
          html.text("Working part-time at "),
          view(text:, href: "#", icon: Some(icons.hatena)),
          html.text("."),
        ]),
      )
    }),
  ]
}

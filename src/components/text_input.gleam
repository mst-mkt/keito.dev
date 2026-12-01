import gleam/option.{type Option, None, Some}
import lib/cn.{cn}
import lib/story.{type Story}
import lustre/attribute.{type Attribute}
import lustre/element.{type Element}
import lustre/element/html

pub fn id(name: String) -> String {
  "text-input-" <> name
}

pub fn error_id(name: String) -> String {
  id(name) <> "-error"
}

pub fn view(
  name name: String,
  label label: String,
  value value: String,
  required required: Bool,
  error error: Option(String),
  attributes attributes: List(Attribute(msg)),
) -> Element(msg) {
  html.div([attribute.class("grid gap-y-2")], [
    html.label(
      [
        attribute.for(id(name)),
        attribute.class("flex items-baseline gap-x-2 text-sm text-muted"),
      ],
      [
        html.text(label),
        case required {
          True -> element.none()
          False ->
            html.span([attribute.class("text-xs text-subtle")], [
              html.text("Optional"),
            ])
        },
      ],
    ),
    html.input([
      attribute.id(id(name)),
      attribute.name(name),
      attribute.value(value),
      attribute.required(required),
      attribute.aria_describedby(error_id(name)),
      attribute.aria_invalid(case error {
        Some(_) -> "true"
        None -> "false"
      }),
      attribute.class(
        cn([
          "h-10 w-full min-w-0 rounded-lg px-3 text-base placeholder:text-subtle",
          "bg-control hover:bg-control-hover",
          "outline-0 outline-fg/25 outline-solid focus-visible:outline-3",
          "transition-[color,background-color,outline-width] duration-100 ease-out",
          "aria-invalid:bg-danger/8 aria-invalid:outline-danger/35",
        ]),
      ),
      ..attributes
    ]),
    html.p(
      [
        attribute.id(error_id(name)),
        attribute.class("text-sm text-danger empty:hidden"),
      ],
      case error {
        Some(text) -> [html.text(text)]
        None -> []
      },
    ),
  ])
}

@internal
pub fn stories() -> List(Story) {
  [
    story.new("default", {
      use label <- story.text("label", "Name")
      use value <- story.text("value", "")

      story.render(
        view(
          name: "name",
          label:,
          value:,
          required: False,
          error: None,
          attributes: [],
        ),
      )
    }),
    story.new("required", {
      use label <- story.text("label", "URL")
      use required <- story.bool("required", True)

      story.render(
        view(
          name: "url",
          label:,
          value: "",
          required:,
          error: None,
          attributes: [
            attribute.type_("url"),
            attribute.placeholder("https://"),
          ],
        ),
      )
    }),
    story.new("error", {
      use value <- story.text("value", "my link")
      use error <- story.text(
        "error",
        "ID can only contain a-z, 0-9, \"-\", \"_\", and \".\".",
      )

      story.render(
        view(
          name: "id",
          label: "ID",
          value:,
          required: True,
          error: Some(error),
          attributes: [],
        ),
      )
    }),
  ]
}

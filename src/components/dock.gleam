import components/button
import components/icons.{type Icon}
import gleam/bool
import gleam/int
import gleam/list
import gleam/result
import lib/cn.{cn}
import lib/story.{type Story}
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

pub const id = "dock"

pub const controls_id = "dock-controls"

pub const close_id = "dock-close"

pub type Item(msg) {
  Link(label: String, href: String, icon: Icon(msg))
  Panel(label: String, content: List(Element(msg)), icon: Icon(msg))
}

pub fn view(label: String, items: List(Item(msg))) -> Element(msg) {
  use <- bool.guard(list.is_empty(items), element.none())
  let panels =
    list.index_map(items, fn(item, index) {
      case item {
        Link(..) -> Error(Nil)
        Panel(label:, content:, ..) ->
          Ok(
            html.dialog(
              [
                attribute.id("dock-panel-" <> int.to_string(index)),
                attribute.aria_label(label),
                attribute.tabindex(-1),
                attribute.class(
                  cn([
                    "group static col-start-1 row-start-1 w-md max-w-[100cqw]",
                    "bg-transparent text-inherit outline-none",
                    "transition-[display] transition-discrete duration-400",
                  ]),
                ),
              ],
              [
                html.div(
                  [
                    attribute.class(
                      cn([
                        "grid max-h-[60dvh] gap-y-3 overflow-y-auto overscroll-contain px-5 pt-5 pb-3 text-sm",
                        "mask-t-from-[calc(100%-1.25rem)] mask-b-from-[calc(100%-0.75rem)]",
                        "opacity-0 blur-sm transition-[opacity,filter] duration-200",
                        "group-open:opacity-100 group-open:blur-none group-open:delay-200",
                        "starting:group-open:opacity-0 starting:group-open:blur-sm",
                      ]),
                    ),
                  ],
                  content,
                ),
              ],
            ),
          )
      }
    })
    |> result.values

  html.nav(
    [
      attribute.id(id),
      attribute.aria_label(label),
      attribute.class(
        cn([
          "group/dock @container pointer-events-none fixed inset-x-0 bottom-0 z-10 flex justify-center px-4 pb-4",
          "before:absolute before:inset-x-0 before:bottom-0 before:-z-10 before:h-28 before:bg-linear-to-t before:from-bg",
          "transition-[display,translate,opacity] transition-discrete duration-300 ease-out starting:translate-y-2 starting:opacity-10",
          "xl:hidden xl:translate-y-2 xl:opacity-0",
        ]),
      ),
    ],
    [
      html.div(
        [
          attribute.class(
            cn([
              "pointer-events-auto flex max-w-md flex-col rounded-xl bg-bg inset-ring inset-ring-border group-data-open/dock:grow",
              "transition-[flex-grow] delay-100 duration-300 ease-out group-data-open/dock:delay-0",
            ]),
          ),
        ],
        [
          case panels {
            [] -> element.none()
            _ ->
              html.div(
                [
                  attribute.class(
                    cn([
                      "grid w-0 min-w-full grid-rows-[0fr] content-end overflow-clip",
                      "transition-[grid-template-rows] delay-100 duration-300 ease-out",
                      "group-data-open/dock:grid-rows-[1fr] group-data-open/dock:delay-0",
                    ]),
                  ),
                ],
                [
                  html.div(
                    [
                      attribute.class(
                        "grid min-h-0 min-w-0 content-end justify-center",
                      ),
                    ],
                    panels,
                  ),
                ],
              )
          },
          html.div([attribute.class("grid p-1")], [
            html.ul(
              [
                attribute.id(controls_id),
                attribute.class(
                  cn([
                    "col-start-1 row-start-1 flex justify-center gap-0.5 transition-[opacity,translate] delay-150 duration-200",
                    "group-data-open/dock:translate-y-2 group-data-open/dock:opacity-0 group-data-open/dock:delay-0",
                  ]),
                ),
              ],
              list.index_map(items, fn(item, index) {
                let icon = item.icon([attribute.aria_hidden(True)])
                let control =
                  button.new()
                  |> button.variant(button.Ghost)
                  |> button.size(button.Icon)
                  |> button.class("size-10 [&_svg]:size-5")

                html.li([attribute.class("flex")], [
                  case item {
                    Link(label:, href:, ..) ->
                      control
                      |> button.view_link(href, [attribute.aria_label(label)], [
                        icon,
                      ])
                    Panel(label:, ..) ->
                      control
                      |> button.view(
                        [
                          attribute.type_("button"),
                          attribute.aria_label(label),
                          attribute.aria_expanded(False),
                          attribute.aria_controls(
                            "dock-panel-" <> int.to_string(index),
                          ),
                        ],
                        [icon],
                      )
                  },
                ])
              }),
            ),
            case panels {
              [] -> element.none()
              _ ->
                html.div(
                  [
                    attribute.class(
                      cn([
                        "invisible col-start-1 row-start-1 grid opacity-0 transition-[opacity,visibility] duration-200",
                        "group-data-open/dock:visible group-data-open/dock:opacity-100 group-data-open/dock:delay-200",
                      ]),
                    ),
                  ],
                  [
                    button.new()
                    |> button.variant(button.Ghost)
                    |> button.class("w-full [&_svg]:size-5")
                    |> button.view(
                      [
                        attribute.type_("button"),
                        attribute.id(close_id),
                        attribute.aria_label("Close"),
                      ],
                      [icons.nav_arrow_down([attribute.aria_hidden(True)])],
                    ),
                  ],
                )
            },
          ]),
        ],
      ),
    ],
  )
}

@internal
pub fn stories() -> List(Story) {
  [
    story.new("default", {
      use label <- story.text("label", "Menu")

      story.render(
        view(label, [
          Link("Home", "#", icons.home_simple_door),
          Link("Add link", "#", icons.plus),
        ]),
      )
    })
      |> story.isolated,
    story.new("panel", {
      use label <- story.text("label", "Menu")
      let links =
        list.map(["GitHub", "Twitter", "Discord", "mixi2"], fn(name) {
          html.li([], [html.a([attribute.href("#")], [html.text(name)])])
        })

      story.render(
        view(label, [
          Link("Home", "#", icons.home_simple_door),
          Panel(
            "Links",
            [html.ul([attribute.class("grid gap-y-2")], links)],
            icons.list,
          ),
          Link("Add link", "#", icons.plus),
        ]),
      )
    })
      |> story.isolated,
  ]
}

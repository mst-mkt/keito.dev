import components/icons
import gleam/bool
import gleam/list
import gleam/result
import gleam/string
import lib/story.{type Story}
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html
import mork/document.{
  type Block, type Inline, Empty, HardBreak, Newline, Paragraph, SoftBreak, Text,
}

pub type Kind {
  Note
  Tip
  Important
  Warning
  Caution
}

pub fn parse(blocks: List(Block)) -> Result(#(Kind, List(Block)), Nil) {
  case blocks {
    [Paragraph(inlines:, ..), ..rest] -> {
      let #(marker, after_marker) =
        list.split_while(inlines, fn(inline) {
          inline != SoftBreak && inline != HardBreak
        })
      use kind <- result.try(marker_kind(marker))

      let content = case after_marker {
        [] | [_] -> rest
        [_line_break, ..inlines] -> [Paragraph(raw: "", inlines:), ..rest]
      }
      use <- bool.guard(!has_content(content), Error(Nil))

      Ok(#(kind, content))
    }
    _ -> Error(Nil)
  }
}

pub fn view(kind: Kind, children: List(Element(msg))) -> Element(msg) {
  let #(name, label, icon) = case kind {
    Note -> #("note", "Note", icons.info_circle)
    Tip -> #("tip", "Tip", icons.light_bulb)
    Important -> #("important", "Important", icons.chat_bubble_warning)
    Warning -> #("warning", "Warning", icons.warning_triangle)
    Caution -> #("caution", "Caution", icons.warning_hexagon)
  }

  html.div([attribute.role("note"), attribute.data("callout", name)], [
    html.p([], [icon([attribute.aria_hidden(True)]), html.text(label)]),
    ..children
  ])
}

fn marker_kind(marker: List(Inline)) -> Result(Kind, Nil) {
  use texts <- result.try(
    list.try_map(marker, fn(inline) {
      case inline {
        Text(text) -> Ok(text)
        _ -> Error(Nil)
      }
    }),
  )

  case string.concat(texts) |> string.trim |> string.uppercase {
    "[!NOTE]" -> Ok(Note)
    "[!TIP]" -> Ok(Tip)
    "[!IMPORTANT]" -> Ok(Important)
    "[!WARNING]" -> Ok(Warning)
    "[!CAUTION]" -> Ok(Caution)
    _ -> Error(Nil)
  }
}

fn has_content(blocks: List(Block)) -> Bool {
  list.any(blocks, fn(block) { block != Newline && block != Empty })
}

@internal
pub fn stories() -> List(Story) {
  let kinds = [
    #("note", Note),
    #("tip", Tip),
    #("important", Important),
    #("warning", Warning),
    #("caution", Caution),
  ]
  let markdown = fn(children) {
    html.div([attribute.class("markdown")], children)
  }

  [
    story.new("default", {
      use kind <- story.select("kind", Note, kinds)
      use text <- story.text(
        "text",
        "Useful information that users should know, even when skimming content.",
      )

      story.render(markdown([view(kind, [html.p([], [html.text(text)])])]))
    }),
    story.new(
      "all-kinds",
      story.render(
        markdown(
          list.map(kinds, fn(option) {
            let #(_, kind) = option

            view(kind, [html.p([], [html.text("Callout content.")])])
          }),
        ),
      ),
    ),
    story.new("rich-content", {
      use kind <- story.select("kind", Caution, kinds)

      story.render(
        markdown([
          view(kind, [
            html.p([], [
              html.text("Running "),
              html.code([], [html.text("gleam clean")]),
              html.text(" also removes the "),
              html.a([attribute.href("#")], [html.text("embed cache")]),
              html.text("."),
            ]),
            html.ul([], [
              html.li([], [html.text("First item")]),
              html.li([], [html.text("Second item")]),
            ]),
          ]),
        ]),
      )
    }),
  ]
}

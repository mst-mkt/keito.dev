import components/icons
import gleam/int
import lib/cn.{cn}
import lib/story.{type Story}
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

pub type Slide {
  Slide(title: String, player: String, width: Int, height: Int)
  Link(url: String, title: String, host: String)
}

pub fn view(slide: Slide) -> Element(msg) {
  case slide {
    Slide(title:, player:, width:, height:) ->
      html.iframe([
        attribute.src(player),
        attribute.title(title),
        attribute.loading("lazy"),
        attribute.attribute("allowfullscreen", ""),
        attribute.style(
          "aspect-ratio",
          int.to_string(width) <> " / " <> int.to_string(height),
        ),
        attribute.class(
          "block w-full rounded-lg border border-border bg-control",
        ),
      ])
    Link(url:, title:, host:) ->
      html.a(
        [
          attribute.href(url),
          attribute.target("_blank"),
          attribute.rel("noopener"),
          attribute.class(
            cn([
              "group flex h-50 w-full flex-col items-center justify-center gap-y-3 px-6 text-center",
              "rounded-lg border border-border transition-colors hover:bg-control",
              "outline-offset-2 focus-visible:outline-2 focus-visible:outline-fg",
            ]),
          ),
        ],
        [
          html.p([attribute.class("line-clamp-3 text-lg/snug font-bold")], [
            html.text(title),
          ]),
          html.p([attribute.class("text-xs text-subtle")], [
            html.text("This site does not allow embedding."),
          ]),
          html.p(
            [
              attribute.class(
                "flex max-w-full items-baseline gap-x-1 text-xs text-subtle transition-colors group-hover:text-fg",
              ),
            ],
            [
              html.span([attribute.class("truncate")], [html.text(host)]),
              icons.open_new_window([
                attribute.aria_hidden(True),
                attribute.class("size-3 shrink-0 cap-center"),
              ]),
            ],
          ),
        ],
      )
  }
}

@internal
pub fn stories() -> List(Story) {
  [
    story.new(
      "speakerdeck",
      story.render(
        view(Slide(
          title: "Introduction to SpeakerDeck",
          player: "https://speakerdeck.com/player/50021f75cf1db900020005e7",
          width: 710,
          height: 532,
        )),
      ),
    ),
    story.new(
      "docswell",
      story.render(
        view(Slide(
          title: "Maker Collective Tokyo 2026 Oct - Komori",
          player: "https://www.docswell.com/slide/5VJNN3/embed",
          width: 620,
          height: 349,
        )),
      ),
    ),
    story.new(
      "slidev",
      story.render(
        view(Slide(
          title: "Welcome to Slidev",
          player: "https://sli.dev/demo/starter/1?embedded=true",
          width: 16,
          height: 9,
        )),
      ),
    ),
    story.new(
      "slidev-refused",
      story.render(
        view(Link(
          url: "https://talks.mk.gg/2026/vuefes-japan/1",
          title: "Astro is the new WordPress",
          host: "talks.mk.gg",
        )),
      ),
    ),
  ]
}

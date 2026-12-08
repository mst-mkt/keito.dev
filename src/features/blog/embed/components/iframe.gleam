import lib/story.{type Story}
import lustre/attribute
import lustre/element.{type Element}
import lustre/element/html

pub type Iframe {
  Iframe(url: String, aspect_ratio: String)
}

pub fn view(iframe: Iframe) -> Element(msg) {
  html.iframe([
    attribute.src(iframe.url),
    attribute.title(iframe.url),
    attribute.loading("lazy"),
    attribute.attribute("allowfullscreen", ""),
    attribute.style("aspect-ratio", iframe.aspect_ratio),
    attribute.class("block w-full rounded-lg border border-border bg-control"),
  ])
}

@internal
pub fn stories() -> List(Story) {
  [
    story.new(
      "default",
      story.render(
        view(Iframe(
          url: "https://the-vue-toolchain-reimagined.void.app/",
          aspect_ratio: "16 / 9",
        )),
      ),
    ),
  ]
}

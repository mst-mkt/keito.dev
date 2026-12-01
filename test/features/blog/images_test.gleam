import features/blog/images.{Size}
import gleam/list
import gleam/string

fn widths(srcset: String) -> List(String) {
  string.split(srcset, ", ")
  |> list.filter_map(fn(candidate) {
    case string.split(candidate, " ") {
      [_, width] -> Ok(width)
      _ -> Error(Nil)
    }
  })
}

pub fn srcset_offers_device_widths_test() {
  let size = Size(width: 2674, height: 1504)

  let srcset = images.srcset("/blog/a/b.webp", size)

  assert widths(srcset) == ["640w", "750w", "828w", "1080w", "1200w", "1920w"]
}

pub fn srcset_never_upscales_image_test() {
  let size = Size(width: 800, height: 400)

  let srcset = images.srcset("/blog/a/b.webp", size)

  assert widths(srcset) == ["640w", "750w", "800w"]
}

pub fn srcset_resizes_through_image_transformations_test() {
  let size = Size(width: 640, height: 360)

  let srcset = images.srcset("/blog/a/b.webp", size)

  assert srcset
    == "https://keito.dev/cdn-cgi/image/width=640,format=auto/blog/a/b.webp 640w"
}

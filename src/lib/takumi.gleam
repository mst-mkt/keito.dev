import gleam/javascript/promise.{type Promise}
import hinoto/body.{type JsTypedArray}

pub type Fonts

type Renderer

type Prepared

pub fn render(
  html: String,
  width width: Int,
  height height: Int,
  device_pixel_ratio device_pixel_ratio: Int,
  fonts fonts: Fonts,
  throw_on_image_error throw_on_image_error: Bool,
) -> Promise(JsTypedArray) {
  let renderer = get_renderer()

  prepare(
    renderer,
    html,
    width,
    height,
    device_pixel_ratio,
    fonts,
    throw_on_image_error,
  )
  |> promise.await(do_render(renderer, _))
}

@external(javascript, "./takumi.ffi.ts", "googleFonts")
pub fn google_fonts(name: String, weights: List(Int)) -> Fonts

@external(javascript, "./takumi.ffi.ts", "getRenderer")
fn get_renderer() -> Renderer

@external(javascript, "./takumi.ffi.ts", "prepare")
fn prepare(
  renderer: Renderer,
  html: String,
  width: Int,
  height: Int,
  device_pixel_ratio: Int,
  fonts: Fonts,
  throw_on_image_error: Bool,
) -> Promise(Prepared)

@external(javascript, "./takumi.ffi.ts", "render")
fn do_render(renderer: Renderer, prepared: Prepared) -> Promise(JsTypedArray)

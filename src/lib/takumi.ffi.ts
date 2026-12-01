import { googleFonts as toFonts } from "@takumi-rs/helpers";
import { initSync, type PreparedSource, Renderer } from "@takumi-rs/wasm";
import module from "@takumi-rs/wasm/auto";
import type { List } from "gleam:prelude";

type Fonts = ReturnType<typeof toFonts>;

let renderer: Renderer | undefined;

export const getRenderer = () => {
  if (renderer === undefined) {
    initSync({ module });
    renderer = new Renderer();
  }

  return renderer;
};

export const googleFonts = (name: string, weights: List<number>) => {
  return toFonts([{ name, weight: weights.toArray() }]);
};

export const prepare = (
  renderer: Renderer,
  html: string,
  width: number,
  height: number,
  devicePixelRatio: number,
  fonts: Fonts,
  throwOnImageError: boolean,
) => {
  return renderer.prepare(html, {
    width,
    height,
    devicePixelRatio,
    fonts,
    images: { throwOnError: throwOnImageError },
  });
};

export const render = (renderer: Renderer, prepared: PreparedSource) => {
  return renderer.render(prepared);
};

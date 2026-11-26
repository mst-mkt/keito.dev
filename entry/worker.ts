import { Assets$Assets as Assets } from "gleam:lib/assets";
import { handler } from "gleam:server";
import { handler as devHandler } from "gleam:server/dev";
import markdown from "./markdown.css?url";
import style from "./style.css?url";

export default {
  fetch: import.meta.env.DEV
    ? devHandler(Assets("/entry/client.ts", style, markdown))
    : handler(Assets("/assets/client.js", style, markdown)),
} satisfies ExportedHandler<Env>;

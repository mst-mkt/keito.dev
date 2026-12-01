import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";
import type { Plugin } from "vite-plus";

const id = "virtual:stories";
const resolved = `\0${id}`;

const storyModules = (directory: string) => {
  return readdirSync(directory, { recursive: true, encoding: "utf8" })
    .filter((file) => file.endsWith(".gleam"))
    .filter((file) => /^pub fn stories\(\)/m.test(readFileSync(join(directory, file), "utf8")))
    .map((file) => file.slice(0, -".gleam".length))
    .sort();
};

/**
 * Provides `virtual:stories`, which collects `stories()` from Gleam modules under `src`.
 *
 * @example
 * ```gleam
 * @external(javascript, "virtual:stories", "modules")
 * fn story_modules() -> Array(#(String, List(Story)))
 * ```
 *
 * ```gleam
 * // src/components/button.gleam
 * pub fn stories() -> List(Story) { ... }
 * ```
 */
export const gleamStories = (): Plugin => ({
  name: "gleam-stories",
  resolveId: (source) => (source === id ? resolved : null),
  load(source) {
    if (source !== resolved) return null;
    const modules = storyModules(join(this.environment.config.root, "src"));
    const imports = modules.map((module, index) => `import * as m${index} from "gleam:${module}";`);
    const entries = modules.map((module, index) => `["${module}", m${index}.stories()]`);

    return [...imports, `export const modules = () => [${entries.join(", ")}];`].join("\n");
  },
  hotUpdate({ file, modules }) {
    const module = this.environment.moduleGraph.getModuleById(resolved);
    if (!file.endsWith(".gleam") || !module) return;

    return [...modules, module];
  },
});

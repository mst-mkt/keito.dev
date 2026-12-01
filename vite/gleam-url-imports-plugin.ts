import type { Plugin } from "vite-plus";

const prefix = "url:";
const resolvedPrefix = `\0${prefix}`;
const resolvedSuffix = ".js";

/**
 * Resolves `url:<path>` to a function returning the URL of `<path>?url`.
 *
 * @example
 * ```gleam
 * @external(javascript, "url:/styles/style.css", "default")
 * fn stylesheet_url() -> String
 * ```
 */
export const gleamUrlImports = (): Plugin => ({
  name: "gleam-url-imports",
  resolveId: (source) => (source.startsWith(prefix) ? `\0${source}${resolvedSuffix}` : null),
  load: (id) => {
    if (!id.startsWith(resolvedPrefix) || !id.endsWith(resolvedSuffix)) return null;
    const path = id.slice(resolvedPrefix.length, -resolvedSuffix.length);

    return `import href from ${JSON.stringify(`${path}?url`)}; export default () => href;`;
  },
});

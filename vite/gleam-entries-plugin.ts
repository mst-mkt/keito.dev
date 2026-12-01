import type { BuildEnvironmentOptions, Plugin } from "vite-plus";

const templates = {
  browser: (module: string) => `import { main } from "gleam:${module}"; main();`,
  worker: (module: string) => `import { fetch } from "gleam:${module}"; export default { fetch };`,
};

type Platform = keyof typeof templates;

const platforms = ["browser", "worker"] as const satisfies readonly Platform[];

const browserId = "virtual:gleam-browser";

const browserEntryUrls = (build: BuildEnvironmentOptions) => {
  const { input, output } = build.rolldownOptions ?? {};
  if (input === undefined || typeof input === "string" || Array.isArray(input)) return [];
  if (output === undefined || Array.isArray(output)) return [];

  const { entryFileNames } = output;
  if (typeof entryFileNames !== "string") return [];

  return Object.entries(input)
    .filter(([, source]) => source === browserId)
    .map(([name]) => `/${entryFileNames.replaceAll("[name]", name)}`);
};

/**
 * Provides `virtual:gleam-browser` and `virtual:gleam-worker` entries for Gleam modules.
 *
 * @example
 * ```ts
 * gleamEntries({ browser: "client", worker: "server" });
 * ```
 */
export const gleamEntries = (modules: Partial<Record<Platform, string>>): Plugin => {
  const entries = new Map(
    platforms.flatMap((platform): [string, string][] => {
      const module = modules[platform];
      if (module === undefined) return [];

      return [[`\0virtual:gleam-${platform}`, templates[platform](module)]];
    }),
  );

  return {
    name: "gleam-entries",
    resolveId: (source) => (entries.has(`\0${source}`) ? `\0${source}` : null),
    load: (source) => entries.get(source) ?? null,
    configureServer: (server) => {
      const environments = Object.values(server.environments);
      const urls = new Set(environments.flatMap(({ config }) => browserEntryUrls(config.build)));

      server.middlewares.use((req, _, next) => {
        if (req.url !== undefined && urls.has(req.url)) req.url = `/@id/__x00__${browserId}`;
        next();
      });
    },
  };
};

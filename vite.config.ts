import { gleamImportPlugin } from "@chouquette/gleam-vite-loader";
import { cloudflare } from "@cloudflare/vite-plugin";
import tailwindcss from "@tailwindcss/vite";
import { cn } from "cn/vite";
import { defineConfig, lazyPlugins } from "vite-plus";
import { gleamEntries } from "./vite/gleam-entries-plugin.ts";
import { gleamStories } from "./vite/gleam-stories-plugin.ts";
import { gleamUrlImports } from "./vite/gleam-url-imports-plugin.ts";

export default defineConfig(({ command }) => {
  const isDev = command === "serve";

  return {
    plugins: lazyPlugins(() => [
      gleamImportPlugin(),
      gleamEntries({
        browser: isDev ? "dev/client" : "client",
        worker: isDev ? "dev/server" : "server",
      }),
      gleamStories(),
      gleamUrlImports(),
      tailwindcss(),
      cn({ content: ["src/**/*.gleam"], out: ".generated/cn-tables.ts" }),
      cloudflare(),
    ]),
    server: { watch: { ignored: ["**/build/**", "**/.direnv/**"] } },
    environments: {
      client: {
        build: {
          rolldownOptions: {
            input: { client: "virtual:gleam-browser" },
            output: {
              entryFileNames: "assets/[name].js",
              assetFileNames: "assets/[name][extname]",
            },
          },
        },
      },
      ssr: {
        build: {
          cssTarget: ["chrome111", "edge111", "firefox114", "safari16.4", "ios16.4"],
        },
      },
    },
    fmt: {
      ignorePatterns: ["manifest.toml"],
    },
    lint: {
      jsPlugins: [{ name: "vite-plus", specifier: "vite-plus/oxlint-plugin" }],
      rules: { "vite-plus/prefer-vite-plus-imports": "error" },
      options: { typeAware: true, typeCheck: true },
    },
    staged: {
      "*.gleam": ["gleam run --no-print-progress -m sort_classes", "gleam format"],
      "*.{ts,json}": "vp check --fix",
    },
    run: {
      tasks: {
        dev: {
          command: "vp dev",
          cache: false,
        },
        "dev:local": {
          command: "LOCAL_POSTS=1 vp dev",
          cache: false,
        },
        fmt: [
          "gleam run --no-print-progress -m sort_classes",
          "vp fmt",
          "gleam format src test dev",
        ],
        check: {
          command: [
            "gleam run --no-print-progress -m sort_classes -- --check",
            "gleam run --no-print-progress -m generate_icons -- update --check",
            "gleam format --check src test dev",
            "vp check",
          ],
          dependsOn: ["gleam:build", "cf:types", "cn:build"],
        },
        test: {
          command: "gleam test",
          dependsOn: ["cn:build"],
          cache: { input: [{ auto: true }, "!build/**"] },
        },
        "cn:build": {
          command: "cn build --content 'src/**/*.gleam' -o .generated/cn-tables.ts",
          cache: { input: [{ auto: true }, "!.generated/**"] },
        },
        "gleam:build": {
          command: "gleam build --target javascript",
          cache: false,
        },
        "cf:types": "cf workers types",
        build: {
          command: "vp build",
          dependsOn: ["check", "test"],
          cache: {
            input: [{ auto: true }, "!build/**", "!.cloudflare/output/**"],
            output: [{ auto: true }, "!build/**"],
          },
        },
        preview: {
          command: "vp preview",
          dependsOn: ["build"],
          cache: false,
        },
        deploy: {
          command: "cf deploy --prebuilt",
          dependsOn: ["build"],
          cache: false,
        },
      },
    },
  };
});

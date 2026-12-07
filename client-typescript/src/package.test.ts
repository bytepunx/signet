// What npm would publish: the package holds the library and none of its tests or
// test fixtures, and every module in it imports only what a consumer gets.
// Reads the built dist/, so it runs after the build, as `npm test` does.
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { isBuiltin } from "node:module";
import { posix } from "node:path";
import { test } from "node:test";
import { fileURLToPath } from "node:url";
import ts from "typescript";

const root = fileURLToPath(new URL("..", import.meta.url));

const manifest = JSON.parse(readFileSync(new URL("../package.json", import.meta.url), "utf8")) as {
  main: string;
  types: string;
  dependencies: Record<string, string>;
};

interface Packed {
  files: { path: string }[];
}

const output = execFileSync("npm", ["pack", "--dry-run", "--json", "--ignore-scripts"], {
  cwd: root,
  encoding: "utf8",
});
// npm up to 11 prints an array of packages; npm 12 prints them keyed by name.
const packed = Object.values(JSON.parse(output) as Record<string, Packed>);
const published = new Set(packed.flatMap((pkg) => pkg.files.map((file) => file.path)));

const modules = [...published].filter((path) => path.endsWith(".js") || path.endsWith(".d.ts"));

/** The module specifiers a published file imports, with the file that holds each. */
const imports = modules.flatMap((path) =>
  ts
    .preProcessFile(readFileSync(posix.join(root, path), "utf8"), true, true)
    .importedFiles.map((imported) => ({ path, specifier: imported.fileName })),
);

test("the npm package holds the entry point", () => {
  for (const entry of [manifest.main, manifest.types]) {
    assert.ok(published.has(posix.normalize(entry)), `npm pack leaves out ${entry}`);
  }
});

test("the npm package holds no compiled test and no test fixture", () => {
  const testOnly = [...published].filter((path) => /\.test\.|(^|\/)fake-workload-api\./.test(path));
  assert.deepEqual(testOnly, [], 'exclude these in "files" in package.json');
});

test("every module in the npm package imports only dependencies and published files", () => {
  const unmet = imports.filter(({ path, specifier }) => {
    if (specifier.startsWith(".")) {
      const target = posix.join(posix.dirname(path), specifier);
      return !published.has(path.endsWith(".d.ts") ? target.replace(/\.js$/, ".d.ts") : target);
    }
    if (isBuiltin(specifier)) return false;
    const name = specifier.split("/").slice(0, specifier.startsWith("@") ? 2 : 1).join("/");
    return !(name in manifest.dependencies);
  });
  assert.ok(imports.length > 0, "found no imports to check");
  assert.deepEqual(unmet, [], "a consumer does not get what these import");
});

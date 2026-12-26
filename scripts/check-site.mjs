import { readFileSync, readdirSync, existsSync } from "node:fs";
import { join, resolve } from "node:path";
import { spawnSync } from "node:child_process";

const root = resolve(".");
const htmlFiles = readdirSync(root).filter((name) => name.endsWith(".html"));
const errors = [];
let inlineScripts = 0;

for (const file of htmlFiles) {
  const source = readFileSync(join(root, file), "utf8");
  if (!/^<!doctype html>/i.test(source.trimStart())) errors.push(`${file}: missing HTML doctype`);
  if (!/<html[^>]*lang=/i.test(source)) errors.push(`${file}: missing html lang attribute`);
  if (source.includes("\\n<link")) errors.push(`${file}: contains a literal escaped newline before a link tag`);

  const refs = [...source.matchAll(/(?:href|src)=["']([^"'#]+)["']/gi)].map((m) => m[1]);
  for (const ref of refs) {
    if (/^(https?:|mailto:|tel:|data:|javascript:)/i.test(ref)) continue;
    const local = ref.split("?")[0];
    if (!existsSync(join(root, local))) errors.push(`${file}: missing local asset or page: ${local}`);
  }

  // Check inline browser scripts too; checking only *.js misses syntax errors in HTML pages.
  const scripts = [...source.matchAll(/<script\b(?![^>]*\bsrc\s*=)[^>]*>([\s\S]*?)<\/script\s*>/gi)];
  for (let index = 0; index < scripts.length; index++) {
    const code = scripts[index][1].trim();
    if (!code) continue;
    inlineScripts++;
    const checked = spawnSync(process.execPath, ["--check"], { input: code, encoding: "utf8" });
    if (checked.status !== 0) {
      errors.push(`${file}: inline script ${index + 1} has a JavaScript syntax error: ${checked.stderr.trim() || checked.stdout.trim()}`);
    }
  }
}

for (const required of ["index.html","about.html","auth.html","dashboard.html","feed.html","members.html","messages.html","opportunities.html","privacy.html","terms.html","community-guidelines.html","robots.txt","sitemap.xml"]) {
  if (!existsSync(join(root, required))) errors.push(`Missing required project file: ${required}`);
}

if (errors.length) {
  console.error(errors.join("\n"));
  process.exit(1);
}
console.log(`MINDLINK site checks passed: ${htmlFiles.length} HTML pages, local references and ${inlineScripts} inline scripts checked.`);

import { readFileSync, readdirSync, existsSync } from "node:fs";
import { join, resolve } from "node:path";

const root = resolve(".");
const htmlFiles = readdirSync(root).filter((name) => name.endsWith(".html"));
const errors = [];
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
}
for (const required of ["index.html","about.html","auth.html","dashboard.html","feed.html","members.html","messages.html","privacy.html","terms.html","community-guidelines.html","robots.txt","sitemap.xml"]) {
  if (!existsSync(join(root, required))) errors.push(`Missing required project file: ${required}`);
}
if (errors.length) {
  console.error(errors.join("\n"));
  process.exit(1);
}
console.log(`MINDLINK site smoke check passed: ${htmlFiles.length} HTML pages and local references checked.`);

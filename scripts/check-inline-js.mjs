import { readdirSync, readFileSync } from "node:fs";
import { join, relative } from "node:path";
import vm from "node:vm";

const root = process.cwd();
const htmlFiles = [];
function walk(dir) {
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    if (entry.name === ".git" || entry.name === "node_modules") continue;
    const full = join(dir, entry.name);
    if (entry.isDirectory()) walk(full);
    else if (entry.isFile() && entry.name.toLowerCase().endsWith(".html")) htmlFiles.push(full);
  }
}
walk(root);
let checked = 0;
for (const file of htmlFiles) {
  const html = readFileSync(file, "utf8");
  const tags = html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script\s*>/gi);
  let index = 0;
  for (const [, attrs, source] of tags) {
    if (/\bsrc\s*=/.test(attrs)) continue;
    const type = attrs.match(/\btype\s*=\s*["']?([^\s"'>]+)/i)?.[1]?.toLowerCase();
    if (type && !["text/javascript", "application/javascript"].includes(type)) continue;
    if (!source.trim()) continue;
    new vm.Script(source, { filename: relative(root, file) + "#inline-script-" + (++index) });
    checked++;
  }
}
console.log("Inline JavaScript syntax passed: " + checked + " scripts across " + htmlFiles.length + " HTML files");

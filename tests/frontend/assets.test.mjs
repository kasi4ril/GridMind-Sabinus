import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import test from "node:test";
import { URL } from "node:url";

const staticDirectory = new URL("../../static/", import.meta.url);

for (const name of ["index", "dashboard", "knowledge"]) {
  test(`${name}.html loads the shared stylesheet and JavaScript module`, async () => {
    const html = await readFile(
      new URL(`${name}.html`, staticDirectory),
      "utf8",
    );
    assert.match(html, /<main\b/);
    assert.match(html, /\bhref="\/css\/app\.css"/);
    assert.match(
      html,
      /<script\b[^>]*\btype="module"[^>]*\bsrc="\/js\/app\.js"/,
    );
  });
}

test("the generated stylesheet includes the shared design tokens", async () => {
  const css = await readFile(new URL("css/app.css", staticDirectory), "utf8");
  assert.match(css, /--color-brand-primary\s*:/);
});

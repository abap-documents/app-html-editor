import {chromium} from "playwright";
import assert from "node:assert/strict";
import fs from "node:fs";
import http from "node:http";

// The page as GitHub Pages serves it, and a stand-in for the editor it leads to.
const server = http.createServer((req, res) => {
  const {pathname} = new URL(req.url, "http://localhost");
  res.setHeader("content-type", "text/html; charset=utf-8");
  if (pathname === "/app-html-editor/") return res.end(fs.readFileSync("build/index.html"));
  if (pathname === "/app-textblock-editor/") return res.end("<title>Text Block Editor</title>");
  res.statusCode = 404;
  res.end();
}).listen(0);
await new Promise(resolve => server.once("listening", resolve));
const origin = "http://127.0.0.1:" + server.address().port;
let browser;
try {
  browser = await chromium.launch();
  const page = await browser.newPage();
  const started = Date.now();
  await page.goto(origin + "/app-html-editor/", {waitUntil: "domcontentloaded"});
  // the notice can be read and its link leads where the redirect does
  assert.match(await page.locator("p").innerText(), /now part of the Text Block Editor/);
  assert.equal(await page.locator("p a").getAttribute("href"), "/app-textblock-editor/?frame=1");
  assert.equal(await page.locator('link[rel="canonical"]').getAttribute("href"), "https://abap-documents.github.io/app-textblock-editor/?frame=1");
  await page.waitForURL(origin + "/app-textblock-editor/?frame=1", {timeout: 15000});
  const waited = Date.now() - started;
  assert.ok(waited >= 1500, "The notice stays long enough to be read: " + waited + " ms");
  assert.equal(await page.title(), "Text Block Editor");
  console.log("redirected after", waited, "ms to", page.url());
} finally {
  await browser?.close();
  server.close();
}

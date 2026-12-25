// The page is a notice that redirects; the editor is built in app-textblock-editor.
import fs from "node:fs";
fs.rmSync("build", {recursive: true, force: true});
fs.mkdirSync("build");
fs.copyFileSync("index.html", "build/index.html");

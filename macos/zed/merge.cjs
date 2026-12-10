// Render the shared Zed settings over a user's JSONC, preserving unrelated keys and comments.
const fs = require("node:fs");
const { isDeepStrictEqual } = require("node:util");
const { parse, modify, applyEdits } = require("jsonc-parser");
const [source, destination] = process.argv.slice(2);
const desired = JSON.parse(fs.readFileSync(source, "utf8"));
desired.terminal.shell = { program: "/bin/zsh" };
let text = fs.existsSync(destination) ? fs.readFileSync(destination, "utf8") : "{}\n";
const errors = [];
const local = parse(text, errors, { allowTrailingComma: true });
const object = value => value !== null && typeof value === "object" && !Array.isArray(value);
if (errors.length || !object(local)) throw Error("Invalid Zed settings: " + destination);
const formattingOptions = { insertSpaces: true, tabSize: 2, eol: text.includes("\r\n") ? "\r\n" : "\n" };

function merge(path, old, value) {
  if (isDeepStrictEqual(old, value)) return;
  if (object(old) && object(value) && path.join(".") !== "terminal.shell") {
    for (const [key, child] of Object.entries(value)) merge([...path, key], old[key], child);
  } else {
    text = applyEdits(text, modify(text, path, value, { formattingOptions }));
  }
}
merge([], local, desired);
process.stdout.write(text);

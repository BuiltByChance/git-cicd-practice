const fs = require("node:fs");
const path = require("node:path");
const {createHash, randomUUID} = require("node:crypto");
const assert = require("node:assert/strict");

const input = path.join(__dirname, "release");
const digest = b => createHash("sha256").update(b).digest("hex");
const escape = s => s.replaceAll("&","&amp;").replaceAll("<","&lt;").replaceAll(">","&gt;");

function build() {
  process.env.FORCE_COLOR = "0";
  const {label} = require("../05-deps/label.cjs");
  const item = label({title:"Blue Sea, revised", id:17});
  assert.equal(item, "Blue Sea, revised [17]");
  const body = '<!doctype html><html lang="en"><meta charset="utf-8">' +
    '<title>Book 17</title><main><h1>' + escape(item) + '</h1></main></html>\n';
  fs.mkdirSync(input,{recursive:true});
  fs.writeFileSync(path.join(input,"index.html"), body);
  fs.writeFileSync(path.join(input,"SHA256SUMS"),digest(body)+"  index.html\n");
}

function check() {
  const bytes = fs.readFileSync(path.join(input,"index.html"));
  const manifest = fs.readFileSync(path.join(input,"SHA256SUMS"),"utf8");
  assert.equal(digest(bytes)+"  index.html\n",manifest,"artifact checksum mismatch");
  assert.ok(bytes.toString().includes("<h1>Blue Sea, revised [17]</h1>"));
  console.log("verified",digest(bytes));
  return bytes;
}

function promote(stage) {
  assert.ok(["preview","demo"].includes(stage));
  const bytes = check();
  const site = path.join(__dirname, "sandbox", stage);
  fs.mkdirSync(site,{recursive:true});
  const tmp = path.join(site, ".next-" + randomUUID());
  fs.writeFileSync(tmp, bytes, {flag:"wx"});
  fs.renameSync(tmp, path.join(site,"index.html"));
  const actual = fs.readFileSync(path.join(site,"index.html"));
  assert.equal(digest(actual),digest(bytes));
  console.log(stage, "ready", digest(actual));
}

if (require.main === module) {
  const command = process.argv[2];
  if (command === "build") build();
  else if (command === "check") check();
  else if (command === "promote") promote(process.argv[3]);
  else throw new Error("Use build, check, or promote preview|demo");
}

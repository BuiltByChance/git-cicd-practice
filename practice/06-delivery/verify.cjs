const {spawnSync} = require("node:child_process");
const path = require("node:path");
const os = require("node:os");
const fs = require("node:fs");
const assert = require("node:assert/strict");
const tmp = fs.mkdtempSync(path.join(os.tmpdir(),"shelf-release-"));
fs.copyFileSync(path.join(__dirname,"release.cjs"),path.join(tmp,"release.cjs"));
fs.cpSync(path.join(__dirname,"release"),path.join(tmp,"release"),{recursive:true});

function promote() {
  return spawnSync(process.execPath, ["release.cjs","promote","preview"],{cwd:tmp});
}
assert.equal(promote().status,0);
const live = path.join(tmp,"sandbox","preview","index.html");
const prev = fs.readFileSync(live);
fs.appendFileSync(path.join(tmp,"release","index.html"),"\nbroken copy\n");
const result = promote();
assert.notEqual(result.status,0);
assert.match(result.stderr.toString(),/artifact checksum mismatch/);
assert.deepEqual(fs.readFileSync(live),prev);
console.log("changed copy rejected, previous page intact");

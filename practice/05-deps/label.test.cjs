const {test} = require("node:test");
const assert = require("node:assert/strict");
const semver = require("semver");
const {label} = require("./label.cjs");

test("produce the agreed title", () => {
  const text = label({title:" Blue Sea, revised ", id:17});
  assert.ok(text.endsWith(" [17]"));
  assert.ok(text.includes("Blue Sea, revised"));
  assert.throws(() => label({title:"",id:17}), TypeError);
});

test("check dependency ranges", () => {
  for (const [v, range, ok] of [
    ["1.9.0","^1.2.3",true], ["2.0.0","^1.2.3",false],
    ["1.3.0","~1.2.3",false], ["0.3.0","^0.2.3",false],
    ["0.0.4","^0.0.3",false], ["1.4.0-beta.1","^1.2.3",false]
  ]) assert.equal(semver.satisfies(v, range), ok);
});

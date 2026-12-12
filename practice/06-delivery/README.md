# 06　只构建一次，把验过的页面送到两个目录

[← 上一章](../05-deps/README.md)　·　[专题首页](../../README.md)　·　[按词找练习](../index.md)　·　[本章自测](../quiz.md#quiz-06)　·　[下一章 →](../07-pipelines/README.md)

**验收目标**　能建立失败即停的流水线，区分持续集成、持续交付与持续部署，证明发布内容与测试内容一致。

**实测**　Bash 和 Node.js，校验构建结果、两份落地文件及故意改坏的副本。全程只写本地练习目录

<a id="learn-c0401"></a><a id="learn-c0402"></a><a id="learn-c0403"></a>

<details>
<summary>先修回顾与原始资料 · DevOps / 筒仓效应 / CI/CD 工具链</summary>

**DevOps**　开发、运维等角色共同承担交付和运行结果，通过自动化、测量、反馈与协作缩短从修改到验证的时间。

[AWS](https://aws.amazon.com/devops/what-is-devops/)

**筒仓效应（Silo Effect）**　团队按职能独立优化、信息与责任停留在边界内，容易把问题推迟到移交环节才暴露，增加等待和反复沟通。

[AWS](https://aws.amazon.com/devops/what-is-devops/)

**CI/CD 工具链**　把版本事件、构建、验证、制品保存和发布串联起来。CI 关注尽早集成，CD 可能指持续交付，也可能指持续部署。

[docs.gitlab.com](https://docs.gitlab.com/ci/)　·　[AWS](https://aws.amazon.com/devops/continuous-delivery/)

</details>

## 先给团队一张共同的验收单

开发说测试全绿，值班同学说页面还没有编号，打包同学只记得文件名是 index.html。三个人各有一部分记录，却无法回答同一个用户看到了什么。这就是筒仓效应在发布环节的具体表现。

约定每次交付共同记录四件事。开发给出提交号、锁文件和标题断言。构建环节生成可保留的文件及摘要。发布方记录复制到哪里、何时回读、结果与摘要是否一致。值班人员记录实际业务信号和可恢复的上一版。让失败证据能回到提交者，并把事故变成下一次的自动断言。DevOps 实践还包含协作、职责、反馈和持续改进，换一套流水线工具只解决了其中一部分。

<a id="learn-c0404"></a><a id="learn-c0405"></a><a id="learn-c0406"></a>

<details>
<summary>先修回顾与原始资料 · 持续集成 / 持续交付 / 持续部署</summary>

**持续集成（Continuous Integration / CI）**　频繁合并小批改动，通过自动构建与测试尽早验证改动能否和主线共同工作，快速把失败反馈给提交者。

[AWS](https://aws.amazon.com/devops/continuous-integration/)

**持续交付（Continuous Delivery）**　自动将通过检查的变更准备到随时可发布的状态。生产上线可以由人工或业务决策触发，发布过程本身应可重复。

[AWS](https://aws.amazon.com/devops/continuous-delivery/)

**持续部署（Continuous Deployment）**　每个满足自动化质量门槛的变更都自动进入生产环境，无需逐次等待人工批准。可先灰度，再按指标扩大范围。

[AWS](https://aws.amazon.com/devops/continuous-delivery/)　·　[docs.gitlab.com](https://docs.gitlab.com/administration/feature_flags/)

</details>

## 从本地命令开始

保留本章和相邻的 `05-deps` 目录。准备 Bash、Node.js 24 或 26、npm 11，进入本章。先预测如果测试失败，哪些文件不会更新。

```sh
bash ci.sh
node verify.cjs
node release.cjs promote preview
node release.cjs promote demo
```

| 阶段 | 失败应该停止什么 | 成功证据 |
| --- | --- | --- |
| 安装与测试 | 清单不一致或标题规则错误时不再构建 | npm 的两项测试都通过 |
| 构建与核验 | 文件损坏或书名缺字段时不再传递 | release 中有 index.html 和 SHA256SUMS |
| 预览 | 核验失败不替换当前页面 | sandbox/preview/index.html 中有书名、版次和编号 |
| 演示 | 只接收原来那份文件 | sandbox/demo 的页面与预览页摘要一致 |

**[ci.sh](ci.sh)**

```bash
#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
(
  cd ../05-deps
  npm ci --ignore-scripts --no-audit --no-fund
  npm test
)
node release.cjs build
node release.cjs check
```

持续集成的要点是频繁地合并小改动并快速验证。脚本把依赖安装、测试和构建变成可重复的检查。用隔离、干净的任务目录运行它。失败后即使旧 release 仍存在，也不能把目录存在当成这轮成功的证据。

## 页面何时真正变了

**[release.cjs](release.cjs)**

```js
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
```

build 从上一章的模块生成网页。`FORCE_COLOR` 设为零，避免把终端控制码写进 HTML。escape 只用于这里的 HTML 文本上下文。check 同时检查字节摘要和业务断言。promote 只接受两个练习目标，读取已核验的字节，在目的目录内先写临时文件，再重命名、回读。源码入口仍调用相同的脚本，但传递阶段无需安装 chalk，因为不会进入 build 分支。

本次样本的 SHA-256 为 `88cdc0ddc6c1e7088108b0d01a1c6fd766cf27f9fe7731d229907bb47934cc35`。修改标题后摘要应该变化。用 `sha256sum release/index.html sandbox/preview/index.html sandbox/demo/index.html` 比较，或在 PowerShell 用 `Get-FileHash`。单文件同目录替换不能自动解决多文件一致性、多个发布者并发或断电持久性。摘要和页面若同时被替换也可能校验通过，来源可信性还要靠受控的制品仓库和签名验证。

## 用一次破坏性输入检查保护逻辑

**[verify.cjs](verify.cjs)**

```js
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
```

程序先把发布脚本和产物复制到新的临时目录，成功发布一遍。它只改临时副本的内容，第二次执行必须返回非零，并且上一版页面逐字节不变。预期看到 `changed copy rejected, previous page intact`。若只断言失败退出而不读旧页面，可能漏掉「先覆盖再校验」的问题。

## 把操作改成发布决策

持续交付要求通过检查的候选版本随时可以发布，生产发布可由人作最终决定。持续部署让符合条件的变更自动进入生产，仍需健康检查、逐步放量和失败停止条件。本例只有本地演示，没有生产目标。上线和用户是否看见某功能也可由功能开关分开控制。参考 [AWS 的交付流程](https://aws.amazon.com/devops/continuous-delivery/)。

**回退练习**　在新的空目录 A 里保留本章的 `release.cjs` 与 `release/`。把 B 版标题改为另一组有效内容并更新业务断言，重新构建。预览 B。模拟 B 的验收失败，把 A 的 release 文件和配套检查逻辑恢复到本章工作副本，直接 promote 回同一个 preview，禁止重新 build。记录 A → B → A 的摘要和页面标题。若同时改变了数据库结构，还应另行验证旧应用能否读取新数据。

---

[← 上一章](../05-deps/README.md)　·　[专题首页](../../README.md)　·　[按词找练习](../index.md)　·　[本章自测](../quiz.md#quiz-06)　·　[下一章 →](../07-pipelines/README.md)

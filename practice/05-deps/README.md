# 05　从一行彩色书名追查七个 npm 包

[← 上一章](../04-git/README.md)　·　[从零学](../../learn/README.md)　·　[专题首页](../../README.md)　·　[按词找练习](../index.md)　·　[本章自测](../quiz.md#quiz-05)　·　[下一章 →](../06-delivery/README.md)

**验收目标**　能读依赖路径、预测版本范围、检查锁文件差异，并在不安装开发工具的情况下启动程序。

**实测**　Node.js 26.15.0、npm 11.20.0。在干净目录完成安装、两项测试、去掉开发依赖运行、锁文件不匹配后重装

<details>
<summary>本章文件 · 5 份</summary>

- [.gitignore](.gitignore)
- [label.cjs](label.cjs)
- [label.test.cjs](label.test.cjs)
- [package-lock.json](package-lock.json)
- [package.json](package.json)

</details>

<a id="learn-c0801"></a><a id="learn-c0802"></a><a id="learn-c0803"></a><a id="learn-c0804"></a>

**先读懂这一步**　[依赖管理](../../learn/dependency-management.md)　·　[第三方库](../../learn/third-party-library.md)　·　[直接依赖与传递依赖](../../learn/transitive-dependencies.md)　·　[运行时依赖与开发依赖](../../learn/production-dev-dependencies.md)

<details>
<summary>先修回顾与原始资料 · 依赖管理 / 第三方库 / 直接依赖与传递依赖 / 运行时依赖与开发依赖</summary>

**依赖管理（Dependency Management）**　依赖管理负责声明项目需要哪些外部组件、允许哪些版本、怎样解析间接依赖并重建安装结果。清单表达需求，包管理器计算实际依赖关系。

[maven.apache.org](https://maven.apache.org/guides/introduction/introduction-to-dependency-mechanism.html)　·　[docs.npmjs.com](https://docs.npmjs.com/cli/v11/commands/npm-ls/)　·　[独立练习](#try-c0801)

**第三方库（Third-party Library）**　第三方库是由项目之外的维护者提供、供程序调用的可复用代码。一个包可以分发库，也可以只是命令行工具。选用时要核对公开接口、运行环境和维护状况。

[docs.npmjs.com](https://docs.npmjs.com/about-packages-and-modules/)　·　[GitHub Docs](https://docs.github.com/en/code-security/concepts/supply-chain-security/dependency-graph)　·　[独立练习](#try-c0802)

**直接依赖与传递依赖（Direct / Transitive Dependencies）**　项目自己声明的组件是直接依赖，由这些组件继续引入的包是传递依赖。依赖关系构成有向图，同一个包可能经由多条路径被引入。

[GitHub Docs](https://docs.github.com/en/code-security/concepts/supply-chain-security/dependency-graph)　·　[docs.npmjs.com](https://docs.npmjs.com/cli/v11/commands/npm-explain/)　·　[独立练习](#try-c0803)

**运行时依赖与开发依赖（dependencies / devDependencies）**　在 npm 应用中，运行阶段需要的包通常放入 `dependencies`，仅构建、测试或检查代码时使用的包通常列入 `devDependencies`。

[docs.npmjs.com · 1](https://docs.npmjs.com/specifying-dependencies-and-devdependencies-in-a-package-json-file/)　·　[docs.npmjs.com · 2](https://docs.npmjs.com/cli/v11/commands/npm-ci/)　·　[独立练习](#try-c0804)

</details>

## 先问一行代码需要谁

书名格式由自己维护，终端颜色交给第三方库 chalk，版本区间的断言交给测试用的 semver。拿到一个新库时，先确认它解决的具体问题、入口模块格式、支持的运行时和授权条款，再用测试约束自己依赖的行为。这里明确选 chalk 4 来配合 CommonJS。升级到新主版本前先查 [chalk 的模块说明](https://github.com/chalk/chalk)。

在本目录准备 Node.js 24 或 26 与 npm 11。使用仓库附带的 [package-lock.json](package-lock.json)。先检查清单，再装依赖。`npm ci` 会移除项目现有的 node_modules，请只在练习副本执行。

**[package.json](package.json)**

```json
{
  "name": "book-label-lab",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "start": "node label.cjs",
    "test": "node --test label.test.cjs"
  },
  "dependencies": {
    "chalk": "^4.1.2"
  },
  "devDependencies": {
    "semver": "~7.7.3"
  }
}
```

```sh
node --version
npm --version
npm ci --ignore-scripts --no-audit --no-fund
npm ls --depth=0
npm ls --all
npm explain color-name
npm start
npm test
```

这里选定的包无需第三方安装脚本。`--ignore-scripts` 用于本次安装，某些含原生构建步骤的项目需要单独审查。`npm start` 输出 `Blue Sea, revised [17]`。终端可能有颜色，重定向后通常没有。`npm ls` 展示依赖树，`npm explain` 从已安装包反查谁需要它。

**[label.cjs](label.cjs)**

```js
const chalk = require("chalk");

function label(book) {
  if (!Number.isInteger(book.id) || book.id <= 0 || !book.title?.trim()) {
    throw new TypeError("invalid book");
  }
  return chalk.blue(book.title.trim()) + " [" + book.id + "]";
}
module.exports = {label};
if (require.main === module) console.log(label({title:"Blue Sea, revised", id:17}));
```

直接依赖是本项目清单里声明的包。开发或运行用途是另一个维度。实测 chalk 4.1.2 是直接运行依赖，semver 7.7.4 是直接开发依赖。沿着 chalk → ansi-styles → color-convert → color-name 可以找到最后一个包的来源。即便 npm 把传递依赖提升到了顶层，也不要让业务代码依靠偶然的物理位置。如果业务直接引入 color-name，就要在自己的清单中声明它。

<a id="learn-c0805"></a><a id="learn-c0806"></a>

**先读懂这一步**　[语义化版本与版本范围](../../learn/semver.md)　·　[锁文件](../../learn/lockfile.md)

<details>
<summary>先修回顾与原始资料 · 语义化版本与版本范围 / 锁文件</summary>

**语义化版本与版本范围（SemVer）**　语义化版本通过主版本、次版本和修订号表达公开接口的兼容性变化。npm 的范围语法进一步规定安装时允许选择哪些版本。

[semver.org](https://semver.org/lang/zh-CN/)　·　[npm/node-semver](https://github.com/npm/node-semver)　·　[独立练习](#try-c0805)

**锁文件（Lockfile）**　npm 的 `package-lock.json` 记录实际解析出的依赖树，包括直接和间接包的具体版本等信息。将它与清单一起提交，团队就能审阅版本变化并复现安装。

[docs.npmjs.com · 1](https://docs.npmjs.com/cli/v11/configuring-npm/package-lock-json/)　·　[docs.npmjs.com · 2](https://docs.npmjs.com/cli/v11/commands/npm-ci/)　·　[独立练习](#try-c0806)

</details>

## 先判断能否安装，再解释为什么选中了这个版本

SemVer 描述主、次、修订三个数以及预发布和构建信息。稳定公共接口的不兼容变更提升主版本，向后兼容的功能增加提升次版本，兼容修复提升修订版本。0.x 期间接口尚可能变化。`^` 和 `~` 如何解读要看生态的范围规则。见 [SemVer 规范](https://semver.org/lang/zh-CN/) 和 [npm 使用的区间实现](https://github.com/npm/node-semver)。

| 清单写法 | 对普通稳定版本的区间 | 恰好不能选的例子 |
| --- | --- | --- |
| `^1.2.3` | `>=1.2.3 <2.0.0` | 2.0.0 |
| `~1.2.3` | `>=1.2.3 <1.3.0` | 1.3.0 |
| `^0.2.3` | `>=0.2.3 <0.3.0` | 0.3.0 |
| `^0.0.3` | `>=0.0.3 <0.0.4` | 0.0.4 |

预发布默认还受额外匹配限制。运行下面的测试验证 `1.4.0-beta.1` 对 `^1.2.3` 的结果。区间表达允许选择的集合，锁文件记录实际解析的版本、来源、完整性数据和依赖关系。仅有锁文件还不足以固定 Node 版本、系统 ABI、环境变量和安装选项。

**[label.test.cjs](label.test.cjs)**

```js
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
```

## 两次故障实验

**只带运行依赖**　执行以下三行。运行时应正常打印书名，最后一行应输出 false，说明项目下没有安装 semver。测试需要开发依赖，之后用完整的 ci 恢复。若运行时就缺包，检查它是否被放进 devDependencies 或来自工作区的偶然提升。

```sh
npm ci --omit=dev --ignore-scripts --no-audit --no-fund
npm start
node -p "require('node:fs').existsSync('node_modules/semver')"
```

**故意让清单失配**　在副本里只把 `"semver": "~7.7.3"` 改为 `"semver": "7.7.3"`，保留锁文件里原来的 7.7.4。再运行 `npm ci --ignore-scripts --no-audit --no-fund`。实测 npm 报 EUSAGE，指出已锁定 7.7.4 不满足 7.7.3。若只看到 ENOTCACHED，先检查仓库连接或本地元数据缓存，不能把下载失败当成锁冲突。恢复 `~7.7.3` 后重新 ci 并测试。若升级是有意的，在开发分支用 npm install 更新锁定结果，审查两份清单的差异，提交后在空目录重复 ci。

**独立改写**　让 label 拒绝空白字符串、零、负数、小数编号，再加入编号为 1 的成功用例。测试颜色时分别在有色和无色环境执行，不要依赖终端恰好有某种配置。目标是完整安装时所有测试通过，省略开发依赖时仍可运行。

## 分项练习

先合上示例，完成下列改写或推演，再展开核对。每次保留一份能证明结果的记录，例如测试输出、前后对照或时序图。

<a id="try-c0801"></a>

### 依赖管理（Dependency Management）

在新目录从依赖清单与锁文件恢复本项目。写下另外三项复现实验还依赖的条件。

<details>
<summary>核对做法与结果</summary>

核对 Node 和 npm 版本、依赖源可用性及影响解析与脚本的选项。运行 npm ci、npm test、npm start。用 npm ls 留下实际版本证据，不能只比清单内容。

[回看讲解](#learn-c0801)

</details>

<a id="try-c0802"></a>

### 第三方库（Third-party Library）

给 chalk 写一个替换方案。去掉颜色后哪些行为必须保持不变？

<details>
<summary>核对做法与结果</summary>

调用边界集中在 label，明确标题去空格、编号格式和无效输入错误。用无色环境与原库分别跑断言。核对候选库的模块格式、维护状态、许可与依赖数量再作选择。

[回看讲解](#learn-c0802)

</details>

<a id="try-c0803"></a>

### 直接依赖与传递依赖（Direct / Transitive Dependencies）

从 color-name 倒推到根清单，写出每一层。若业务开始直接调用它，清单要怎么变？

<details>
<summary>核对做法与结果</summary>

npm explain 会得到 color-name ← color-convert ← ansi-styles ← chalk ← 本项目。业务直接导入时要自行声明并更新锁。顶层恰好能找到包不构成稳定接口。

[回看讲解](#learn-c0803)

</details>

<a id="try-c0804"></a>

### 运行时依赖与开发依赖（dependencies / devDependencies）

执行省略开发依赖的干净安装，为什么 label 应能运行而测试缺少工具？

<details>
<summary>核对做法与结果</summary>

chalk 位于 dependencies，semver 只被版本测试使用。检查项目的 node_modules/semver 已不存在，再运行 npm start。最后恢复完整 ci 并执行测试。不要用开发机的全局模块代替声明。

[回看讲解](#learn-c0804)

</details>

<a id="try-c0805"></a>

### 语义化版本与版本范围（SemVer）

判断 0.2.9、0.3.0 能否匹配 ^0.2.3，1.3.0 能否匹配 ~1.2.3。再试 1.4.0-beta.1 与 ^1.2.3。

<details>
<summary>核对做法与结果</summary>

按 npm 的 semver.satisfies 验证，应为真、假、假、假。分别解释首个非零位、波浪号限制次版本和默认预发布规则。SemVer 规范与包管理器的区间语法各管一层。

[回看讲解](#learn-c0805)

</details>

<a id="try-c0806"></a>

### 锁文件（Lockfile）

根清单只改成精确 semver 7.7.3，锁仍是 7.7.4。先让 ci 拒绝，再恢复两者一致。

<details>
<summary>核对做法与结果</summary>

确认错误指出锁内版本无法满足清单。撤销无意修改后重跑，或在升级分支正常安装并审查锁差异。不要手改 integrity 或在 CI 中忽略冲突。检查测试与运行都通过。

[回看讲解](#learn-c0806)

</details>

---

[← 上一章](../04-git/README.md)　·　[从零学](../../learn/README.md)　·　[专题首页](../../README.md)　·　[按词找练习](../index.md)　·　[本章自测](../quiz.md#quiz-05)　·　[下一章 →](../06-delivery/README.md)

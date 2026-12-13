# 锁文件，清单允许多个版本，另一台电脑怎样拿到这一次的组合

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/05-deps/README.md)　·　[独立练习](../practice/05-deps/README.md#try-c0806)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[打开终端、进入目录、读命令、停止服务](basics/terminal.md)　·　[Node.js、npm、模块和 import](basics/modules.md)　·　[Node.js 进程、Map、require 与导出](basics/node-data.md)　·　[配置文件、缩进、环境变量与占位符](basics/config.md)

**需要时回看**　[语义化版本与版本范围](semver.md)　·　[直接依赖与传递依赖](transitive-dependencies.md)

清单说「允许 7.7.3 及某些更新版」，第一次装到 7.7.4。下周其他人安装时，怎样才能重建已经测过的组合？npm 用 package-lock.json 记录解析结果，里面不仅有你直接选的两个包，还包括依赖树中实际要用的其他包。

## 在文件中找到三种看起来像版本的数字

从配套 05-deps 复制一份全新副本。先看 package.json 的 `version: "1.0.0"`，它说的是当前书目项目。接着看锁文件。

| 位置 | 本例值 | 怎样解释 |
| --- | --- | --- |
| 顶层 lockfileVersion | 3 | 锁文件格式 |
| packages 中空名字的根项目，devDependencies.semver | ~7.7.3 | 允许的范围 |
| packages 中 node_modules/semver 的 version | 7.7.4 | 选中的实际版本 |
| 同一包的 resolved 与 integrity | 下载地址和摘要信息 | 从哪里取得，怎样核对包内容 |

## 不用肉眼翻，直接读出结果

新建 `locked.cjs`，用 `node locked.cjs` 运行。它只读取同一目录下两份 JSON，即使尚未安装依赖也能先看。

```js
const plan = require("./package.json");
const lock = require("./package-lock.json");

console.log(plan.devDependencies.semver);
console.log(lock.packages[""].devDependencies.semver);
console.log(lock.packages["node_modules/semver"].version);
console.log(lock.packages["node_modules/chalk"].version);
```

`require("./...")` 读取相对文件。点号访问普通名字，方括号用字符串作键。空字符串和包含斜杠的名字都可以这样取。应依次出现两次 ~7.7.3、一次 7.7.4、一次 4.1.2。若结果不同，先确认用的是配套锁文件，之前的练习有没有更新过它。

## 故意制造一次不一致

使用 npm 11。以下命令仅在 05-deps 单独练习副本运行，ci 会重建 node_modules。

```bash
npm ci --ignore-scripts --no-audit --no-fund
npm test
```

基线应通过。现在只改 package.json，把 `"semver": "~7.7.3"` 的波浪号去掉，保存成 `"semver": "7.7.3"`。保持 lock 文件不动，再执行上面的第一条。没有范围符号后，你要求恰好 7.7.3，锁定的 7.7.4 不符合。应看到清单与锁文件不一致的报错，例如 EUSAGE。若出现的是下载超时，应先处理网络，区分失败原因。

把波浪号补回去，再执行两条命令恢复。若这是正式的有意变更，应由维护者在开发分支运行适当的 npm install，检查两份文件的差异，验证功能后一起提交。不要在交付时临时改锁文件来绕过校验。

## 还能有哪些差异

同一份锁文件没有把操作系统、CPU 架构、Node 版本、环境变量、安装参数或外部服务状态一并固定。带平台条件的依赖可能有不同安装结果。integrity 能检查下载内容和锁定的摘要是否一致，不能替你判断依赖的功能、维护状况或适用性。

<details>
<summary>练习　有人只把范围从 ~7.7.3 改成 ^7.7.3，ci 就一定会因为字符串不相同而失败吗？</summary>

不能仅凭两个范围文本不同推断必然失败。此时 7.7.4 仍符合新范围，要看包管理器对实际依赖树的一致性检查。上面的故障实验特意改成不接受锁定版本的精确值。即使某次安装通过，扩大可接受范围也意味着未来更新集合变大，仍需审查该变化。

</details>

## 换个情况，自己判断

清单写 &#126;7.7.3，锁文件记录 7.7.4。两者一致，想在新目录重建测过的版本组合。哪种预期合理？

- **A**　用 npm ci 按锁文件装 7.7.4
- **B**　只要有波浪号就必定安装 7.7.3
- **C**　先删锁文件再安装，才能保证得到上一次的确切版本

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 A。** 范围允许多个补丁版，锁文件记录这次选定的版本。还需匹配工具、平台和影响安装的配置。

**如果你选了 B**　7.7.3 是下界，该范围同样允许 7.7.4。

**如果你选了 C**　删除锁文件会移除上次解析结果，重新选择的组合可能变化。

</details>

---

**继续动手**　[从一行彩色书名追查七个 npm 包](../practice/05-deps/README.md)　·　[独立完成一道变式](../practice/05-deps/README.md#try-c0806)

**原始资料**　[docs.npmjs.com · 1](https://docs.npmjs.com/cli/v11/configuring-npm/package-lock-json/)　·　[docs.npmjs.com · 2](https://docs.npmjs.com/cli/v11/commands/npm-ci/)

[← 语义化版本与版本范围](semver.md)　·　[专题目录](README.md)　·　[DevOps →](devops.md)

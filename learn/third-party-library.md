# 第三方库，把书名格式化和终端着色分开

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/05-deps/README.md)　·　[独立练习](../practice/05-deps/README.md#try-c0802)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[打开终端、进入目录、读命令、停止服务](basics/terminal.md)　·　[Node.js、npm、模块和 import](basics/modules.md)　·　[Node.js 进程、Map、require 与导出](basics/node-data.md)　·　[配置文件、缩进、环境变量与占位符](basics/config.md)

**需要时回看**　[依赖管理](dependency-management.md)

期望输出 `Blue Sea [17]`。书名两端要去空格，编号放在方括号里。至于终端能不能显示蓝色、该插入什么控制字符，交给别人维护的 chalk 库。

**库**提供可供程序调用的功能。这里相对于你自己写的项目，chalk 是第三方库。Node 内置的 `node:assert/strict` 随运行环境提供，`./label.cjs` 是同项目中的文件。三者都可以用 require 读取，来源却不同。

## 先不着色，单独写格式

在配套 05-deps 的练习副本中新建 `plain.cjs`，执行 `node plain.cjs`。

```js
function label(book) {
  const title = book.title.trim();
  return title + " [" + book.id + "]";
}
console.log(label({title:"  Blue Sea  ", id:17}));
```

`book` 是调用时传入的对象。`book.title` 取得文字，`trim()` 返回去掉首尾空白的新字符串。`+` 遇到字符串时进行拼接，数字 17 也会转为文字。`return` 把结果交回调用方，`console.log` 让你在终端看见它。

## 再换成第三方库

按上一课完成安装。在同目录另建 `paint.cjs` 并运行 `node paint.cjs`。`.cjs` 告诉 Node 这里使用 CommonJS 模块写法。这个练习锁定 chalk 第 4 版。

```js
const chalk = require("chalk");

function label(book) {
  const title = book.title.trim();
  return chalk.blue(title) + " [" + book.id + "]";
}
console.log(label({title:"  Blue Sea  ", id:17}));
```

`require` 按包名找到模块并取得它导出的值。`chalk.blue` 是库提供的函数，参数为书名，返回用于终端显示的字符串。括号外才拼编号，所以业务规则仍由我们控制。在支持颜色并启用颜色输出的环境中，书名可能显示为蓝色。重定向输出时颜色可能消失，这本身不代表函数没调用。

## 走到真实的 label.cjs

程序先检查编号是不是正整数，以及标题是否含有可用内容。读到 `!Number.isInteger(book.id) || book.id <= 0` 时，先读内部的「是整数」，加 `!` 变「不是整数」，与后面的「小于或等于零」任选一个成立就拒绝。`book.title?.trim()` 让 title 缺失时不继续访问 trim。若 title 是没有 trim 方法的数字，仍会出错。完善的输入校验可以先检查它是不是字符串。

`module.exports = {label}` 把函数放进对外提供的对象。`require.main === module` 判断本文件是否作为 Node 程序的直接入口启动。这样测试文件只引入函数时，不会自动运行示范打印。

## 怎么知道库的行为符合预期

在 05-deps 新建 `check-label.cjs`，执行 `node check-label.cjs`。

```js
const assert = require("node:assert/strict");
const { label } = require("./label.cjs");

const text = label({title:" Blue Sea ", id:17});
assert.ok(text.includes("Blue Sea"));
assert.ok(text.endsWith(" [17]"));
assert.throws(() => label({title:"   ", id:17}), TypeError);
console.log("ok");
```

`{ label }` 取出同名属性。`includes` 检查子串，`endsWith` 检查结尾。`throws` 要的是「调用时应该报错的函数」，所以传入箭头函数，先别自己执行。运行结束应显示 ok。

<details>
<summary>练习　如果把 chalk.blue 的括号扩大到整行，哪项测试可能受终端差异影响？</summary>

着色启用时，整行末尾可能带恢复颜色的控制序列，`endsWith(" [17]")` 就可能不成立。可以在独立进程分别强制启用、关闭颜色，检查可见内容与原始字符串是否符合各自要求。升级 chalk 时还要核对模块格式和 Node 版本，不能只改数字再假定所有入口一致。

</details>

[chalk 4 的项目文档](https://github.com/chalk/chalk/tree/v4.1.2)　·　[Node.js 模块](https://nodejs.org/api/modules.html)　·　[断言工具](https://nodejs.org/api/assert.html)

## 换个情况，自己判断

书名需要去掉首尾空格、补编号，最后在支持颜色的终端中显示蓝色。想在以后换掉着色库时少改业务代码，怎样分工？

- **A**　只测试终端里是不是蓝色，跳过书名和编号的检查
- **B**　先由自己的函数生成普通书名和编号，在输出处调用着色库
- **C**　把编号和去空格的自定义规则直接写进下载来的库文件里

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 B。** 格式规则保持独立，就能用普通字符串验证结果。着色库只负责最后怎样显示。

**如果你选了 A**　颜色正确不能证明编号、空格和文字符合要求，还要验证业务输出。

**如果你选了 C**　重新安装可能覆盖手工修改，升级也难看出哪些变化来自自己的业务。

</details>

---

**继续动手**　[从一行彩色书名追查七个 npm 包](../practice/05-deps/README.md)　·　[独立完成一道变式](../practice/05-deps/README.md#try-c0802)

**原始资料**　[docs.npmjs.com](https://docs.npmjs.com/about-packages-and-modules/)　·　[GitHub Docs](https://docs.github.com/en/code-security/concepts/supply-chain-security/dependency-graph)

[← 依赖管理](dependency-management.md)　·　[专题目录](README.md)　·　[直接依赖与传递依赖 →](transitive-dependencies.md)

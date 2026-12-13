# 运行依赖与开发依赖，为什么能启动却跑不了测试

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/05-deps/README.md)　·　[独立练习](../practice/05-deps/README.md#try-c0804)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[打开终端、进入目录、读命令、停止服务](basics/terminal.md)　·　[Node.js、npm、模块和 import](basics/modules.md)　·　[Node.js 进程、Map、require 与导出](basics/node-data.md)　·　[配置文件、缩进、环境变量与占位符](basics/config.md)

**需要时回看**　[直接依赖与传递依赖](transitive-dependencies.md)

书名程序启动时用 chalk，测试版本范围时才用 semver。把两者分开，能让只需要运行应用的环境少装一部分工具。判断的关键是具体在哪一步需要它。

## 两个分类问题要分开问

| 包 | 谁需要它 | 最终执行 label.cjs 需要它吗 |
| --- | --- | --- |
| chalk | 业务程序直接调用 | 需要 |
| ansi-styles | chalk 的内部依赖 | 本例的运行依赖树包含它 |
| semver | 测试程序直接调用 | 这份运行程序不使用它 |

打开 05-deps 的 package.json。`dependencies` 存放该包正常运行所需的依赖声明，`devDependencies` 通常是本项目开发、测试、构建时才需的工具。两个字段下都是包名与版本范围的对应关系。semver 可以同时是直接依赖和开发依赖。

## 用完整环境建立对照

准备 Node.js 24 或 26 与 npm 11。以下安装会重建 node_modules，只在全新的 05-deps 练习副本中操作。先运行第一组。

```bash
npm ci --include=dev --ignore-scripts --no-audit --no-fund
npm test
npm start
node -p "require('node:fs').existsSync('node_modules/semver')"
```

`--include=dev` 明确包含开发包。`node -p` 计算后面的 JavaScript 表达式并打印结果。`node:fs` 是 Node 的文件系统模块。`existsSync` 检查指定路径是否存在，这次应为 true。测试成功，程序也能打印标题。

## 再观察只装运行依赖的结果

```bash
npm ci --omit=dev --ignore-scripts --no-audit --no-fund
npm start
node -p "require('node:fs').existsSync('node_modules/semver')"
npm ls --omit=dev --depth=0
```

`--omit=dev` 让只在开发阶段需要的包不装到本次磁盘树。项目仍能用 chalk 打印标题。第三条应为 false，最后一条看到直接运行依赖 chalk。锁文件里仍写有 semver，省略本次安装没有抹去项目对它的声明。

此时尝试 `npm test`，在没有额外查找路径和上层依赖的干净环境里会找不到 semver。若居然能运行，检查 `node -p "require.resolve('semver')"` 给出的实际位置，可能借到了外部目录的包。完成后重新运行第一组命令恢复环境。

## 部署时先弄清交付的东西

如果服务器直接执行这份 label.cjs，它需要能解析到 chalk。如果构建机先用 chalk 生成一张静态 HTML 页面，最后只把 HTML 放到静态服务器，浏览器拿到的文件无需再次加载 Node 的 chalk。下一组实作正好验证这个区别。构建阶段仍需安装完成构建所用的包。

<details>
<summary>练习　把测试脚本搬进应用启动过程，semver 的分类还可以原样保留吗？</summary>

如果应用启动时确实要加载 semver，就必须保证运行环境提供它，通常要改成运行依赖。更常见的安排是把验证留在交付前，在启动时只做确实必要的检查。判断依据是各阶段实际执行的代码路径。

</details>

## 换个情况，自己判断

服务器只安装运行时依赖。程序可以启动，测试却提示缺少专门比较版本的 semver，且应用本身不使用它。怎样安排？

- **A**　把应用启动时必需的包也都挪到开发依赖里
- **B**　程序能启动就已经证明所有自动测试通过
- **C**　测试时装开发依赖，运行时按需精简

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 C。** 一个包是否必需取决于正在执行的任务。这里 semver 服务测试，生产程序运行时不需要它。

**如果你选了 A**　运行环境会遗漏这些包，原本能启动的应用可能直接报错。

**如果你选了 B**　启动只能覆盖部分运行路径，比较版本的测试目前还没能执行。

</details>

---

**继续动手**　[从一行彩色书名追查七个 npm 包](../practice/05-deps/README.md)　·　[独立完成一道变式](../practice/05-deps/README.md#try-c0804)

**原始资料**　[docs.npmjs.com · 1](https://docs.npmjs.com/specifying-dependencies-and-devdependencies-in-a-package-json-file/)　·　[docs.npmjs.com · 2](https://docs.npmjs.com/cli/v11/commands/npm-ci/)

[← 直接依赖与传递依赖](transitive-dependencies.md)　·　[专题目录](README.md)　·　[语义化版本与版本范围 →](semver.md)

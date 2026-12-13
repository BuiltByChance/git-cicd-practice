# 直接依赖与传递依赖，只写两个名字为什么装来七个包

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/05-deps/README.md)　·　[独立练习](../practice/05-deps/README.md#try-c0803)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[打开终端、进入目录、读命令、停止服务](basics/terminal.md)　·　[Node.js、npm、模块和 import](basics/modules.md)　·　[Node.js 进程、Map、require 与导出](basics/node-data.md)　·　[配置文件、缩进、环境变量与占位符](basics/config.md)

**需要时回看**　[第三方库](third-party-library.md)

打开 package.json，直接声明的包只有 chalk 和 semver。安装完成后展开 node_modules，会看到一些从没亲手写过的名字。它们怎么来的？

## 先把「需要」画成一棵树

在 05-deps 的全新练习副本按依赖管理课安装后执行下面的命令。

```bash
npm ls --depth=0
npm ls --all
npm explain color-name
```

`ls` 从当前项目出发看它需要哪些包。`--depth=0` 只显示直接层，`--all` 展开依赖关系。`explain` 反方向回答「为什么特定包出现在这里」。这份锁文件对应的简化关系如下，每向右缩进一级就多经过一次依赖。

```text
book-label-lab
  chalk 4.1.2
    ansi-styles 4.3.0
      color-convert 2.0.1
        color-name 1.1.4
    supports-color 7.2.0
      has-flag 4.0.0
  semver 7.7.4
```

当前项目自己声明的包叫**直接依赖**。chalk 为了自己的功能又需要 ansi-styles、supports-color。沿着这些关系间接需要的包叫**传递依赖**。对本项目而言 color-name 是传递依赖，对 color-convert 而言它是直接依赖。「直接」取决于你站在哪一个项目看。

## 在真实文件里逐层核对

打开 package-lock.json，找到 `"node_modules/chalk"` 对象，查看它的 dependencies。再找 `"node_modules/ansi-styles"`，接着追 color-convert。最后在它的 dependencies 中找到 color-name。这个过程能解释为什么 npm explain 不只是报一个版本号，还会列出通往当前项目的关系。

若某个包没有一层层嵌套在磁盘目录里，也不代表它就是直接依赖。npm 可以把多个地方都能复用的版本安排到较高层的 node_modules 中。判断依赖关系时，要看清单和逻辑树。不同分支需要不兼容的版本时，树里也可能有同名包的多份版本。

## 能直接写 require("color-name") 吗

此刻它可能正好能被找到。如果明天升级 chalk，更换了内部实现，这个碰巧出现的包就可能消失。一旦业务代码要直接使用某个外部包，就应该在自己的清单中为它声明合适的版本，并测试实际调用。

<details>
<summary>练习　项目移除 chalk 后，哪些包可能一起消失？semver 会怎样？</summary>

在这份小项目里，ansi-styles、color-convert、color-name、supports-color 和 has-flag 的路径都经过 chalk。若没有其他需要它们的路径，重新解析安装后就不再需要这五个包。semver 是本项目直接声明的开发依赖，仍然保留。更大的项目要先看所有路径，不能仅凭第一条路径判断。

</details>

## 换个情况，自己判断

项目只声明 A，A 需要 B。安装后当前能找到 B，今天自己的源码也开始直接导入 B。更可靠的做法是什么？

- **A**　只要现在能找到 B，今后任何一版 A 都保证让项目继续找到它
- **B**　在自己的项目里也明确声明对 B 的直接依赖
- **C**　删掉 A，只留下 B，就一定还能调用 A 的功能

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 B。** 现在本项目代码直接使用它。A 未来可能移除、升级 B 或改变安装位置，不应靠偶然出现的传递依赖。

**如果你选了 A**　A 的实现依赖可以变化。当前目录结构不能替自己的项目作长期承诺。

**如果你选了 C**　依赖关系是 A 需要 B，反过来并不保证 B 提供 A 的接口。

</details>

---

**继续动手**　[从一行彩色书名追查七个 npm 包](../practice/05-deps/README.md)　·　[独立完成一道变式](../practice/05-deps/README.md#try-c0803)

**原始资料**　[GitHub Docs](https://docs.github.com/en/code-security/concepts/supply-chain-security/dependency-graph)　·　[docs.npmjs.com](https://docs.npmjs.com/cli/v11/commands/npm-explain/)

[← 第三方库](third-party-library.md)　·　[专题目录](README.md)　·　[运行时依赖与开发依赖 →](production-dev-dependencies.md)

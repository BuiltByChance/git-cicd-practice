# 依赖管理，别人发来的项目为什么不能直接运行

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/05-deps/README.md)　·　[独立练习](../practice/05-deps/README.md#try-c0801)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[打开终端、进入目录、读命令、停止服务](basics/terminal.md)　·　[Node.js、npm、模块和 import](basics/modules.md)　·　[Node.js 进程、Map、require 与导出](basics/node-data.md)　·　[配置文件、缩进、环境变量与占位符](basics/config.md)

收到一份书目程序，只有几个源码文件。你运行它，终端提示找不到 chalk。作者却能正常打印书名。先看文件最上面的 `require("chalk")`。这句话要求运行环境提供另一份代码。

程序要正常开发、构建或运行，所依赖的其他软件叫**依赖**。确定需要哪些包、用什么版本、怎样安装和更新、如何让另一台电脑也拿到相容组合，就是依赖管理要解决的问题。下面以 Node.js 的包管理工具 npm 做一次完整练习。

## 先识别四样东西

打开配套 05-deps，暂时不用阅读所有代码。

| 名称 | 谁提供 | 要看什么 |
| --- | --- | --- |
| label.cjs | 程序作者 | 应用实际调用哪些模块 |
| package.json | 项目维护者 | 命令、包名、允许的版本范围 |
| package-lock.json | 通常由 npm 生成 | 这次实际选到的版本及依赖关系 |
| node_modules | 安装后出现的目录 | 本机可以加载的包文件 |

一个包可以提供一个或多个供其他代码使用的模块。在其他语言里会遇到不同的工具，例如 Java 的 Maven 读取 pom.xml，Python 也有自己的依赖声明与安装方法。以下选项属于 npm。

## 从一份干净副本跑起来

准备 Node.js 24 或 26 与 npm 11。把 05-deps 复制到新的练习目录，连同两份 JSON 一起保留。打开终端进入这里。下列命令会安装发布到包仓库的依赖，首次一般需要网络。`npm ci` 会移除当前项目中已有的 node_modules，务必仅在自己的练习副本做。

```bash
node --version
npm --version
npm ci --ignore-scripts --no-audit --no-fund
npm ls --depth=0
npm start
npm test
```

`ci` 在这里是 npm 的干净安装命令。它检查清单和锁文件是否一致，根据锁定结果准备依赖。`--ignore-scripts` 让这一次安装跳过安装脚本，本项目选的包适用。有些工程需要专门的构建脚本，不可机械套用。后两个选项关闭此次安装的自动审计和资助提示，不等于已经完成依赖审查。

`npm ls --depth=0` 只看当前项目直接声明的包，预期见到 chalk 4.1.2 和 semver 7.7.4。`npm start` 会打印 `Blue Sea, revised [17]`。`npm test` 应有两项测试通过。

## 命令为什么知道要运行哪份文件

找 package.json 里的这一段。

```json
"scripts": {
  "start": "node label.cjs",
  "test": "node --test label.test.cjs"
}
```

这是大对象中的一个字段，单独复制出来还不是完整 JSON。`scripts` 把短名字映射成命令。输入 `npm start` 相当于按清单启动程序。输入 `npm test` 则让 Node 的测试运行器读测试文件。安装依赖、启动应用、验证行为是三个不同动作，看到第一步完成不代表后两步也通过。

## 根据报错找层次

- 找不到 node 或 npm。先确认工具可用并重开终端。
- 提示 package.json 不存在。查看当前目录，确认没有站在练习仓库的上一级。
- ci 提示清单和锁文件不一致。先比较这两份文件从哪一版来的，不要直接删除锁文件。
- 转入 label.cjs 后提示找不到模块。确认是否安装成功、是否省略了某类包以及模块名是否正确。

<details>
<summary>练习　想增加一条快速检查，只输出当前 Node 版本。要改哪个文件，是否需要新安装一个包？</summary>

在 package.json 的 scripts 对象中再增加 `"runtime": "node --version"`，注意与上一对字段之间加逗号，最后一对后不留逗号。运行 `npm run runtime`。它调用已有的 node，无需新增依赖。若出现 JSON 解析失败，先看双引号、逗号和花括号是否成对。

</details>

## 换个情况，自己判断

同学从源码压缩包运行脚本，提示找不到 chalk。作者机器上已经装过。怎样让下一位读者也能复现？

- **A**　只在作者电脑上安装新版本的工具链
- **B**　附上依赖清单、锁文件和安装步骤
- **C**　只在说明中列出程序运行时需要的内存

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 B。** 项目需要把依赖名称、版本选择和安装方式一起交代清楚，别人才能在自己的目录准备好它们。

**如果你选了 A**　两台机器的文件环境不同，作者本地已有的包不会随源码压缩包自动出现在同学电脑上。

**如果你选了 C**　机器容量符合要求也不会自动获得缺少的库。需要给出依赖选择和获取方式。

</details>

---

**继续动手**　[从一行彩色书名追查七个 npm 包](../practice/05-deps/README.md)　·　[独立完成一道变式](../practice/05-deps/README.md#try-c0801)

**原始资料**　[maven.apache.org](https://maven.apache.org/guides/introduction/introduction-to-dependency-mechanism.html)　·　[docs.npmjs.com](https://docs.npmjs.com/cli/v11/commands/npm-ls/)

[← Linus Torvalds](linus-torvalds.md)　·　[专题目录](README.md)　·　[第三方库 →](third-party-library.md)

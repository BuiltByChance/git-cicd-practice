# CI/CD 工具链，把五条命令连成一条可检查的流程

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/06-delivery/README.md)　·　[独立练习](../practice/06-delivery/README.md#try-c0403)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[打开终端、进入目录、读命令、停止服务](basics/terminal.md)　·　[Node.js、npm、模块和 import](basics/modules.md)　·　[Node.js 进程、Map、require 与导出](basics/node-data.md)　·　[配置文件、缩进、环境变量与占位符](basics/config.md)

**需要时回看**　[DevOps](devops.md)　·　[锁文件](lockfile.md)

发布书目页前，要安装相同依赖、执行测试、生成 HTML、检查结果，再把它放到预览位置。若每次靠人回忆步骤，容易漏检或者拿错文件。可以先让每条命令具有明确的输入、输出和失败信号，再交给自动化平台安排执行。

CI 是持续集成。CD 要结合场景判断是持续交付还是持续部署。**流水线**是一组有次序和条件的自动化工作。负责运行命令的机器或进程常叫执行器。构建、测试、发布等不同工具通过文件、命令返回值和平台记录接起来，就组成了这次的工具链。

## 先按人能读懂的顺序拆开

准备完整的配套 05-deps 和 06-delivery 练习副本及 Node.js 24 或 26、npm 11。从 06-delivery 开始，下面暂时不用平台。在 Bash 里一行行执行，任何一条报错先停下检查。

```bash
cd ../05-deps
npm ci --ignore-scripts --no-audit --no-fund
npm test
cd ../06-delivery
node release.cjs build
node release.cjs check
node release.cjs promote preview
```

| 阶段 | 读取什么 | 产生什么 |
| --- | --- | --- |
| 安装 | package.json 和锁文件 | 本地 node_modules |
| 测试 | label.cjs 与测试预期 | 通过或失败的结果 |
| build | 标题函数、书名与编号 | release 中的 index.html 和 SHA256SUMS |
| check | 刚构建的页面与摘要清单 | 内容验证结果和 verified 摘要 |
| promote preview | 同一份已检查的页面 | sandbox/preview 中可打开的文件 |

`node release.cjs build` 把 build 这个词交给脚本。打开 release.cjs 找 `process.argv[2]`。参数数组前两个位置通常是 Node 可执行文件路径和脚本路径，所以下标 2 才是这里的命令，`promote preview` 中的 preview 则在下标 3。`if` 与 `else if` 根据这些文字选不同函数。

## 再读 ci.sh 为什么能从不同目录启动

```bash
cd "$(dirname "$0")"
(
  cd ../05-deps
  npm ci --ignore-scripts --no-audit --no-fund
  npm test
)
node release.cjs build
node release.cjs check
```

这是文件内部节选，直接运行整份 `bash ci.sh`。`$0` 在这里是被运行的脚本路径，`dirname` 提取所在目录。`$(...)` 取该命令的输出，所以先进入脚本所在目录。圆括号单独包住多行会创建子 shell。子 shell 进入 05-deps 后，结束时外面的目录仍是 06-delivery，因而接下来能找到 release.cjs。开头的 `set -euo pipefail` 还让本例中的安装或测试失败时停止继续构建。

## 文件跨机器怎么办

如果安装、构建和预览发生在不同的临时工作目录，上一项成功结束并不会自动把文件送到下一项。需要明确保存制品、取得指定版本的制品，并在使用前重新验证。缓存可以加快重复下载，清空后应仍能重新取得依赖。要发布的则是这一轮确定产生的页面，不能凭上次缓存里碰巧有个同名文件就认定正确。

<details>
<summary>练习　如果第二个任务只有 release 文件夹，没有 release.cjs，执行 node release.cjs check 会怎样？</summary>

Node 要先找到入口脚本才能执行 check，所以会在读制品之前就失败。要么让这个任务也检出对应版本的源码，要么把需要的校验脚本和文件一起明确传过去。先核对工作目录和入口文件，再查校验算法。

</details>

## 换个情况，自己判断

工具链完成了安装、测试、打包和预览。如何验证预览的文件就是之前通过检查的那一份？

- **A**　在预览阶段随手重新生成一次，把新文件视为自动通过检查
- **B**　只看预览文件和打包文件的扩展名是否都是 .html
- **C**　保存已检查的产物及其摘要，在预览环节核对相同内容的摘要

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 C。** 比较同一算法下的内容摘要能发现文件发生变化。还应保留可信的来源和运行记录。

**如果你选了 A**　重新生成可能受环境与输入影响，新产物尚未有与原件相同的验证证据。

**如果你选了 B**　文件类型相同并不能说明书名、编号或脚本内容一致。

</details>

---

**继续动手**　[只构建一次，把验过的页面送到两个目录](../practice/06-delivery/README.md)　·　[独立完成一道变式](../practice/06-delivery/README.md#try-c0403)

**原始资料**　[docs.gitlab.com](https://docs.gitlab.com/ci/)　·　[AWS](https://aws.amazon.com/devops/continuous-delivery/)

[← 筒仓效应](silos.md)　·　[专题目录](README.md)　·　[持续集成 →](continuous-integration.md)

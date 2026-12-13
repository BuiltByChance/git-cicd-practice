# 03　从 Linux 内核协作史理解克隆、本地提交与拉取

[← 上一章](../02-central/README.md)　·　[从零学](../../learn/README.md)　·　[专题首页](../../README.md)　·　[按词找练习](../index.md)　·　[本章自测](../quiz.md#quiz-03)　·　[下一章 →](../04-git/README.md)

**验收目标**　能解释两份仓库为什么暂时不同，区分文件修订、变更集和仓库之间的同步。

**实测**　BitKeeper 7.3.3 在隔离的 Linux x86-64 环境中实际创建、克隆并拉取一个变更集，全部通过本机路径通信

<details>
<summary>本章文件 · 1 份</summary>

- [distributed.sh](distributed.sh)

</details>

<a id="learn-c0708"></a><a id="learn-c0709"></a><a id="learn-c0710"></a>

**先读懂这一步**　[分布式版本控制](../../learn/distributed-vcs.md)　·　[BitKeeper](../../learn/bitkeeper.md)　·　[Linus Torvalds](../../learn/linus-torvalds.md)

<details>
<summary>先修回顾与原始资料 · 分布式版本控制 / BitKeeper / Linus Torvalds</summary>

**分布式版本控制（DVCS，Distributed VCS）**　分布式版本控制允许多个仓库各自形成历史，再通过仓库间同步交换提交。常规完整克隆在本地保留历史，许多操作无需连接远端。

[Pro Git · 1](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control)　·　[Pro Git · 2](https://git-scm.com/docs/git-clone)　·　[独立练习](#try-c0708)

**BitKeeper**　BitKeeper 是分布式版本控制工具，以变更集组织修改，支持克隆仓库并通过推拉交换变更。Linux 内核项目从 2002 年开始用它协调开发。

[bitkeeper.org](https://www.bitkeeper.org/)　·　[Pro Git](https://git-scm.com/book/en/v2/Getting-Started-A-Short-History-of-Git)　·　[独立练习](#try-c0709)

**Linus Torvalds**　Linus Torvalds 是 Linux 的发起者。2005 年 Linux 内核社区与 BitKeeper 的合作发生变化，他发起 Git 开发，希望支撑大型项目快速、分布式的并行协作。

[Pro Git](https://git-scm.com/book/en/v2/Getting-Started-A-Short-History-of-Git)　·　[GitHub Docs](https://docs.github.com/en/get-started/start-your-journey/what-is-github)　·　[独立练习](#try-c0710)

</details>

## 先画一张时间线

早期 Linux 内核协作大量依赖补丁。2002 年，内核项目开始用分布式版本控制系统 BitKeeper。2005 年合作关系发生变化，Linux 社区需要另一套工具。Linus Torvalds 发起 Git 开发。对速度、分支、多方并行开发和大规模项目的要求解释了为什么「断开中央服务器也能提交」有实际价值。复述历史时应把项目发起者、具体工具和后来的托管平台分开。见 [Pro Git 的简史](https://git-scm.com/book/en/v2/Getting-Started-A-Short-History-of-Git)。

预测以下三个时刻。A 先提交，B 克隆 A。之后 A 本地再提交一次，最后 B 拉取。

| 时刻 | A 最新说明 | B 最新说明 | B 的工作文件 |
| --- | --- | --- | --- |
| 刚克隆 | first | first | 原名 |
| A 再提交 | second | first | 原名 |
| B 拉取 | second | second | 带 revised 的新名 |

两侧各有仓库，克隆时建立了父仓库关系。同步可以晚于本地提交。若两边都继续写，接下来就要比较历史并整合分歧。

## 复现实验

这是历史软件练习。建议在可丢弃的 Linux 虚拟机里用普通用户运行，使用合成身份和空目录。本例只需要本地文件、可工作的主机名解析和回环网络。没有旧工具环境时，也可以先完成上表，直接去下一章做现代 Git 练习。

1. 从 [项目发布页](https://github.com/bitkeeper-scm/bitkeeper/releases/tag/bk-7.3.3) 取匹配平台的安装包。实测文件是 [7.3.3 目录](https://www.bitkeeper.org/downloads/7.3.3/) 中的 `bk-7.3.3-x86_64-glibc213-linux.bin`。本次两处下载的字节相同，SHA-256 为 `77fa2c2b29b522eeb4e90ae3b0b08f4fbcf2980179a317361284281ff1d7a301`。这个值用于辨认样本，安装前还应核实发布来源。
2. 在虚拟机空目录中用 `sha256sum` 核对文件，再执行以下操作，将程序装到当前目录下的新位置。换平台时按项目说明选择文件。

```sh
chmod u+x bk-7.3.3-x86_64-glibc213-linux.bin
./bk-7.3.3-x86_64-glibc213-linux.bin "$PWD/bk7"
export PATH="$PWD/bk7:$PATH"
bk version
```

3. 在含脚本的目录运行 `sh distributed.sh`。记下第一行的练习目录，核对输出有 `1 changeset` 与 `second`。

**[distributed.sh](distributed.sh)**

```bash
#!/bin/sh
set -eu
export LC_ALL=C
d=$(mktemp -d)
printf 'Lab: %s\n' "$d"
cd "$d"
bk setup -f -Fcheckout=get library
cd library
printf 'Blue Sea\n' >title.txt
bk new title.txt
bk commit -yfirst
cd ..
bk clone library reader
cd library
bk edit title.txt
printf 'Blue Sea, revised\n' >title.txt
bk delta -yrevised title.txt
bk commit -ysecond
cd ../reader
test "$(cat title.txt)" = 'Blue Sea'
bk pull
test "$(cat title.txt)" = 'Blue Sea, revised'
bk changes -r+
printf 'BitKeeper local changeset pulled\n'
```

## 逐层核对

- [setup](https://www.bitkeeper.org/man/setup.html) 建立初始仓库。这里显式选 `checkout=get`，使已有文件以普通检出状态出现，然后用 [edit](https://www.bitkeeper.org/man/edit.html) 声明要改它。如果环境默认就允许编辑，再执行 edit 可能提示已处于编辑状态。
- [new](https://www.bitkeeper.org/man/new.html) 纳入新文件，之后用 [delta](https://www.bitkeeper.org/man/delta.html) 记录已有文件的这一次修订。[commit](https://www.bitkeeper.org/man/commit.html) 将相关修订组织为一个 ChangeSet。观察日志，首次新增文件可以是 1.1，而仓库变更集已经有 setup 创建的初始历史。
- [clone](https://www.bitkeeper.org/man/clone.html) 复制仓库。`reader` 中断言旧值成功，说明对端的提交不会立刻改写本地文件。执行 [pull](https://www.bitkeeper.org/man/pull.html) 后，[changes](https://www.bitkeeper.org/man/changes.html) 才能在这里显示第二次提交的说明。

## 反向练习

在脚本打印的 `reader` 里再编辑一次文件，加上编号。依次执行 `bk edit title.txt`、改文本、`bk delta -yid title.txt`、`bk commit -ythird`。进入 `library` 用 `bk changes -r+` 与 `cat title.txt` 检查，它仍应停在 second。最后在 `library` 显式执行 `bk pull ../reader`，核对说明与编号。若在 reader 中只做 delta 就去另一端拉取，先查是否已经产生可交换的变更集。

## 分项练习

先合上示例，完成下列改写或推演，再展开核对。每次保留一份能证明结果的记录，例如测试输出、前后对照或时序图。

<a id="try-c0708"></a>

### 分布式版本控制（DVCS，Distributed VCS）

两份独立仓库断开后各自提交。把这时的历史画成图，重新同步时要做什么？

<details>
<summary>核对做法与结果</summary>

两侧仍能生成本地提交，但彼此不可见。从共同祖先各画一条路径。重新连接先取得对方历史，再根据项目约定合并或整理未共享提交，核对双方业务意图。

[回看讲解](#learn-c0708)

</details>

<a id="try-c0709"></a>

### BitKeeper

在 BitKeeper 练习中让 reader 再改一次，先只完成文件 delta，之后再提交变更集。

<details>
<summary>核对做法与结果</summary>

分别检查 changes 的最新说明。文件修订和可交换的 ChangeSet 有不同边界。提交后在 library 显式 pull 对方，核对最新说明与编号。本题只使用隔离环境中的本地父子库。

[回看讲解](#learn-c0709)

</details>

<a id="try-c0710"></a>

### Linus Torvalds

把 Linus Torvalds、Linux 内核、BitKeeper、Git 和 GitHub 放进一张因果图。

<details>
<summary>核对做法与结果</summary>

联系 2002 年内核项目使用 BitKeeper 与 2005 年 Linux 社区需要新工具这两个时间点。Linus 发起 Git 开发，GitHub 是后来承载仓库与协作的平台。另举一个完全本机的 Git 操作作为区分证据。

[回看讲解](#learn-c0710)

</details>

---

[← 上一章](../02-central/README.md)　·　[从零学](../../learn/README.md)　·　[专题首页](../../README.md)　·　[按词找练习](../index.md)　·　[本章自测](../quiz.md#quiz-03)　·　[下一章 →](../04-git/README.md)

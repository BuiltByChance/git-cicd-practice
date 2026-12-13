# Linus Torvalds 和 Git，为什么内核协作会需要另一种工作方式

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/03-bitkeeper/README.md)　·　[独立练习](../practice/03-bitkeeper/README.md#try-c0710)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[保存、修改和重新打开第一个网页](basics/files.md)　·　[打开终端、进入目录、读命令、停止服务](basics/terminal.md)　·　[Bash 引号、变量、管道和参数](basics/bash.md)　·　[目录、版本与 Git 命令](basics/git.md)

**需要时回看**　[分布式版本控制](distributed-vcs.md)　·　[BitKeeper](bitkeeper.md)　·　[Git](git.md)

看到「Linus、Linux、Git、GitHub」四个名字一起出现，先把它们分别放到人、项目、工具和平台四个位置。以后看到「Linus 创建了 Git」就不会误读成他创建了每一个使用 Git 的网站。

| 名称 | 在这段故事里的角色 |
| --- | --- |
| Linus Torvalds | Linux 内核的发起者，也是 Git 最初开发的发起者 |
| Linux 内核 | 有许多人分工协作的大型软件项目 |
| BitKeeper、Git | 先后用于管理改动历史和交换变更的版本控制工具 |
| GitHub | 使用 Git 提供仓库托管、讨论和评审等能力的平台 |

## 三个时间点，分别是什么问题

按《Pro Git》简史，Linux 内核项目早期大量通过补丁与归档交换改动。补丁描述「在什么基础上删了哪些行、加了哪些行」。当很多人同时改不同部分时，保存改动的来历、判断先后关系和整合修改会越来越重要。

2002 年，内核项目开始使用分布式工具 BitKeeper。到 2005 年，内核社区与提供方的合作条件变化。Linus Torvalds 与社区开始构建新的工具，Git 由此诞生。速度、分布式工作、支持大量并行开发线和大型项目等，是当时明确的设计目标。此后的发展由大量贡献者共同完成。

## 用前面做过的实验理解这些目标

设想三个维护者同时工作。A 改存储，B 改网络，C 负责整合。A 可以在本地做三次小提交，B 也能独立验证。C 可以先获取 A 的历史，检查它从哪个版本出发，再决定何时整合 B。多人不必共享同一个编辑目录，也不必把每段未完成的代码立即放到正式分支。

如果你还保留 Git 分支课的 title-merge 目录，在里面运行以下两条只读命令。

```bash
git log --oneline --graph --all
git rev-list --parents -n 1 HEAD
```

第一条把不同方向的历史画出来，第二条显示当前提交和父提交。若你按照冲突练习完成了普通合并，会看到一个结果来自两份提交。若只做了快进，就没有额外的双亲合并提交。历史的形状由操作决定。

<details>
<summary>自测　「今天 GitHub 连接不上，所以我不能在本机 Git 提交，Linus 设计 Git 也没解决离线问题。」这句话错在哪？</summary>

本机普通完整仓库具备建立提交的能力。平台不可达会影响推送、取回远端新内容、查看网页评审等。若确实无法本地提交，应先检查是否在仓库里、是否有待提交内容、署名是否设置以及项目有没有额外的检查条件。分布式能力和使用哪个托管平台要分开判断。

</details>

[《Pro Git》简史原文](https://git-scm.com/book/en/v2/Getting-Started-A-Short-History-of-Git)　·　[Linux 内核补丁协作指南](https://docs.kernel.org/process/submitting-patches.html)

## 换个情况，自己判断

想在断网时体验 Linus Torvalds 发起的版本控制工具怎样保存历史。第一步选什么？

- **A**　必须先发布一个公开的 GitHub 项目才能建立第一条历史
- **B**　在本机初始化 Git 仓库，分别提交两次改动，比较它们的差异
- **C**　必须先编译一份 Linux 内核才能调用 git commit

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 B。** Git 是可在本机使用的版本控制工具。它的起源与 Linux 内核协作有关，可以拿自己的小文件练习。

**如果你选了 A**　GitHub 提供托管协作。建立 Git 历史本身不依赖在线平台。

**如果你选了 C**　内核是最初的协作背景，实际用 Git 可以管理任意合适的项目。

</details>

---

**继续动手**　[从 Linux 内核协作史理解克隆、本地提交与拉取](../practice/03-bitkeeper/README.md)　·　[独立完成一道变式](../practice/03-bitkeeper/README.md#try-c0710)

**原始资料**　[Pro Git](https://git-scm.com/book/en/v2/Getting-Started-A-Short-History-of-Git)　·　[GitHub Docs](https://docs.github.com/en/get-started/start-your-journey/what-is-github)

[← BitKeeper](bitkeeper.md)　·　[专题目录](README.md)　·　[依赖管理 →](dependency-management.md)

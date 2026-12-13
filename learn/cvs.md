# CVS 一个中央仓库、两份工作副本和一张发行标签

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/02-central/README.md)　·　[独立练习](../practice/02-central/README.md#try-c0706)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[保存、修改和重新打开第一个网页](basics/files.md)　·　[打开终端、进入目录、读命令、停止服务](basics/terminal.md)　·　[Bash 引号、变量、管道和参数](basics/bash.md)　·　[目录、版本与 Git 命令](basics/git.md)

**需要时回看**　[集中式版本控制](centralized-vcs.md)　·　[RCS](rcs.md)

CVS 的全称是 Concurrent Versions System。它允许成员在各自的工作副本中并行修改，再通过中央仓库协调。我们要看一次共同维护的书名怎样从作者手中到达校对手中，还能用一个名字找到首次发行的文本。

## 从全新目录建库并导入

用装有 cvs 的 Linux 练习环境，先运行 `cvs --version`。以下 Bash 命令按顺序在同一窗口执行。也可只执行配套 02-central 目录的 `sh cvs.sh`，它会自动创建临时目录并检查结果。

```bash
d=$(mktemp -d)
cd "$d"
export CVSROOT="$d/repository"
mkdir repository
cvs -f init
mkdir seed
cd seed
printf 'Blue Sea\n' > title.txt
cvs -f import -m first library SOURCE RELEASE_1
cd "$d"
```

`mktemp -d` 生成独立临时目录，`$(...)` 先运行里面的命令，把输出路径存进 d。`CVSROOT` 告诉之后的 cvs 命令去哪找中央仓库。这里只有本机新路径。`-f` 位于子命令前，让 CVS 跳过个人 .cvsrc 设置。`init` 初始化这份库。

seed 保存原始输入。`import` 把当前目录的起始内容导入名为 library 的位置。`-m first` 给这次操作写说明。SOURCE 是本次导入的供应方标签，RELEASE_1 是给这次发行的内容起的名字。标签可以让人用一个好记的名称选择一组文件修订。导入后的 seed 仍然只是原始目录。

## 签出一式两份

```bash
cvs -f checkout -d author library
cvs -f checkout -d reader library
cd author
printf 'Blue Sea, revised\n' > title.txt
cvs -f commit -m revised title.txt
cd ../reader
cat title.txt
cvs -f status title.txt
```

此处 checkout 之后的 `-d` 分别指定本地目录名。两份副本中的 CVS 管理目录会记住仓库与修订等信息。`commit` 只把作者的修改交给仓库。进入 reader 后应仍读到原名。`status` 的 Working revision 表示工作副本基于的文件修订，Repository revision 表示仓库中对应的修订。这一刻可以观察到二者尚未同步。

## 从中央取得新内容，再读旧版

```bash
cvs -f update -dP
cat title.txt
cvs -f status title.txt
cvs -f update -p -r RELEASE_1 title.txt > "$d/first.txt"
cat "$d/first.txt"
cat title.txt
```

`update` 合入中央的新内容。`-dP` 合并了两个选项，可以建立缺少的受管目录和移除空目录。这里只操作新建的练习副本。第一条 cat 应得到修订后的标题。`-r RELEASE_1` 选择第一次发行，`-p` 只把内容打印到标准输出。导出到另一个位置后，最后两条命令应该先读到原名，再读到带版次的现名。

## 去哪里看历史

在 reader 中执行 `cvs -f log title.txt`，寻找关于导入和 revised 的记录。CVS 中每个文件有自己的修订序列，import 还可能产生供应方分支的修订号。看到多段数字时先确定针对哪个文件、哪条分支，不要把它当成整个项目统一递增的版本。

<details>
<summary>练习　为什么取旧书名用 update -p，而不直接把 reader 切到旧标签？</summary>

本题只想另存旧内容。`-p` 让它走标准输出，不改变工作副本的版本选择。若直接按标签更新工作副本，可能留下后续更新继续使用的标签选择。先用 status 检查 Sticky Tag 等信息，确定希望继续跟哪一条线，再决定如何调整。

</details>

[CVS 手册与命令选项](https://manpages.debian.org/bookworm/cvs/cvs.1.en.html)

## 换个情况，自己判断

CVS 里已经给一组文件的发行版本打了固定标签。主线后来又改了两个文件。怎样重建当时那组文件？

- **A**　只检出主线最新的一次改动就一定与发行时相同
- **B**　给每个文件都指定相同的数字修订号就能还原当日状态
- **C**　在另一份干净工作目录中按发行标签检出并核对

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 C。** 固定标签可以指向各个文件在发行时选中的修订。主线向前走时，原标签仍可用于找回这组内容。

**如果你选了 A**　题中主线已经发生后续编辑，最新状态不再代表当时发行的组合。

**如果你选了 B**　CVS 文件可以各有不同修订号。一次发行包含的文件未必要有相同编号。

</details>

---

**继续动手**　[让作者和校对通过同一个中央仓库交换改动](../practice/02-central/README.md)　·　[独立完成一道变式](../practice/02-central/README.md#try-c0706)

**原始资料**　[gnu.org](https://www.gnu.org/software/trans-coord/manual/cvs/html_node/index.html)

[← 集中式版本控制](centralized-vcs.md)　·　[专题目录](README.md)　·　[Apache Subversion →](subversion.md)

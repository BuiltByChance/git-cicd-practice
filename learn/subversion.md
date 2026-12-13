# SVN 用一个修订号交付两份文件，再解决一次过期提交

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/02-central/README.md)　·　[独立练习](../practice/02-central/README.md#try-c0707)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[保存、修改和重新打开第一个网页](basics/files.md)　·　[打开终端、进入目录、读命令、停止服务](basics/terminal.md)　·　[Bash 引号、变量、管道和参数](basics/bash.md)　·　[目录、版本与 Git 命令](basics/git.md)

**需要时回看**　[集中式版本控制](centralized-vcs.md)　·　[CVS](cvs.md)

出版社要求「标题带版次」和「状态为 ready」一起进入正式记录。若只能成功一半，校对会看到不完整的版本。Apache Subversion 常缩写为 SVN，支持把多项变动放在一次原子提交里，一起成功或一起失败。

## 1　建立库，观察 r1

准备有 svn、svnadmin 的 Linux 练习环境。可以在配套目录运行 `sh svn.sh` 让脚本执行到第三步并打印临时 Lab 路径，也可以从下面的第一行开始在同一个 Bash 里手工做。

```bash
d=$(mktemp -d)
cd "$d"
svnadmin create repository
url="file://$d/repository"
mkdir seed
printf 'Blue Sea\n' > seed/title.txt
svn import seed "$url/trunk" -m first
svn checkout "$url/trunk" author
svn checkout "$url/trunk" reader
```

`svnadmin` 用于管理本例本机仓库。`file://` 与以斜杠开头的绝对路径拼成文件地址。`trunk` 是约定用来存主线的目录名。`import` 从 seed 导入起始文件，本题新的仓库得到修订 r1。`checkout` 把仓库那段路径签出为能跟踪变化的工作副本。导入并不会让 seed 自动获得工作副本身份。

## 2　让两份改动一起进入 r2

```bash
printf 'Blue Sea, revised\n' > author/title.txt
printf 'ready\n' > author/state.txt
svn status author
svn add author/state.txt
svn status author
svn diff author
svn commit author -m revised
```

第一次 status 中，旧文件显示 M 表示修改，新文件显示 `?` 表示还没有纳入管理。`add` 后变为 A，意为计划新增，中央仍未改变。`diff` 看本地相对基础内容的改动。最后的 commit 本次把这两项一起交到中央库。`-m` 后给说明。

## 3　核实仓库版本与工作内容

```bash
cat reader/title.txt
svn update reader
cat reader/title.txt
cat reader/state.txt
svn log -v -r 2 "$url"
svn cat -r 1 "$url/trunk/title.txt"
```

更新前仍为 Blue Sea。更新后能同时读到新版标题与 ready。`log -v` 要求列出变动路径，`-r 2` 指定 r2。应看到一个 M 和一个 A。最后的 `svn cat` 直接取 r1 的文件，不修改 reader。

仓库的 r2 描述整个仓库树的一次修订。没有变化的文件在 r2 的树里也可存在，但它最后一次内容变化可能更早。一个工作副本经历局部更新等操作后，也可能混有不同的基础修订。

## 4　两人同时改了同一行

确认当前目录里能看到 author 和 reader，且它们都只属于本实验。若用了现成脚本，就进入它打印的 Lab 目录。从这里开始不依赖变量 url。

```bash
svn update author
printf 'Blue Sea, 2nd edition\n' > author/title.txt
svn commit author -m "Correct edition"
printf 'Blue Sea [17]\n' > reader/title.txt
svn diff reader
svn commit reader -m "Show id"
```

最后一次提交预期失败。作者已经交到 r3，校对仍然基于旧标题。先前的 diff 让我们记下校对的真实意图是保留编号。接着执行以下两行。

```bash
svn update --accept postpone reader
svn status reader
```

`postpone` 表示先把冲突留给人处理。`C` 提醒你有冲突，打开 title.txt 看两边的内容。商定最后一行要同时保留版次与编号后继续。

```bash
printf 'Blue Sea, 2nd edition [17]\n' > reader/title.txt
svn resolve --accept working reader/title.txt
svn diff reader
svn commit reader -m "Keep edition and catalog id"
svn update author
cat author/title.txt
```

`--accept working` 表示你已经在工作文件中写好了答案。resolve 只让 SVN 知道冲突已经处理，不能保证你真的保留了两个字段。再看 diff、提交、更新作者副本，并核实结果才算完成。

<details>
<summary>练习　如果最开始忘了 svn add state.txt，一次原子提交会替我自动补上它吗？</summary>

不会。原子性保证提交中已经选定的修改共同生效。未纳入管理的文件不在本次范围内。提交前用 status 找问号，提交后用 log -v 检查变动路径，最后从另一份干净工作副本更新并检验两个内容。

</details>

[Subversion 基本工作循环](https://svnbook.red-bean.com/en/1.8/svn.tour.cycle.html)　·　[导入项目](https://svnbook.red-bean.com/en/1.8/svn.tour.importing.html)

## 换个情况，自己判断

SVN 把修改过的 title.txt 和 status.txt 放进同一次成功提交。这次操作在仓库里形成几个新的全局修订号？

- **A**　2 个，每个改动文件新建一个全局编号
- **B**　1 个，两份文件一起进入一个仓库修订
- **C**　0 个，要等同伴更新副本才会产生编号

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 B。** 一次成功提交按整体形成一个新的仓库修订，两个相关变动共同出现。

**如果你选了 A**　文件数不决定全局修订增长次数。本题只有一次仓库提交。

**如果你选了 C**　同伴何时更新只影响其工作目录。仓库提交成功时就有了新修订。

</details>

---

**继续动手**　[让作者和校对通过同一个中央仓库交换改动](../practice/02-central/README.md)　·　[独立完成一道变式](../practice/02-central/README.md#try-c0707)

**原始资料**　[svnbook.red-bean.com](https://svnbook.red-bean.com/en/1.8/svn.basic.in-action.html)

[← CVS](cvs.md)　·　[专题目录](README.md)　·　[分布式版本控制 →](distributed-vcs.md)

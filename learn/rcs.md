# RCS 一份存档、一个工作文件和一把编辑锁

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/01-local/README.md)　·　[独立练习](../practice/01-local/README.md#try-c0704)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[保存、修改和重新打开第一个网页](basics/files.md)　·　[打开终端、进入目录、读命令、停止服务](basics/terminal.md)　·　[Bash 引号、变量、管道和参数](basics/bash.md)　·　[目录、版本与 Git 命令](basics/git.md)

**需要时回看**　[本地版本控制](local-vcs.md)　·　[SCCS](sccs.md)

RCS 是 Revision Control System。它把文件历史保存在存档中，按修订号找回旧版。若两个人都拿同一个基础版本去修改，就可能互相覆盖。本课看一套使用严格锁的编辑流程。

**签出**（check out）表示从存档取一版到工作文件。**签入**（check in）把工作文件的这次修改记回历史。`co` 和 `ci` 两条命令就来自这两组英文。锁记录当前谁有权基于某一修订继续签入。

## 第一次建档

准备装有 GNU RCS 的 Linux 练习环境，使用普通用户。先执行 `command -v ci co rlog`。选一个新的空目录逐行做，或者直接在配套 01-local 中运行 `sh rcs.sh` 观察它打印的 Lab 目录。不要在同一目录重复初始化。

```bash
mkdir RCS
printf 'Blue Sea\n' > title.txt
ci -q -i -u -t-"title history" -mfirst title.txt
rlog -N title.txt
```

`ci` 接受原始文件。`-i` 表示新建存档，`-q` 减少普通输出，`-t-` 后面给整份文件的说明，`-m` 后是这一次修订的说明。`-u` 让签入后留下未锁定的检出版本。本目录已有 RCS 文件夹，所以历史进入 `RCS/title.txt,v`。用 rlog 检查最新修订 head，应该是 1.1。`-N` 让输出略去符号名列表。

## 为什么要先 co，再改

```bash
co -q -l title.txt
rlog -N title.txt
printf 'Blue Sea, revised\n' > title.txt
ci -q -u -mrevised title.txt
rlog -N title.txt
```

`-l` 是小写字母 L，取出一份准备编辑的文件并申请锁。第一份 rlog 中看 locks 下的使用者和修订号。编辑后再 ci，`-u` 让签入成功后不再持有本次编辑锁。第二份 rlog 应显示 head 为 1.2，能找到 revised 和 first 两条说明。

如果普通用户覆盖工作文件时提示不可写，先查是否签出了供编辑的版本。随意放开文件权限不能替你获得存档中的编辑锁。看到其他人的锁时应先协调，保护尚未签入的工作。

## 查看历史和恢复历史是两件事

```bash
co -q -p1.1 title.txt > first.txt
co -q -p1.2 title.txt > second.txt
cat first.txt
cat second.txt
```

`-p1.1` 把 1.1 输出到屏幕这一路，`>` 再接进文件。结果分别是 Blue Sea 与 Blue Sea, revised。存档的最新修订仍是 1.2。配套最后的 `test "$(cat first.txt)" = 'Blue Sea'` 将文件内容和期望字符串比较，成功时通常没输出。

<details>
<summary>独立题　怎样让最新版本回到原名，同时还能找到 revised？</summary>

在本题副本先确认 first.txt 是前面导出的原名。执行 `co -l title.txt` 取得当前版本的编辑权，然后把工作文件改回 Blue Sea 并保存。执行 `ci -u -m"Restore original title" title.txt`，再用 `rlog -N title.txt` 看是否新增 1.3。分别取 `co -q -p1.2 title.txt` 和 `co -q -p1.3 title.txt`，应一份有 revised、另一份没有。整个过程不需要删历史。

</details>

[ci 手册](https://manpages.debian.org/bookworm/rcs/ci.1.en.html)　·　[co 手册](https://manpages.debian.org/bookworm/rcs/co.1.en.html)

## 换个情况，自己判断

RCS 严格锁练习里，用 co 取出只读副本后准备修订。要按约定编辑并提交，为什么会用 co -l？

- **A**　它能把本机存档自动推送到所有协作者的电脑
- **B**　带锁签出工作文件，修改后再用 ci 签入新修订
- **C**　它会直接替你写入下一版的修改说明并结束编辑

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 B。** 严格锁模式下，锁表明谁可以基于该修订交回新内容。应在未改动的练习副本上按次序操作。

**如果你选了 A**　本例使用单份 RCS 存档，取锁与网络分发没有这样的关联。

**如果你选了 C**　签出取得的是开始编辑的条件。新内容和修订说明还需要在签入时交回。

</details>

---

**继续动手**　[改一行书名，再找回改动前的原文](../practice/01-local/README.md)　·　[独立完成一道变式](../practice/01-local/README.md#try-c0704)

**原始资料**　[gnu.org](https://www.gnu.org/software/rcs/manual/rcs.html)

[← SCCS](sccs.md)　·　[专题目录](README.md)　·　[集中式版本控制 →](centralized-vcs.md)

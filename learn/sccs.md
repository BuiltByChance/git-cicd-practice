# SCCS 在改书名以前登记编辑，在改完以后交回修订

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/01-local/README.md)　·　[独立练习](../practice/01-local/README.md#try-c0703)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[保存、修改和重新打开第一个网页](basics/files.md)　·　[打开终端、进入目录、读命令、停止服务](basics/terminal.md)　·　[Bash 引号、变量、管道和参数](basics/bash.md)　·　[目录、版本与 Git 命令](basics/git.md)

**需要时回看**　[本地版本控制](local-vcs.md)

SCCS 是 Source Code Control System 的缩写。它为受管理的文件保存修订历史。这里用 GNU CSSC 提供的兼容命令，目标是把原名和改过的书名分别拿到手，还能在历史里读到两段说明。

## 先读每一步会出现的文件

| 路径 | 用处 |
| --- | --- |
| initial.txt | 第一次提供给工具的文字 |
| SCCS/s.title.txt | title.txt 的历史，常称 s-file |
| title.txt | 编辑时使用的普通文件 |
| SCCS/p.title.txt | 登记待完成编辑的文件，编辑过程中可能出现 |
| first.txt、second.txt | 本次把两个历史版本分别导出的结果 |

**SID** 是 SCCS 的修订标识。这条主线上 1.1 和 1.2 代表第一次、第二次修订。`delta` 可以理解为相对于已有版本记录的一次变化。

## 在隔离的 Linux 练习目录逐行做

已有 GNU CSSC 时先用 `command -v sccs` 确认命令位置。Debian、Ubuntu 的包名是 cssc。选择普通用户、全新空目录。没有这个环境可以沿着输出做推演，配套 `sh sccs.sh` 已把下列步骤串在一个临时目录里，脚本与手工步骤选其一。

```bash
mkdir SCCS
printf 'Blue Sea\n' > initial.txt
sccs admin -iinitial.txt -yfirst title.txt
sccs get -e title.txt
cat title.txt
```

第一行建历史目录。`admin` 在这里负责建立历史文件。`-iinitial.txt` 把选项 i 和输入文件名连写，`-yfirst` 把说明设为 first。末尾的 title.txt 是要纳入管理的文件名。`get -e` 取出可编辑版本并登记编辑，屏幕上应能读到 Blue Sea。

```bash
printf 'Blue Sea, revised\n' > title.txt
sccs delta -yrevised title.txt
sccs prs -e '-d:I: :C:' title.txt
```

这一次编辑的是刚取出的普通文件。delta 用它形成新修订，说明为 revised。`prs` 打印历史资料，`-e` 在本次调用中选取历史修订，`-d` 后面的格式中 `:I:` 是修订标识，`:C:` 是该次说明。应能找出 `1.2 revised` 和 `1.1 first`。示例没有 SCCS 标识关键字，某些环境会给出 No id keywords 提示，仍要用取回内容来确认是否成功。

## 把两个修订都拿出来比较

```bash
sccs get -s -p -r1.1 title.txt > first.txt
sccs get -s -p -r1.2 title.txt > second.txt
cat first.txt
cat second.txt
```

`-r` 后选修订，`-p` 把取出的内容送到标准输出，`-s` 让额外的普通信息安静下来。Bash 再用 `>` 把文字保存到独立文件。依次看见原名和带 revised 的名字，说明你确实能拿回两份内容。

<details>
<summary>练习　我刚改完工作文件、还没运行 delta，这时查 1.2 应该查到什么？</summary>

本题从全新历史开始，此时 1.2 还没完成。新内容只能在工作文件中看见，历史里可取的正式版本仍是 1.1。若 get -e 告诉你已登记编辑，先检查该实验的编辑状态和操作者，确认有没有尚未交回的工作。不要直接删除 p-file。

</details>

[GNU CSSC 项目](https://www.gnu.org/software/cssc/)　·　[Oracle 的 SCCS get](https://docs.oracle.com/cd/E26505_01/html/816-5165/sccs-get-1.html)

## 换个情况，自己判断

SCCS 中最新修订为 1.1，已经 get -e 并改完工作文件，尚未 delta。此时为什么按历史仍读到旧标题？

- **A**　编辑登记只说明正在修改，还要将变动交回形成新修订
- **B**　需要手工直接改写 SCCS/s.title.txt 的内部文字
- **C**　get -e 已经把将来所有编辑自动登记为 1.2

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 A。** 保存工作文件与在历史中登记新版本是不同步骤。完成 delta 后再查新 SID。

**如果你选了 B**　历史文件有自己的存档格式，应让 SCCS 命令记录修订，避免破坏存档。

**如果你选了 C**　取出编辑时还不知道你会写什么，不能代替随后记录变化。

</details>

---

**继续动手**　[改一行书名，再找回改动前的原文](../practice/01-local/README.md)　·　[独立完成一道变式](../practice/01-local/README.md#try-c0703)

**原始资料**　[docs.oracle.com · 1](https://docs.oracle.com/cd/E26505_01/html/816-5165/sccs-get-1.html)　·　[docs.oracle.com · 2](https://docs.oracle.com/cd/E26505_01/html/816-5165/sccs-delta-1.html)

[← 本地版本控制](local-vcs.md)　·　[专题目录](README.md)　·　[RCS →](rcs.md)

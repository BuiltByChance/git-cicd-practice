# 01　改一行书名，再找回改动前的原文

[从零学](../../learn/README.md)　·　[专题首页](../../README.md)　·　[按词找练习](../index.md)　·　[本章自测](../quiz.md#quiz-01)　·　[下一章 →](../02-central/README.md)

**验收目标**　能定位历史文件，找出一次改动的说明，在保留最新版本的同时导出旧版本。

**实测**　Ubuntu 24.04 普通用户，GNU CSSC 1.4.1 兼容实现与 GNU RCS 5.10.1，各自独立恢复 1.1、1.2 两个修订

<details>
<summary>本章文件 · 2 份</summary>

- [rcs.sh](rcs.sh)
- [sccs.sh](sccs.sh)

</details>

<a id="learn-c0701"></a><a id="learn-c0702"></a><a id="learn-c0703"></a>

**先读懂这一步**　[版本控制系统](../../learn/version-control.md)　·　[本地版本控制](../../learn/local-vcs.md)　·　[SCCS](../../learn/sccs.md)

<details>
<summary>先修回顾与原始资料 · 版本控制系统 / 本地版本控制 / SCCS</summary>

**版本控制系统（VCS，Version Control System）**　VCS 保存文件随时间变化的历史，让人能比较版本、追踪改动并恢复旧内容。记录单元可以是单个文件修订，也可以是项目的一次提交。

[Pro Git](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control)　·　[独立练习](#try-c0701)

**本地版本控制（Local VCS）**　本地版本控制把文件的多次修订组织在本机历史库中，使用修订标识取回某一版，适合单人跟踪配置文件或文稿的演变。

[Pro Git](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control)　·　[独立练习](#try-c0702)

**SCCS（Source Code Control System）**　SCCS 将单个文件的演变保存在历史文件中，以增量记录修改，用 SID 标识修订。`get` 可取出特定版本，`delta` 可把编辑结果记入历史。

[docs.oracle.com · 1](https://docs.oracle.com/cd/E26505_01/html/816-5165/sccs-get-1.html)　·　[docs.oracle.com · 2](https://docs.oracle.com/cd/E26505_01/html/816-5165/sccs-delta-1.html)　·　[独立练习](#try-c0703)

</details>

## 先做一个可检验的承诺

编辑把 `Blue Sea` 改成 `Blue Sea, revised`。校对要求看旧书名，同时核实谁以什么理由改了它。覆盖前另存一个 `final2.txt` 很难系统地回答这个问题。版本控制系统会把一次修订的身份、说明、版本关系和内容联系起来。工作文件可以重建，历史库才是恢复的依据。历史和工作目录在同一硬盘时，硬盘损坏仍会同时带走两者。

本章在 Linux 的临时目录练习。Debian 或 Ubuntu 的包名为 `cssc`、`rcs`。安装后用 `command -v sccs ci co rlog` 检查命令。每个脚本都会打印自己的 `Lab` 路径，结束后可以进入那个路径继续做题。避免用 root 跑锁定练习。

## SCCS 怎样记录这次修订

运行 `sh sccs.sh`。SCCS 的历史文件叫 `SCCS/s.title.txt`。`admin` 用初始内容立档。`get -e` 取得可编辑的工作文件并登记待完成的修改。`delta` 用当前工作文件完成一次修订，把 `-y` 后的说明写入历史。这里用的是 [GNU CSSC](https://www.gnu.org/software/cssc/) 对 SCCS 命令的兼容实现。

**[sccs.sh](sccs.sh)**

```bash
#!/bin/sh
set -eu
export LC_ALL=C
d=$(mktemp -d)
printf 'Lab: %s\n' "$d"
cd "$d"
mkdir SCCS
printf 'Blue Sea\n' >initial.txt
sccs admin -iinitial.txt -yfirst title.txt
sccs get -e title.txt
printf 'Blue Sea, revised\n' >title.txt
sccs delta -yrevised title.txt
sccs prs -e '-d:I: :C:' title.txt
sccs get -s -p -r1.1 title.txt >first.txt
sccs get -s -p -r1.2 title.txt >second.txt
test "$(cat first.txt)" = 'Blue Sea'
test "$(cat second.txt)" = 'Blue Sea, revised'
printf 'SCCS 1.1 and 1.2 restored\n'
```

关注三组证据。

1. `prs` 里能找到 `1.2 revised` 和 `1.1 first`。`-e` 选择截至指定修订的历史，格式里的 `:I:` 是 SID，`:C:` 是说明。
2. `get -p -r1.1` 将旧文本送到标准输出，重定向到另一个文件不会把当前工作文件换回旧版。实际的 `-s` 会抑制普通状态信息。
3. 最后两条 `test` 比较真实文本。`No id keywords` 的警告说样本里没有可展开的标识关键字，不妨碍这次内容恢复。若出现已有编辑记录，先用 `sccs info` 或检查 `SCCS/p.title.txt` 确认编辑者，避免直接删除锁记录。

<a id="learn-c0704"></a>

**先读懂这一步**　[RCS](../../learn/rcs.md)

<details>
<summary>先修回顾与原始资料 · RCS</summary>

**RCS（Revision Control System）**　RCS 以文件为单位保存修订历史，常见归档名以 `,v` 结尾。`co` 检出工作文件，`ci` 签入新修订，严格锁定模式可协调针对同一修订的修改。

[gnu.org](https://www.gnu.org/software/rcs/manual/rcs.html)　·　[独立练习](#try-c0704)

</details>

## RCS 把编辑权放在哪里

运行 `sh rcs.sh`。RCS 默认按文件跟踪。已有 `RCS` 目录时，这里的历史文件是 `RCS/title.txt,v`。把它与普通 `title.txt` 分开看。

**[rcs.sh](rcs.sh)**

```bash
#!/bin/sh
set -eu
export LC_ALL=C
d=$(mktemp -d)
printf 'Lab: %s\n' "$d"
cd "$d"
mkdir RCS
printf 'Blue Sea\n' >title.txt
ci -q -i -u -t-"title history" -mfirst title.txt
co -q -l title.txt
printf 'Blue Sea, revised\n' >title.txt
ci -q -u -mrevised title.txt
rlog -N title.txt
co -q -p1.1 title.txt >first.txt
co -q -p1.2 title.txt >second.txt
test "$(cat first.txt)" = 'Blue Sea'
test "$(cat second.txt)" = 'Blue Sea, revised'
printf 'RCS 1.1 and 1.2 restored\n'
```

`ci -i` 新建存档，`-t-` 后是文件说明，`-m` 后是本次修订说明。`-u` 让签入后留下一份未加锁的检出结果。严格锁模式下准备改动时先 `co -l`，随后 `ci -u` 签入并释放锁。`rlog -N` 可核对头修订、锁信息及说明。`co -p1.1` 只输出历史内容。详细选项见 [RCS 手册](https://www.gnu.org/software/rcs/manual/rcs.html)，离线可读 `info rcs`。

## 脱离脚本做一次回退

进入 RCS 脚本打印的目录。目标是让最新版内容和 1.1 相同，同时保留 1.2 可供审计。先画出三个修订，再展开参考做法。

<details>
<summary>核对操作和结果</summary>

```sh
co -l title.txt
co -q -p1.1 title.txt > restored.txt && test -s restored.txt && cat restored.txt > title.txt
ci -u -m"Restore original spelling" title.txt
rlog -N title.txt
co -q -p1.2 title.txt
co -q -p1.3 title.txt
```

1.3 输出原名，1.2 仍有 revised。把旧版先导出到单独的文件，确认非空再写回加锁的工作文件。本题的恢复是在历史上追加一次操作。

</details>

再给两个文件各改一次。观察每个文件独立递增的修订号。若发布要求标题和状态始终同时改变，单靠两个文件各自的 1.2 能否证明它们在同一时刻提交？下一章用一个仓库修订号处理这个问题。

## 分项练习

先合上示例，完成下列改写或推演，再展开核对。每次保留一份能证明结果的记录，例如测试输出、前后对照或时序图。

<a id="try-c0701"></a>

### 版本控制系统（VCS，Version Control System）

把同一书名改两次，交给同学最新文件与历史记录。对方如何独立找回第一版和第二次改动说明？

<details>
<summary>核对做法与结果</summary>

写明仓库位置、文件标识和版本号。通过日志找到目标修订，导出到另一文件并核对内容。只保存最终文件不能回答演变过程，版本控制也需要独立的备份策略。

[回看讲解](#learn-c0701)

</details>

<a id="try-c0702"></a>

### 本地版本控制（Local VCS）

在两个互不共享的本地目录各维护同名文件的 1.2。只看版本号能证明内容相同吗？

<details>
<summary>核对做法与结果</summary>

分别导出两个 1.2，比较文本或字节摘要，再对比修订历史和来源。不同本地库可以产生相同编号，必须知道文件与库的身份。模拟工作文件丢失时只从练习历史重建。

[回看讲解](#learn-c0702)

</details>

<a id="try-c0703"></a>

### SCCS（Source Code Control System）

给 SCCS 增加第三版书名，用 prs 显示三次 SID 与说明，单独导出 1.2。

<details>
<summary>核对做法与结果</summary>

在脚本的临时目录 get -e 后修改，通过 delta -y 记录。用 prs 查说明，再用 get -s -p -r1.2 输出旧文。1.2 包含 revised，第三版和历史文件保持不变。

[回看讲解](#learn-c0703)

</details>

<a id="try-c0704"></a>

### RCS（Revision Control System）

用 RCS 在严格锁模式下让 1.3 与 1.1 内容相同，证明没有丢失 1.2。

<details>
<summary>核对做法与结果</summary>

co -l 取得编辑权，将 1.1 导出到单独文件并核对后写回，ci -u 新建修订。rlog 应列出三次历史，分别 co -p1.2 和 co -p1.3 验证。

[回看讲解](#learn-c0704)

</details>

---

[从零学](../../learn/README.md)　·　[专题首页](../../README.md)　·　[按词找练习](../index.md)　·　[本章自测](../quiz.md#quiz-01)　·　[下一章 →](../02-central/README.md)

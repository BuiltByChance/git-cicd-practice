# 02　让作者和校对通过同一个中央仓库交换改动

[← 上一章](../01-local/README.md)　·　[从零学](../../learn/README.md)　·　[专题首页](../../README.md)　·　[按词找练习](../index.md)　·　[本章自测](../quiz.md#quiz-02)　·　[下一章 →](../03-bitkeeper/README.md)

**验收目标**　能导入项目、签出两份副本、提交、更新、恢复旧版，解释文件修订与仓库修订的区别。

**实测**　CVS 1.12.13 与 Apache Subversion 1.14.3，两个独立工作副本通过本机仓库交换内容并核对历史

<details>
<summary>本章文件 · 2 份</summary>

- [cvs.sh](cvs.sh)
- [svn.sh](svn.sh)

</details>

<a id="learn-c0705"></a><a id="learn-c0706"></a>

**先读懂这一步**　[集中式版本控制](../../learn/centralized-vcs.md)　·　[CVS](../../learn/cvs.md)

<details>
<summary>先修回顾与原始资料 · 集中式版本控制 / CVS</summary>

**集中式版本控制（CVCS，Centralized VCS）**　团队共享一个权威版本库，各自在工作副本编辑，通过更新取得其他人的修改，通过提交把自己的更改写入中央历史。CVS 和 Subversion 是常见例子。

[Pro Git](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control)　·　[独立练习](#try-c0705)

**CVS（Concurrent Versions System）**　CVS 允许多名开发者分别检出工作副本、并行编辑，再通过更新合并仓库中的修改。它为文件分别维护修订号，可使用标签标出一组发布版本。

[gnu.org](https://www.gnu.org/software/trans-coord/manual/cvs/html_node/index.html)　·　[独立练习](#try-c0706)

</details>

## 建立三个位置

如果两个人各自维护一个 RCS 目录，谁的修订才算正式版本？集中式系统把团队共同认可的历史放在中央库。`author` 和 `reader` 只是两份工作副本。把三者放在本机可以观察协作，不需要搭网络服务器。仓库不可达时仍能编辑已签出的文本，提交到中央历史要等连接恢复。

Linux 可安装 `cvs` 与 `subversion`。先用 `cvs --version`、`svn --version --quiet` 和 `svnadmin --version --quiet` 验证。脚本用普通用户运行，每次在新目录工作。不要拿真实项目的存储目录当作练习路径。

## CVS 先看版本来自哪里

`sh cvs.sh` 把 `seed` 导入模块 `library`。`CVSROOT` 指向文件系统中的仓库，`-f` 跳过用户的 .cvsrc，便于复现。`SOURCE` 和 `RELEASE_1` 分别是此次导入用的供应方标签和发行标签。

**[cvs.sh](cvs.sh)**

```bash
#!/bin/sh
set -eu
export LC_ALL=C
d=$(mktemp -d)
printf 'Lab: %s\n' "$d"
cd "$d"
export CVSROOT="$d/repository"
mkdir repository
cvs -f init
mkdir seed
cd seed
printf 'Blue Sea\n' >title.txt
cvs -f import -m first library SOURCE RELEASE_1
cd "$d"
cvs -f checkout -d author library
cvs -f checkout -d reader library
cd author
printf 'Blue Sea, revised\n' >title.txt
cvs -f commit -m revised title.txt
cd ../reader
test "$(cat title.txt)" = 'Blue Sea'
cvs -f update -dP
test "$(cat title.txt)" = 'Blue Sea, revised'
cvs -f status title.txt
cvs -f update -p -r RELEASE_1 title.txt >"$d/first.txt"
test "$(cat "$d/first.txt")" = 'Blue Sea'
printf 'CVS author -> repository -> reader OK\n'
```

作者只在 `author` 下提交。提交成功后另一份工作副本仍显示原名。`update -dP` 把仓库的新内容合入校对副本，并按需创建新目录、移除空目录。`status` 中核对 Working revision 和 Repository revision。`update -p -r RELEASE_1` 将发行标签选中的文件写往标准输出，避免改变校对副本的版本选择。

在 CVS 的 Lab 目录进入 `reader`，执行 `cvs -f log title.txt` 看一次导入产生的供应方分支和后续提交。不同文件可以有不同的修订号。如果想为跨文件的验收结果起名字，应从已核对的一组文件打标签。可查 [GNU CVS 手册](https://www.gnu.org/software/trans-coord/manual/cvs/html_node/index.html) 或 `info cvs`。

<a id="learn-c0707"></a>

**先读懂这一步**　[Apache Subversion](../../learn/subversion.md)

<details>
<summary>先修回顾与原始资料 · Apache Subversion</summary>

**Apache Subversion（SVN）**　SVN 使用集中式版本库，成功提交后整个版本库树形成一个新修订号。一次提交涉及多个文件时，这些改动作为一组被接受或拒绝。

[svnbook.red-bean.com](https://svnbook.red-bean.com/en/1.8/svn.basic.in-action.html)　·　[独立练习](#try-c0707)

</details>

## SVN 用一个修订号提交两处改动

`sh svn.sh` 先用 `svnadmin create` 建仓，通过 `file://` 访问。`trunk` 只是约定的主线目录。`import` 把目录内容放入库，原来的 `seed` 不会自动变成工作副本，所以仍需 checkout。

**[svn.sh](svn.sh)**

```bash
#!/bin/sh
set -eu
export LC_ALL=C
d=$(mktemp -d)
printf 'Lab: %s\n' "$d"
cd "$d"
svnadmin create repository
url="file://$d/repository"
mkdir seed
printf 'Blue Sea\n' >seed/title.txt
svn import seed "$url/trunk" -m first
svn checkout "$url/trunk" author
svn checkout "$url/trunk" reader
printf 'Blue Sea, revised\n' >author/title.txt
printf 'ready\n' >author/state.txt
svn add author/state.txt
svn diff author
svn commit author -m revised
test "$(cat reader/title.txt)" = 'Blue Sea'
svn update reader
test "$(cat reader/title.txt)" = 'Blue Sea, revised'
test "$(cat reader/state.txt)" = ready
svn log -v -r 2 "$url"
svn cat -r 1 "$url/trunk/title.txt" >first.txt
test "$(cat first.txt)" = 'Blue Sea'
printf 'SVN r1 restored, r2 contains both changes\n'
```

导入得到 r1。作者改书名并添加 `state.txt`，`svn add` 只登记新增意图。`svn diff` 可以先审查两份文件。一次 commit 要么让两项变动一起进入 r2，要么整次失败。`svn log -v -r 2` 可同时看到新增与修改。整个仓库的 r2 和某个文件最后一次改变所在的版本是不同信息，同一个工作副本也可能包含多个基础修订。`svn cat -r 1` 能直接从指定仓库路径读旧版。详见 [Subversion 的一次工作循环](https://svnbook.red-bean.com/en/1.8/svn.basic.in-action.html)。

## 制造一次过期提交

在 SVN 脚本打印的 Lab 目录另开终端操作。只在本题新建的副本里执行。

```sh
svn update author
printf 'Blue Sea, 2nd edition\n' > author/title.txt
svn commit author -m "Correct edition"
printf 'Blue Sea [17]\n' > reader/title.txt
svn commit reader -m "Show id"
```

最后一次提交预期被拒。校对仍基于 r2，而作者已提交 r3。先 `svn diff reader` 看自己的意图，再运行 `svn update --accept postpone reader`，同一行改动将产生文本冲突。检查 `svn status reader` 和文件里的三个版本，确定要保留的两个业务字段。

```sh
printf 'Blue Sea, 2nd edition [17]\n' > reader/title.txt
svn resolve --accept working reader/title.txt
svn diff reader
svn commit reader -m "Keep edition and catalog id"
svn update author
cat author/title.txt
```

最终两个副本都应有版次和编号。`resolve --accept working` 表示你确认工作文件已正确处理，工具不会替你审核业务含义。若状态是未纳管的 `?`，先判断文件是否应该进入仓库。若是 `C`，检查冲突而非重复提交。

## 分项练习

先合上示例，完成下列改写或推演，再展开核对。每次保留一份能证明结果的记录，例如测试输出、前后对照或时序图。

<a id="try-c0705"></a>

### 集中式版本控制（CVCS，Centralized VCS）

作者提交后校对窗口还显示旧标题，向中央仓库再查却已是新版。怎样判断哪一层滞后？

<details>
<summary>核对做法与结果</summary>

比较校对工作文件、其基础修订和仓库最新修订。先保留本地差异再 update。若旧副本有未提交改动，更新可能需要合并，不能简单拿远端文件覆盖。

[回看讲解](#learn-c0705)

</details>

<a id="try-c0706"></a>

### CVS（Concurrent Versions System）

在 CVS 的 reader 副本里比较 RELEASE_1 与最新文本，要求不把工作副本切到旧发行标签。

<details>
<summary>核对做法与结果</summary>

用 cvs log 看标签与文件修订，`cvs -f update -p -r RELEASE_1 title.txt` 只输出旧文本。再查 status 和当前文件，工作副本仍是更新后的内容。

[回看讲解](#learn-c0706)

</details>

<a id="try-c0707"></a>

### Apache Subversion（SVN）

让 SVN 两份副本同时改同一行。先提交作者改动，再在校对端提交，预测每一步状态。

<details>
<summary>核对做法与结果</summary>

过期副本提交失败。更新时暂停冲突处理，人工合并版次与编号并检查差异，再 resolve、commit。最后另一副本 update 看到两个字段。用 svn log -v 检查新增的仓库修订。

[回看讲解](#learn-c0707)

</details>

---

[← 上一章](../01-local/README.md)　·　[从零学](../../learn/README.md)　·　[专题首页](../../README.md)　·　[按词找练习](../index.md)　·　[本章自测](../quiz.md#quiz-02)　·　[下一章 →](../03-bitkeeper/README.md)

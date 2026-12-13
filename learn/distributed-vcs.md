# 分布式版本控制，两个人都能离线提交，下一次见面会怎样

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/03-bitkeeper/README.md)　·　[独立练习](../practice/03-bitkeeper/README.md#try-c0708)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[目录、版本与 Git 命令](basics/git.md)　·　[Bash 引号、变量、管道和参数](basics/bash.md)　·　[Python 变量、缩进、列表、字典和循环](basics/python.md)　·　[保存、修改和重新打开第一个网页](basics/files.md)

**需要时回看**　[集中式版本控制](centralized-vcs.md)　·　[Git](git.md)

校对在火车上改了两次标题，没有网络。他希望把每次修改的理由分别记进版本历史，回到办公室后再交给其他人。能做到吗？

**分布式版本控制系统**（DVCS）允许不同仓库各自维护历史并交换改动。以 Git 的普通完整克隆为例，本机有足够的对象建立自己的提交、查看已有历史、创建分支。浅克隆和部分克隆可能省略一些数据，访问缺少的历史或文件时需要另外获取。

## 比较两个同名动作

在前面 SVN 练习里，成功 commit 就改变了中央历史。在本地 Git 的常规用法里，commit 先改变当前仓库的历史。把它推给另一份仓库要另外执行 push。两个团队都可能把某个远端当作共同交付入口，但谁能在断网时建立新提交，取决于工具和本机已有的资料。

## 不用网络也能做的实验

准备 Git Bash 或 Bash，进入一个全新目录。下面的 `author` 和 `reader` 分别代表两本独立的历史。用本机路径来模拟交换过程。

```bash
git init -b main author
cd author
git config --local user.name "Local Editor"
git config --local user.email "editor@example.invalid"
printf 'Blue Sea\n' > title.txt
git add title.txt
git commit -m first
cd ..
git clone author reader
```

`clone` 后的第一个参数指来源，第二个是目标目录。此时两边的 main 都指向 first。校对在自己的副本提交一次。

```bash
cd reader
git config --local user.name "Local Reviewer"
git config --local user.email "reviewer@example.invalid"
printf 'Blue Sea [17]\n' > title.txt
git add title.txt
git commit -m "Add number"
git log --oneline -2
cd ../author
cat title.txt
git log --oneline -2
```

reader 能看到两次提交，author 仍只有 first，文件也是原名。author 此时在自己的分支里，向另一个路径获取历史。

```bash
git fetch ../reader main
git show FETCH_HEAD:title.txt
cat title.txt
git merge --ff-only FETCH_HEAD
cat title.txt
```

`../reader` 指上级目录中的另一份仓库。`FETCH_HEAD` 在这次操作中记下刚从对方 main 取到的提交。先用 show 读它，应看见编号。cat 读工作区，仍是原名。最后 merge 允许 main 快进，并更新工作文件，这时第二次 cat 才看见编号。

## 仓库可以相互交换，团队仍可规定正式来源

多人可以都向一个受管理的共享仓库提交评审，或者维护者从不同的仓库拉取更新。哪一条分支代表正式版本是团队的约定。一个人本机有新版本，不会自动让另一人的目录也变化。独立仓库保存了已经传过去的历史，尚未交换的工作仍要妥善保管。

<details>
<summary>练习　在 fetch 前让 author 也提交一次不同变化，最后一条 merge --ff-only 会怎样？</summary>

两边从同一祖先各自有新提交，任何一边都不能只靠把名字往前移来包含另一边。快进合并会拒绝。可先用 `git log --graph --oneline HEAD FETCH_HEAD` 看两条历史，再决定如何整合。若都改同一行，可按分支课用普通合并解决冲突。

</details>

[Git 获取远端历史](https://git-scm.com/docs/git-fetch)　·　[合并策略](https://git-scm.com/docs/git-merge)

## 换个情况，自己判断

有一份正常完整的 Git 克隆。旅途中没有网络，要把两次改动及各自理由分开记录。怎样做？

- **A**　在本地分别暂存和提交，联网后再与远端交换并整合
- **B**　第一次本地提交后，远端协作者已经能直接看到它
- **C**　只能把两次编辑混在一起，联网后再提交一次

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 A。** 本地仓库能独立保存提交历史。联网后还要处理远端同时发生的变化。

**如果你选了 B**　记录到本地只改变本地历史，还需要网络同步才能让远端得到它。

**如果你选了 C**　没有网络妨碍与远端同步，不妨碍在本地按不同意图建立提交。

</details>

---

**继续动手**　[从 Linux 内核协作史理解克隆、本地提交与拉取](../practice/03-bitkeeper/README.md)　·　[独立完成一道变式](../practice/03-bitkeeper/README.md#try-c0708)

**原始资料**　[Pro Git · 1](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control)　·　[Pro Git · 2](https://git-scm.com/docs/git-clone)

[← Apache Subversion](subversion.md)　·　[专题目录](README.md)　·　[BitKeeper →](bitkeeper.md)

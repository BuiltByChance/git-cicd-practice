# Git 分支，把版次和编号合到一起，亲手解决同一行冲突

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/04-git/README.md)　·　[独立练习](../practice/04-git/README.md#try-c0712)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[保存、修改和重新打开第一个网页](basics/files.md)　·　[打开终端、进入目录、读命令、停止服务](basics/terminal.md)　·　[Bash 引号、变量、管道和参数](basics/bash.md)　·　[目录、版本与 Git 命令](basics/git.md)

**需要时回看**　[Git](git.md)

编辑要把 Blue Sea 改成 Blue Sea, revised。校对想给它补上编号 17。两个人都从原名开始，最后这行应该同时含版次和编号。Git 怎样知道哪一段属于谁？

## 先画出分支的名字指向哪里

每个提交都有一个标识，以下用 A、B、C、M 代替长标识。**分支**是一条可移动的名字引用。创建分支时，两个名字可以暂时指向同一个提交。切换后提交，通常只会移动当前分支的名字。`HEAD` 帮你记住当前在哪条分支。

```text
        B  revision（加版次）
       /
A 原名
       \
        C  main（加编号）
```

先在新练习目录用 Bash 准备 A。下面命令不依赖上节留下的文件。不要在已有项目里制造练习冲突。

```bash
mkdir title-merge
cd title-merge
git init -b main
git config --local user.name "Study Author"
git config --local user.email "author@example.invalid"
printf 'Blue Sea\n' > title.txt
git add title.txt
git commit -m "Original"
```

## 从 A 各走一步

```bash
git switch -c revision
git branch --show-current
printf 'Blue Sea, revised\n' > title.txt
git add title.txt
git commit -m "Show edition"
git switch main
cat title.txt
```

`switch -c` 创建并切换到 revision。提交 B 后，main 仍指向 A。回 main 时，Git 在这个干净工作区把受跟踪文件切换成 A 的内容，cat 应只看见 Blue Sea。若切换会覆盖未保存的改动，Git 可能拒绝，先检查 status。

```bash
printf 'Blue Sea [17]\n' > title.txt
git add title.txt
git commit -m "Show catalog number"
git log --graph --oneline --all
git branch --show-current
```

现在有了 C。`--all` 让你同时看见各个分支，`--graph` 用字符画出提交关系。最后应显示 main。接下来合并时要记得「把谁并入当前分支」。

## 在 main 接受 revision 的改动

```bash
git merge --no-edit revision
```

这一条**预期出现 CONFLICT 并以非零状态结束**。请在交互终端分步执行。Git 找到共同起点 A，比较 A 到 B 和 A 到 C 两份变化。它们改的是同一行，程序无法替业务决定最终措辞。先停住，查看冲突中的三份原文。

```bash
git status --short
git show :1:title.txt
git show :2:title.txt
git show :3:title.txt
cat title.txt
```

`UU` 表示文件还有未解决的合并。数字 1、2、3 在这里是索引的冲突阶段。本次普通 merge 的 1 是共同祖先 Blue Sea，2 是当前 main 的 Blue Sea [17]，3 是正在合入的 Blue Sea, revised。`cat` 通常会显示由 `<<<<<<<`、`=======`、`>>>>>>>` 区分的内容。它们是待处理的提示，不是书名。

## 由人决定完整的一行

先在编辑器把文件改到只剩 `Blue Sea, revised [17]` 一行，末尾保留换行。也可在此练习目录用下面第一行写出同一内容。再执行余下几行。

```bash
printf 'Blue Sea, revised [17]\n' > title.txt
git add title.txt
git diff --cached --check
git diff --cached
git commit -m "Keep edition and number"
git rev-list --parents -n 1 HEAD
git status --short
```

这一次 add 告诉 Git 最终选择的内容，冲突状态随之解除。`--check` 能检查某些空白问题和残留冲突标记，仍要亲眼看 cached 差异和书名。`rev-list` 最后一条提交应列出三个标识，分别为 M 自身及两个父提交 C、B。main 移到 M，revision 仍指向 B。状态应干净。

练习若不想继续，只有在冲突尚未提交且开始前工作区干净的条件下，才考虑 `git merge --abort` 取消这次合并。取消与解决后提交是两条不同的路。

<details>
<summary>练习　如果 main 没有新增 C，直接把 revision 合进来，一定会有两个父提交吗？</summary>

默认允许快进时，main 仍是 B 的祖先 A，可以直接前移到 B，不必新建 M。这叫 fast-forward。用独立副本重做，省掉加编号和其提交步骤。合并后查看 `git log --oneline --graph --all`，两个名字都落在 B。若团队要求始终创建合并提交，策略可能不同。

</details>

[切换分支](https://git-scm.com/docs/git-switch)　·　[合并与冲突](https://git-scm.com/book/en/v2/Git-Branching-Basic-Branching-and-Merging)　·　[读取冲突中的原始版本](https://git-scm.com/book/en/v2/Git-Tools-Advanced-Merging)

## 换个情况，自己判断

两条 Git 分支都改了同一行。合并时一个加了版次，一个加了编号。要让最终文件同时保留两项，接下来怎样做？

- **A**　永远只选当前分支的那一行就能保留双方内容
- **B**　编辑冲突处形成期望的一行，去掉标记，核对并暂存后完成合并
- **C**　只要提交冲突标记，Git 就会在发布时自动把两行改正确

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 B。** Git 无法自动决定这处内容的业务含义。人工确定最终文字后再记录解决结果并验证。

**如果你选了 A**　当前分支只做了自己那一部分，另一边添加的内容可能因此丢失。

**如果你选了 C**　标记是给人看的分歧提示。直接保留它们会让读者也看到这些标记。

</details>

---

**继续动手**　[解决一次 Git 同行冲突，再由独立克隆验收](../practice/04-git/README.md)　·　[独立完成一道变式](../practice/04-git/README.md#try-c0712)

**原始资料**　[Pro Git](https://git-scm.com/book/en/v2/Git-Branching-Branches-in-a-Nutshell)

[← Git](git.md)　·　[专题目录](README.md)　·　[代码托管平台与 GitHub →](github.md)

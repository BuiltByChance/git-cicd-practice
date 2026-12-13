# Git 一次 add 到底存了什么，为什么提交后还有改动

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/04-git/README.md)　·　[独立练习](../practice/04-git/README.md#try-c0711)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[保存、修改和重新打开第一个网页](basics/files.md)　·　[打开终端、进入目录、读命令、停止服务](basics/terminal.md)　·　[Bash 引号、变量、管道和参数](basics/bash.md)　·　[目录、版本与 Git 命令](basics/git.md)

[先猜结果，再一步步核对](walk.md#walk-stage)

**需要时回看**　[版本控制系统](version-control.md)

我们要故意制造一件怪事。文件当前写着「第三版」，运行提交后，历史中最新保存的却是「第二版」。把这件事解释清楚，你就知道平时应该在什么时候查看差异、选择文件和提交。

## 一张纸先分三列

- **工作区**是磁盘上正在编辑的那批普通文件。
- **暂存区**也叫索引，记录下一次普通提交要采用的内容。这里的 `git add` 选的是执行那一刻的文件内容。
- **提交历史**保存在仓库里。每次提交记录一个快照、作者、说明和父提交等。快照表示这一刻整组受管理文件的内容，未改变的对象可以共享。

Git 是分布式版本控制工具。在本机即可创建仓库、比较、提交和读取旧版本，之后再选择何时同步。下列练习不联网，不需要托管账号。

## 1　在全新文件夹保存第一版

准备 Git 2.32 以上和 Bash。Windows 可用 Git Bash。先选一个不在现有项目里的空白练习目录，逐行执行。若读不懂 `printf`、`>` 或引号，先做开头链接的基础课。

```bash
mkdir title-history
cd title-history
git init -b main
git config --local user.name "Study Author"
git config --local user.email "author@example.invalid"
printf 'Blue Sea\n' > title.txt
git status --short
git add title.txt
git diff --cached
git commit -m "Record the title"
git status --short
```

`init` 初始化本地历史，`-b main` 给初始分支命名。两个 config 只在这个仓库设练习署名。`status --short` 第一次应出现 `?? title.txt`，说明新文件未跟踪。add 指定这一个文件。`diff --cached` 检查暂存的内容相对上次提交改变了什么。首次没有旧提交，所以会显示新增的一整行。`-m` 后面是这次保存的说明。若进入滚动浏览页可按 q 退出。

最后一次 status 在没有其他文件时应没有输出，此时三列都认为标题是 Blue Sea。工作区干净表示暂时没有待交的修改，不表示历史为空。

## 2　写一次、选一次，再写一次

```bash
printf 'Blue Sea, revised\n' > title.txt
git add title.txt
printf 'Blue Sea, revised [17]\n' > title.txt
git status --short
```

这一次预期看到 `MM title.txt`。两个字母的位置有意义。第一个 M 表示暂存区对比当前提交有修改。第二个 M 表示工作区对比暂存区又有修改。

| 执行到哪 | 当前提交 | 暂存区 | 工作区 |
| --- | --- | --- | --- |
| 第一版提交完 | 原名 | 原名 | 原名 |
| 改版次 | 原名 | 原名 | 有版次 |
| add 后 | 原名 | 有版次 | 有版次 |
| 再加编号 | 原名 | 有版次 | 有版次和编号 |

逐项检查，别急着再 add。

```bash
git show HEAD:title.txt
git show :title.txt
cat title.txt
git diff
git diff --cached
git diff HEAD -- title.txt
```

`HEAD` 在常规分支上表示当前分支所指的提交。`HEAD:title.txt` 读取那次提交里的文件。省掉 HEAD 的 `:title.txt` 读取暂存版本。`cat` 读工作文件。前三行应该得到三个不同答案。

后面三条分别比较「暂存到工作区」「当前提交到暂存」「当前提交到工作区」。普通 diff 只应体现加编号，cached 只体现加版次，最后一条看到两个改动。`--` 在这里把修订名和后面的文件路径分开。以加号开头的是新行，以减号开头的是被替换的旧行。

## 3　只交版次，再交编号

```bash
git commit -m "Record the edition"
git show HEAD:title.txt
git status --short
git add title.txt
git diff --cached
git commit -m "Show catalog number"
git log --oneline -3
git status --short
```

第一次 commit 没带自动选文件的额外选项，保存的是先前暂存的版本，所以 show 只有版次。此时 status 应是 ` M title.txt`，第一个位置为空，第二个位置还有 M。再次 add 并提交后才有编号。log 按最近的在前显示三条说明。每条开头的短标识根据内容和元数据计算得到，不必和别人相同。

## 4　查旧版，撤掉一次不合要求的提交

```bash
git show HEAD~1:title.txt
git diff HEAD~2 HEAD -- title.txt
git revert --no-edit HEAD
git log --oneline -4
cat title.txt
```

`~1` 沿第一父提交回溯一步，`~2` 是两步。头两行只查看。假设刚确认编号不应出现，且上一步工作区干净。第三行对最新这次普通提交生成抵消改动的新提交，`--no-edit` 使用默认说明。它会写入历史并更新文件。结果应有四条记录，文件恢复成 Blue Sea, revised，之前添加编号的那次仍可查到。若已有其他修改或遇到冲突，要先看 status 及具体差异。

## 三个常见卡点

- `not a git repository`。运行 `pwd`，看看是不是换了窗口却没有重新进入 title-history。
- `nothing to commit`。看 status，再比较普通 diff 和 cached。文件可能尚未保存到磁盘、没选中，或者内容和历史相同。
- 本机 log 已有记录，GitHub 页面没变。这里还没有配置远端，也没有推送。继续看分支和托管平台两篇。

<details>
<summary>独立练习　新建 note.txt，只想提交标题。误把 note.txt 也 add 了，怎么保留文件并取消这次选择？</summary>

先 `git diff --cached` 确认。这个已有提交的练习仓库中，执行 `git restore --staged -- note.txt`，只让 note.txt 的暂存状态回到当前提交。因为它是全新的，status 应再次显示 `?? note.txt`，工作文件仍在。用 `cat note.txt` 和 `git diff --cached` 分别确认。不要省略 --staged，普通 restore 作用的位置不同。

</details>

[查看差异](https://git-scm.com/docs/git-diff)　·　[读取不同版本](https://git-scm.com/docs/gitrevisions)　·　[取消暂存](https://git-scm.com/docs/git-restore)　·　[保留历史的撤销](https://git-scm.com/docs/git-revert)

## 换个情况，自己判断

文件内容为乙时执行 git add，随后改成丙并保存。直接执行普通 git commit，没有再 add 也没有用 -a。提交和工作文件各是什么？

- **A**　提交和工作文件都自动变为丙
- **B**　提交保存乙，工作文件仍是丙
- **C**　提交是乙，工作文件也会被强制还原到乙

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 B。** add 把当时的文件内容送入暂存区。之后的普通提交取已暂存内容，工作区较新的变化还保留着。

**如果你选了 A**　保存到磁盘只更新工作区。要把丙也交进这次提交，需要再次暂存。

**如果你选了 C**　提交不会为了消除差异就覆盖未暂存的编辑，之后仍能查看乙和丙之间的差别。

</details>

---

**继续动手**　[解决一次 Git 同行冲突，再由独立克隆验收](../practice/04-git/README.md)　·　[独立完成一道变式](../practice/04-git/README.md#try-c0711)

**原始资料**　[Pro Git · 1](https://git-scm.com/book/en/v2/Getting-Started-What-is-Git%3F)　·　[Pro Git · 2](https://git-scm.com/book/en/v2/Git-Basics-Recording-Changes-to-the-Repository)

[← 版本控制系统](version-control.md)　·　[专题目录](README.md)　·　[分支 →](branches.md)

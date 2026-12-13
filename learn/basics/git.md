# 第一次用 Git，只保存一个文件的两个版本

[← 上一篇](bash.md)　·　[基础目录](README.md)　·　[查术语与代码符号](symbols.md)　·　[下一篇 →](config.md)

[先猜结果，再一步步核对](../walk.md#walk-git)

这次不需要 GitHub 账号，也不会把文件发到网上。我们只在一个全新的文件夹里保存一句话，改一个词，确认还能读到旧句子。每一步都能在终端里看见结果。

## 先把编辑器、终端和仓库分开

编辑器负责打开和修改文件，终端让你输入命令，Git 是通过这些命令调用的版本控制工具。文件夹里由 Git 管理的一组历史叫仓库。这次我们让可见的工作文件和保存历史的隐藏目录待在一起。

先按 [Git 的安装说明](https://git-scm.com/downloads) 准备 Git 2.32 或更新版本。Windows 可以从开始菜单打开随 Git for Windows 安装的 Git Bash，也可以在专用练习目录右键打开 Git Bash。macOS 和 Linux 可以用支持下列命令的终端。以下命令按 Bash 写，特别是 printf。若更想用编辑器，所有写文件的步骤都可改为手工保存同样的纯文本。

## 在哪里运行

选一个不在其他代码仓库内的练习目录。先逐行执行，某一步报错就停下查清，提示符里的美元符号无须输入。

```bash
git --version
pwd
mkdir shelf-first
cd shelf-first
pwd
git init -b main
git status
```

- `git --version` 应打印版本号。若找不到命令，确认安装完成，关闭并重开终端。
- 第一次 `pwd` 显示起点。`mkdir` 创建子目录，`cd` 进入。第二次 pwd 应以 shelf-first 结尾。若已有同名目录，请换一个全新名字并在两行中保持一致。
- `git` 是程序名，空格后面的 `init` 是要做的事。`-b main` 是选项和选项值，给初始分支取名 main。分支名用来跟踪一条开发线的进度。
- `git status` 只查看当前状态。首次会提示尚无提交。用 `ls -a` 可以看见隐藏的 `.git`，别手工改里面的文件。

## 只给这次练习设置署名

```bash
git config --local user.name "Study Reader"
git config --local user.email "reader@example.invalid"
```

每个提交都会带作者等信息。这是虚构的本地练习身份。`--local` 只设置当前仓库。引号让有空格的名字保持为一个参数。作者署名不会替你登录任何网站。真实公开协作要使用适合公开的署名及邮箱设置。

## 保存第一次

```bash
printf 'Blue Sea\n' > title.txt
cat title.txt
git status --short
git add title.txt
git status --short
git commit -m "Save the first title"
git log --oneline -1
```

第一行让 printf 打印文字，`\n` 表示换行。`>` 把结果写入当前目录的 title.txt，若同名文件早已存在就会覆盖，所以只在新练习目录使用。`cat` 把文件显示在屏幕。

第一次简短状态中 `?? title.txt` 表示 Git 还没跟踪这个文件。`git add` 选中此刻的内容，准备交给下次提交。第二次应看到 `A  title.txt`，A 表示新增并已暂存。

`commit` 把选中的内容记成一次版本。`-m` 后是给人看的说明。`log` 查看历史，`--oneline` 让每次提交只占一行，`-1` 只看最新的一次。左边会出现一小串字母数字，是提交标识的缩写。你的值和别人不同很正常。

## 保存第二次，读回第一次

```bash
printf 'Deep Sea\n' > title.txt
git diff
git add title.txt
git diff --cached
git commit -m "Use the new title"
git log --oneline -2
git show HEAD~1:title.txt
cat title.txt
```

`diff` 的行首减号表示旧内容，加号表示新内容。add 前看普通 diff，add 后看带 `--cached` 的 diff。两者比较的位置不同。若显示进入一个可上下滚动的界面，按 q 返回终端。

`HEAD` 在这个实验中指向当前最新提交。`~1` 表示沿第一个父提交往前走一步。冒号后面是仓库里的文件路径。因此倒数第二行打印 Blue Sea，最后一行打印 Deep Sea。查看旧版本没有覆盖你打开的工作文件。

如果提示找不到 HEAD~1，先检查 `git log --oneline -2` 是否真的出现两条。若第二次改了文件却没 add，提交时可能提示没有暂存改动。先看 `git status` 和 `git diff` 再走下一步。

<details>
<summary>自己做　让第三个版本叫 Red Sea，如何同时证明第二版还在？</summary>

在同一个练习目录把文件改成 Red Sea，保存后执行 `git diff`、`git add title.txt`、`git diff --cached` 和 `git commit -m "Try red"`。现在 `git show HEAD~1:title.txt` 应为 Deep Sea，`git show HEAD~2:title.txt` 应为 Blue Sea，`cat title.txt` 仍是 Red Sea。`git status --short` 在没有额外文件或修改时不输出内容。

</details>

[创建仓库](https://git-scm.com/docs/git-init)　·　[记录改动](https://git-scm.com/book/en/v2/Git-Basics-Recording-Changes-to-the-Repository)　·　[查看历史对象](https://git-scm.com/docs/git-show)

---

[先猜结果，再一步步核对](../walk.md#walk-git)　·　[← 上一篇](bash.md)　·　[基础目录](README.md)　·　[查术语与代码符号](symbols.md)　·　[下一篇 →](config.md)

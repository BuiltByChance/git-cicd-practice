# GitHub 从本地提交到别人能评审的改动

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/04-git/README.md)　·　[独立练习](../practice/04-git/README.md#try-c0713)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[保存、修改和重新打开第一个网页](basics/files.md)　·　[打开终端、进入目录、读命令、停止服务](basics/terminal.md)　·　[Bash 引号、变量、管道和参数](basics/bash.md)　·　[目录、版本与 Git 命令](basics/git.md)

**需要时回看**　[Git](git.md)　·　[分支](branches.md)

你已经在电脑上改好书名并提交。校对打开网页，还是只能看见旧版。要让他看到，需要分清楚三件事。你提交到哪份仓库，推到了哪条分支，他正在看的又是哪条分支？

Git 负责记录和交换版本。GitHub 提供仓库托管、讨论、权限管理、自动检查和评审等协作能力。一次 **Pull Request**，常写作 PR，描述的是「希望把这条分支的改动并进目标分支」。发起 PR 后还可以继续讨论和修改。

## 先在本机弄懂推送与获取

准备一个不在其他项目内的全新空目录。用 Bash 逐行执行。下面两份仓库都建在你自己的练习目录里，不会向互联网写入。

```bash
git init --bare -b main shelf.git
git clone shelf.git author
cd author
git config --local user.name "Practice Writer"
git config --local user.email "writer@example.invalid"
printf 'Blue Sea\n' > title.txt
git add title.txt
git commit -m "Original title"
git remote -v
git push -u origin main
cd ..
git clone shelf.git reader
```

`--bare` 建立只用来接收和提供版本的裸仓库，没有供你直接改书名的普通工作树。第一次 clone 空库时会提示仓库为空。`author` 是你的工作仓库，`reader` 是校对的另一份。`origin` 是克隆来源的约定简称，可以用 `git remote -v` 确认地址，这里必须是刚建的本机路径。

`push` 把本机提交和分支更新发给对方。`-u` 让当前分支记录今后跟踪哪个上游分支。`cd ..` 返回练习根目录。如果你本地 Git 版本在克隆空库时选择了不同的初始分支，可在 author 首次提交后运行 `git branch --show-current` 核对，必要时在该练习仓库用 `git branch -m main` 改名后再推。

## 推出了分支，为什么默认页面仍是旧标题

```bash
cd author
git switch -c fix/title
printf 'Blue Sea [17]\n' > title.txt
git add title.txt
git commit -m "Include the catalog id"
git push -u origin fix/title
cd ../reader
git fetch origin
cat title.txt
git show origin/fix/title:title.txt
git diff origin/main...origin/fix/title -- title.txt
```

`fix/title` 是一条分支的名字，斜杠把词分开。`fetch` 把远端的新历史和跟踪引用取回来，一般不会改动当前工作文件。reader 仍在 main，cat 只读到 Blue Sea。用 `git show` 指定新分支，才看见编号。三个点的 diff 从双方共同起点比较到右边，帮助校对聚焦这条分支带来的变化。

## 把同一件事搬到 GitHub

下面是需要自己有写入权限的在线练习，用一份只含公开练习内容的仓库。不要对正在学习的资料仓库直接操作。上面的本机裸仓库没有网页 PR 功能。

1. 在 GitHub 账户里创建自己的练习仓库，按希望的可见范围设置，初始化 README，让目标分支已有一次提交。公开仓库的文件和历史可被其他人看到。确认默认分支名，以下假设为 main。
2. 打开 Code，复制你选择的克隆地址。在新的练习目录输入 `git clone`，空一格粘贴地址，再按回车。按你配置的正常登录流程认证。进入刚克隆出来的目录，检查 `git remote -v` 和 `git status`，设置适合公开的提交署名。
3. 执行 `git switch -c fix/title`，在 README 新增「书号 17」，保存。运行 `git diff` 检查，`git add README.md` 后用 `git diff --cached` 确认只含预期行。执行 `git commit -m "Explain book 17"`，再执行 `git push -u origin fix/title`。此时目标 main 仍未改变。
4. 在网页打开 Pull requests，新建 PR。**base** 是要接收改动的 main，**compare** 是提供改动的 fix/title。检查 Files changed 中的差异，在说明里写清为什么补书号、怎样验证。若有自动检查，在 Checks 查看通过与失败的原因。
5. 评审需要修改时，在同一分支改文件、提交、再次推送，原 PR 会更新。完成项目要求的审批和检查，由有权限的人按约定合并。在自己的练习库里切回 `git switch main`，执行 `git pull --ff-only`，重新打开 README 验证。

`pull --ff-only` 要求能直接快进本地分支。如果本地也有独立提交，它可能拒绝。先 fetch、检查状态与历史，别用强制推送掩盖差异。合并方式若是 squash，网页会把多次改动整理成新提交，验证时要看最终文件与检查结果。

<details>
<summary>练习　PR 提示没有可比较的内容，怎样确定是哪一步没做？</summary>

在自己的本地改动分支执行 `git status` 和 `git log --oneline origin/main..HEAD`。前者检查是否留在工作区，后者看本地是否有 main 以外的提交。再 fetch，比较 `git log --oneline origin/main..origin/fix/title`。若只有本地有记录，检查推送目标和结果。两边都有差异时，核对网页上仓库、base 和 compare 的选择。

</details>

[GitHub 第一个仓库与 PR](https://docs.github.com/en/get-started/start-your-journey/hello-world)　·　[创建拉取请求](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/proposing-changes-to-your-work-with-pull-requests/creating-a-pull-request)　·　[Git fetch](https://git-scm.com/docs/git-fetch)

## 换个情况，自己判断

已把新提交推到 GitHub 的 feature 分支。同伴打开仓库默认的 main，看到的仍是旧版。先怎么核对？

- **A**　让同伴切到 feature 或打开对应的拉取请求，比较提交标识
- **B**　重新保存本地文件，网页里的 main 就会自动更新
- **C**　必须删除 main 才能让同伴读到 feature 的内容

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 A。** 推送会更新指定的远程分支。两条分支可以停在不同提交，合入后 main 才会包含这项修改。

**如果你选了 B**　本地保存还没有产生任何远程分支变化。

**如果你选了 C**　仓库可以同时保留多个分支。选择对应分支就能查看，无需改动默认分支。

</details>

---

**继续动手**　[解决一次 Git 同行冲突，再由独立克隆验收](../practice/04-git/README.md)　·　[独立完成一道变式](../practice/04-git/README.md#try-c0713)

**原始资料**　[GitHub Docs · 1](https://docs.github.com/en/get-started/start-your-journey/what-is-github)　·　[GitHub Docs · 2](https://docs.github.com/en/get-started/using-github/github-flow)

[← 分支](branches.md)　·　[专题目录](README.md)　·　[本地版本控制 →](local-vcs.md)

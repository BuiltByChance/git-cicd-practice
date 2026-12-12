# 04　解决一次 Git 同行冲突，再由独立克隆验收

[← 上一章](../03-bitkeeper/README.md)　·　[专题首页](../../README.md)　·　[按词找练习](../index.md)　·　[本章自测](../quiz.md#quiz-04)　·　[下一章 →](../05-deps/README.md)

**验收目标**　能从空库提交、分支、解决冲突、推送标签，用第二份仓库验证结果，并为已共享的错误追加撤销提交。

**实测**　Git 2.43.0，临时裸仓库、两个工作仓库、真实三方合并冲突、双亲提交、标签核对与 revert。GitHub 协作提供操作步骤

<a id="learn-c0711"></a><a id="learn-c0712"></a>

<details>
<summary>先修回顾与原始资料 · Git / 分支</summary>

**Git**　Git 以快照组织历史。工作区是正在编辑的文件，暂存区记录下次普通提交将使用的内容，本地仓库保存提交及其关联对象。

[Pro Git · 1](https://git-scm.com/book/en/v2/Getting-Started-What-is-Git%3F)　·　[Pro Git · 2](https://git-scm.com/book/en/v2/Git-Basics-Recording-Changes-to-the-Repository)

**分支（Branch）**　Git 本地分支是指向提交的可移动引用。通常 `HEAD` 指向当前分支，在这个分支上创建提交时，分支前进到新提交。

[Pro Git](https://git-scm.com/book/en/v2/Git-Branching-Branches-in-a-Nutshell)

</details>

## 先读懂一次提交

在 Bash、Git 2.32+、awk 和 mktemp 可用的环境运行 `bash merge.sh`。脚本在新的练习目录中设置示例身份，远端是本机裸仓库，不会发起网络推送。输出里出现 CONFLICT 是题目的中间结果。最后应显示 `conflict resolved, tag verified, bad edit reverted`。

1. 工作树中的改动尚未被选中时看 `git diff`。`git add title.txt` 把此刻的文件内容放入索引，此后再编辑还需重新 add。用 `git diff --cached` 预览本次会提交的变化。
2. commit 保存索引描述的快照，记录父提交、作者和说明。分支名指向一个提交。通常 HEAD 指向当前分支。`git switch -c revision` 创建并切换到新分支，两个名字此刻仍指同一提交。
3. revision 分支改版次，main 分支改编号。两者脱离共同起点各走一步。回到 main 合并 revision 时，Git 发现同一行有互不相同的编辑，需要业务决定应保留什么。见 [分支与合并](https://git-scm.com/book/en/v2/Git-Branching-Basic-Branching-and-Merging)。

```text
            B  revision（改版次）
          /   \
A 原名  ── C ── M  main、v1.0.0（两项都保留）
          改编号
```

**[merge.sh](merge.sh)**

```bash
#!/usr/bin/env bash
set -euo pipefail
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
export GIT_AUTHOR_NAME='Study Author' GIT_COMMITTER_NAME='Study Author'
export GIT_AUTHOR_EMAIL='author@example.invalid' GIT_COMMITTER_EMAIL='author@example.invalid'
d="$(mktemp -d)"
printf 'Lab: %s\n' "$d"
cd "$d"
git init --bare -b main upstream.git
git init -b main author
cd author
git remote add origin "$d/upstream.git"
printf 'Blue Sea\n' >title.txt
git add title.txt
git diff --cached
git commit -m "Add original title"
git push -u origin main

git switch -c revision
printf 'Blue Sea, revised\n' >title.txt
git diff
git add title.txt
git commit -m "Show edition"
git switch main
printf 'Blue Sea [17]\n' >title.txt
git add title.txt
git commit -m "Show catalog id"
git log --oneline --graph --all

if git merge --no-edit revision; then
  echo "Expected a conflict" >&2
  exit 1
fi
test "$(git diff --name-only --diff-filter=U)" = "title.txt"
git status --short
git show :1:title.txt
git show :2:title.txt
git show :3:title.txt
printf 'Blue Sea, revised [17]\n' >title.txt
git add title.txt
git diff --cached --check
git commit -m "Keep edition and catalog id"
test "$(git rev-list --parents -n 1 HEAD | awk '{print NF}')" = 3
git tag -a v1.0.0 -m "Reviewed title"
git push origin main refs/tags/v1.0.0

git clone "$d/upstream.git" "$d/reader"
cd "$d/reader"
test "$(cat title.txt)" = 'Blue Sea, revised [17]'
test "$(git rev-parse HEAD)" = "$(git rev-parse 'v1.0.0^{commit}')"
printf 'wrong\n' >title.txt
git add title.txt
git commit -m "Demonstrate a bad edit"
git revert --no-edit HEAD
git diff --exit-code v1.0.0 HEAD -- title.txt
test -z "$(git status --porcelain)"
git log --oneline --graph --all
echo "conflict resolved, tag verified, bad edit reverted"
```

## 别在冲突里盲选一边

在 `git add` 解决冲突前有三份可读输入。可复制脚本并在 `git status --short` 后插入 `exit 0`，进入输出的 Lab 目录下的 author 手动练习。

| 命令 | 本次普通 merge 的含义 | 应见内容 |
| --- | --- | --- |
| `git show :1:title.txt` | 共同祖先 | Blue Sea |
| `git show :2:title.txt` | 当前 main | Blue Sea [17] |
| `git show :3:title.txt` | 正在并入的 revision | Blue Sea, revised |

按需求写成 `Blue Sea, revised [17]`。`git add` 用已解决的文件代替未合并的索引条目。`git diff --cached --check` 能发现部分空白错误和残留标记，还需自己核对文字。提交后 `git rev-list --parents -n 1 HEAD` 应给出提交自身加两个父提交。若只想放弃本次练习，且合并前工作区干净，可用 `git merge --abort`。遇到 rebase 时要重新判断当前重放的提交，避免机械套用两侧含义。参考 [高级合并](https://git-scm.com/book/en/v2/Git-Tools-Advanced-Merging) 和 [merge 手册](https://git-scm.com/docs/git-merge)。

## 推送、标签和撤销分别验证什么

`git push -u origin main` 推送分支并设置上游。裸仓库没有日常编辑使用的工作树。`git tag -a` 创建有附注的标签，本题显式推送对应引用。在新克隆里 `v1.0.0^{commit}` 解析到标签指向的提交，和 HEAD 相等才能证明读者拿到了这个版本。标签本身不保证代码通过测试。见 [tag 手册](https://git-scm.com/docs/git-tag)。

最后在 reader 中提交一次错误，再用 [git revert](https://git-scm.com/docs/git-revert) 新建抵消改动的提交。此时 HEAD 已经改变，文件却和标签内容相同。示例只撤销普通单亲提交。共享分支修正通常要保留审计历史，并再次验证后续提交是否依赖被撤销的行为。

<a id="learn-c0713"></a>

<details>
<summary>先修回顾与原始资料 · 代码托管平台与 GitHub</summary>

**代码托管平台与 GitHub**　GitHub 托管 Git 仓库，并围绕分支提供拉取请求（Pull Request）、评审和问题跟踪。团队可以通过拉取请求讨论差异，检查完成后再合并到目标分支。

[GitHub Docs · 1](https://docs.github.com/en/get-started/start-your-journey/what-is-github)　·　[GitHub Docs · 2](https://docs.github.com/en/get-started/using-github/github-flow)

</details>

## 换成 GitHub 协作

在自己有权限的练习仓库按 [GitHub flow](https://docs.github.com/en/get-started/using-github/github-flow) 操作。先确认目标仓库允许练习提交。没有写权限的项目应在自己的 fork 练习。下面命令从已经克隆的、工作树干净的独立仓库执行。

```sh
git remote -v
git switch main
git pull --ff-only
git switch -c fix/catalog-title
```

改动一个文件，检查 `git diff`，只 add 预期的路径，提交后检查 `git log --oneline origin/main..HEAD`。核对 origin 属于自己的练习库后运行 `git push -u origin fix/catalog-title`。在 GitHub [创建拉取请求](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/proposing-changes-to-your-work-with-pull-requests/creating-a-pull-request)，确认 base 是目标 main，compare 是自己的功能分支。填写旧结果、新结果、冲突时保留了哪些字段、测试和回退方式。Files changed 复核范围，Checks 检查自动化结果。按项目评审与合并规则完成后，重新同步 main，从文件内容和测试验证。若采用 squash，合并后的历史形状会与本题的双亲提交不同。

**验收变式**　把编号移到独立第二行，让两方分别改不同位置。预测会不会冲突，再运行。若这次自动合并成功，应把脚本里「必须发生冲突」的断言改成「没有未解决的路径且两个字段都正确」。自动合并仍可能违反业务约束。

---

[← 上一章](../03-bitkeeper/README.md)　·　[专题首页](../../README.md)　·　[按词找练习](../index.md)　·　[本章自测](../quiz.md#quiz-04)　·　[下一章 →](../05-deps/README.md)

# 版本控制与持续交付实战笔记

在一个临时目录写一句话、保存版本、修改并比较差异。再把一次能通过检查的版本变成可重复交付的文件。

**第一次学**　[从保存文件、运行命令开始](learn/basics/README.md)　·　[看懂术语和符号](learn/basics/symbols.md)　·　[逐步看](learn/walk.md)　·　[第 1 篇　版本控制，到底要记住文件的哪几件事](learn/version-control.md)　·　[全部 28 篇讲解](learn/README.md)

**短路线**　[保存一次修改，再找回旧内容](learn/README.md)　查出工作文件、已选中的内容、已提交的版本，再把两个分支的改动都保留下来。

用一行书名练习版本、依赖与交付。版次和编号由两个人并行修改，合并后要生成一个页面，并证明发布的正是验过的那一份。

- **先掌握日常工作**　04 → 05 → 06。用 Bash、Git、Node.js 和 npm 完成，不需要托管账户。每步都可以故意制造一次失败。
- **需要搭建流水线**　07 有 Jenkins、GitLab CI/CD 和 GitHub Actions 三种独立写法，保留样例路径即可阅读。所有发布目标都是练习目录。
- **补齐协作模型**　01 → 02 → 03。用相同的书名在 SCCS、RCS、CVS、SVN 和 BitKeeper 中工作，找出旧版本、提交单位和同步时机的差异。建议在临时 Linux 环境运行。

[下载源码与笔记 ZIP](https://github.com/BuiltByChance/git-cicd-practice/archive/refs/heads/main.zip)　·　[首次运行指南](https://github.com/BuiltByChance/web-protocols-review/blob/main/GETTING_STARTED.md)　·　[按词查找](practice/index.md)　·　[闭卷自测](practice/quiz.md)　·　[离线阅读](https://github.com/BuiltByChance/git-cicd-practice/raw/refs/heads/main/workshop.html)　·　[18 个专题总目录](https://github.com/BuiltByChance/web-protocols-review/blob/main/WORKSHOPS.md)

**7 章 · 28 个条目 · 28 道分项练习与对应解法 · 1 道改错挑战 · 1 项综合验收**

## 按技术从头看

先看讲解中的例子，做篇末情境题，对照三种说法的理由。再合上答案自己改一个条件，到配套实作对照源码。

**01　改一行书名，再找回改动前的原文**

[版本控制系统](learn/version-control.md)　·　[本地版本控制](learn/local-vcs.md)　·　[SCCS](learn/sccs.md)　·　[RCS](learn/rcs.md)

**02　让作者和校对通过同一个中央仓库交换改动**

[集中式版本控制](learn/centralized-vcs.md)　·　[CVS](learn/cvs.md)　·　[Apache Subversion](learn/subversion.md)

**03　从 Linux 内核协作史理解克隆、本地提交与拉取**

[分布式版本控制](learn/distributed-vcs.md)　·　[BitKeeper](learn/bitkeeper.md)　·　[Linus Torvalds](learn/linus-torvalds.md)

**04　解决一次 Git 同行冲突，再由独立克隆验收**

[Git](learn/git.md)　·　[分支](learn/branches.md)　·　[代码托管平台与 GitHub](learn/github.md)

**05　从一行彩色书名追查七个 npm 包**

[依赖管理](learn/dependency-management.md)　·　[第三方库](learn/third-party-library.md)　·　[直接依赖与传递依赖](learn/transitive-dependencies.md)　·　[运行时依赖与开发依赖](learn/production-dev-dependencies.md)　·　[语义化版本与版本范围](learn/semver.md)　·　[锁文件](learn/lockfile.md)

**06　只构建一次，把验过的页面送到两个目录**

[DevOps](learn/devops.md)　·　[筒仓效应](learn/silos.md)　·　[CI/CD 工具链](learn/cicd-toolchain.md)　·　[持续集成](learn/continuous-integration.md)　·　[持续交付](learn/continuous-delivery.md)　·　[持续部署](learn/continuous-deployment.md)

**07　在 Jenkins、GitLab CI/CD 和 GitHub Actions 里传同一份制品**

[Jenkins](learn/jenkins.md)　·　[GitLab CI/CD](learn/gitlab-ci.md)　·　[GitHub Actions](learn/github-actions.md)

## 第一次动手

从仓库下载 ZIP 并解压。准备 Git 2.32+、Bash、awk 与 mktemp，进入 [practice/04-git](practice/04-git/README.md)。

`bash merge.sh`

**通过条件**　出现预期冲突，解决后用第二份工作树核对标签，撤销错误改动。

## 改错挑战

**[文件名和大小都没变，发布的还是验过的那一份吗](practice/challenge/README.md)**　按文件清单、SHA-256 和提交号复核整个制品目录，识别同大小替换、漏文件和混入的旧产物。

在 `practice/challenge` 中先运行检查，观察失败再改代码。初始版本故意保留问题。Python 3.13。已验证初始实现触发失败，参考实现通过同一套 6 项检查。

## 合并一次有冲突的改动，复现依赖并交付同一份制品

各章以对应的章节文件夹为工作目录。先预测结果，再运行示例。完成章末的改写任务后，用下方综合练习检验自己能否脱离原代码。

| 章节 | 完成时能验证什么 | 验证范围 |
| --- | --- | --- |
| [01　改一行书名，再找回改动前的原文](practice/01-local/README.md) | 能定位历史文件，找出一次改动的说明，在保留最新版本的同时导出旧版本。 | 实测 |
| [02　让作者和校对通过同一个中央仓库交换改动](practice/02-central/README.md) | 能导入项目、签出两份副本、提交、更新、恢复旧版，解释文件修订与仓库修订的区别。 | 实测 |
| [03　从 Linux 内核协作史理解克隆、本地提交与拉取](practice/03-bitkeeper/README.md) | 能解释两份仓库为什么暂时不同，区分文件修订、变更集和仓库之间的同步。 | 实测 |
| [04　解决一次 Git 同行冲突，再由独立克隆验收](practice/04-git/README.md) | 能从空库提交、分支、解决冲突、推送标签，用第二份仓库验证结果，并为已共享的错误追加撤销提交。 | 实测 |
| [05　从一行彩色书名追查七个 npm 包](practice/05-deps/README.md) | 能读依赖路径、预测版本范围、检查锁文件差异，并在不安装开发工具的情况下启动程序。 | 实测 |
| [06　只构建一次，把验过的页面送到两个目录](practice/06-delivery/README.md) | 能建立失败即停的流水线，区分持续集成、持续交付与持续部署，证明发布内容与测试内容一致。 | 实测 |
| [07　在 Jenkins、GitLab CI/CD 和 GitHub Actions 里传同一份制品](practice/07-pipelines/README.md) | 能从空配置安排检查与发布顺序，解释跨工作区怎样取回同一份文件，判断为什么任务跳过、阻塞或缺少制品。 | 部分实测 |

## 独立验收

现在还要把语言代码并入书名。主分支新增编号校验，另一分支添加语言，制造同一行冲突。最终页面应展示 `Blue Sea, revised [17] (en)`。不要照抄已有脚本的固定输出。

1. 留下能看清两条分支和一次合并的历史，使用新克隆从标签复核，确保没有意外提交 node_modules 或产物。
2. 标出一条直接依赖和一条传递依赖的来源。加入缺失语言、边界编号和成功输出的测试。干净安装后运行，省略开发依赖也应能启动。
3. 只构建一次。比较归档、预览、演示的 SHA-256，破坏一个副本证明发布中止，回退到旧版本再回读内容。
4. 选一种流水线实现。提交一张表，记录提交号、锁文件变化、第一处失败、审批或触发方式、目标目录、摘要。解释为什么版本标签不等于发行许可，为什么部署成功也不能替代业务验证。

## 怎样核对

每章开头注明实际验证的环境和边界。章内可展开概念回顾和原始资料。示例使用练习数据，真实系统还需根据版本、权限、容量与部署环境核对。

**离线复习**　解压后打开 `workshop.html`，点「入门 → 动手改代码」试运行简单的网页。可以在代码旁查语法、选择情境题答案并查看理由、在本机记录进度。首次装依赖和查阅外部资料可能需要网络。

## 接着练

[16　容器、编排与云平台](https://github.com/BuiltByChance/cloud-native-devops-review)　·　[17　服务监控、日志与前端观测](https://github.com/BuiltByChance/observability-practice)

[跨专题总目录](https://github.com/BuiltByChance/web-protocols-review/blob/main/WORKSHOPS.md)　·　[双窗口综合项目](https://github.com/BuiltByChance/web-protocols-review/blob/main/practice/project/README.md)

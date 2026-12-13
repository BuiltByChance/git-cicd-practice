# 版本控制与持续交付 · 技术与任务对照

[回到专题首页](../README.md)　·　[闭卷自测](quiz.md)

按技术名搜索，点左栏进入对应操作。右栏直达规范、官方手册、维护方文档或原始论文。

[改错挑战 · 文件名和大小都没变，发布的还是验过的那一份吗](challenge/README.md)

## [01　改一行书名，再找回改动前的原文](01-local/README.md)

| 技术或概念 | 动手验证 | 资料 |
| --- | --- | --- |
| [版本控制系统（VCS，Version Control System）](01-local/README.md#learn-c0701) | [做题](01-local/README.md#try-c0701) | [Pro Git](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control) |
| [本地版本控制（Local VCS）](01-local/README.md#learn-c0702) | [做题](01-local/README.md#try-c0702) | [Pro Git](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control) |
| [SCCS（Source Code Control System）](01-local/README.md#learn-c0703) | [做题](01-local/README.md#try-c0703) | [docs.oracle.com · 1](https://docs.oracle.com/cd/E26505_01/html/816-5165/sccs-get-1.html)　·　[docs.oracle.com · 2](https://docs.oracle.com/cd/E26505_01/html/816-5165/sccs-delta-1.html) |
| [RCS（Revision Control System）](01-local/README.md#learn-c0704) | [做题](01-local/README.md#try-c0704) | [gnu.org](https://www.gnu.org/software/rcs/manual/rcs.html) |

## [02　让作者和校对通过同一个中央仓库交换改动](02-central/README.md)

| 技术或概念 | 动手验证 | 资料 |
| --- | --- | --- |
| [集中式版本控制（CVCS，Centralized VCS）](02-central/README.md#learn-c0705) | [做题](02-central/README.md#try-c0705) | [Pro Git](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control) |
| [CVS（Concurrent Versions System）](02-central/README.md#learn-c0706) | [做题](02-central/README.md#try-c0706) | [gnu.org](https://www.gnu.org/software/trans-coord/manual/cvs/html_node/index.html) |
| [Apache Subversion（SVN）](02-central/README.md#learn-c0707) | [做题](02-central/README.md#try-c0707) | [svnbook.red-bean.com](https://svnbook.red-bean.com/en/1.8/svn.basic.in-action.html) |

## [03　从 Linux 内核协作史理解克隆、本地提交与拉取](03-bitkeeper/README.md)

| 技术或概念 | 动手验证 | 资料 |
| --- | --- | --- |
| [分布式版本控制（DVCS，Distributed VCS）](03-bitkeeper/README.md#learn-c0708) | [做题](03-bitkeeper/README.md#try-c0708) | [Pro Git · 1](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control)　·　[Pro Git · 2](https://git-scm.com/docs/git-clone) |
| [BitKeeper](03-bitkeeper/README.md#learn-c0709) | [做题](03-bitkeeper/README.md#try-c0709) | [bitkeeper.org](https://www.bitkeeper.org/)　·　[Pro Git](https://git-scm.com/book/en/v2/Getting-Started-A-Short-History-of-Git) |
| [Linus Torvalds](03-bitkeeper/README.md#learn-c0710) | [做题](03-bitkeeper/README.md#try-c0710) | [Pro Git](https://git-scm.com/book/en/v2/Getting-Started-A-Short-History-of-Git)　·　[GitHub Docs](https://docs.github.com/en/get-started/start-your-journey/what-is-github) |

## [04　解决一次 Git 同行冲突，再由独立克隆验收](04-git/README.md)

| 技术或概念 | 动手验证 | 资料 |
| --- | --- | --- |
| [Git](04-git/README.md#learn-c0711) | [做题](04-git/README.md#try-c0711) | [Pro Git · 1](https://git-scm.com/book/en/v2/Getting-Started-What-is-Git%3F)　·　[Pro Git · 2](https://git-scm.com/book/en/v2/Git-Basics-Recording-Changes-to-the-Repository) |
| [分支（Branch）](04-git/README.md#learn-c0712) | [做题](04-git/README.md#try-c0712) | [Pro Git](https://git-scm.com/book/en/v2/Git-Branching-Branches-in-a-Nutshell) |
| [代码托管平台与 GitHub](04-git/README.md#learn-c0713) | [做题](04-git/README.md#try-c0713) | [GitHub Docs · 1](https://docs.github.com/en/get-started/start-your-journey/what-is-github)　·　[GitHub Docs · 2](https://docs.github.com/en/get-started/using-github/github-flow) |

## [05　从一行彩色书名追查七个 npm 包](05-deps/README.md)

| 技术或概念 | 动手验证 | 资料 |
| --- | --- | --- |
| [依赖管理（Dependency Management）](05-deps/README.md#learn-c0801) | [做题](05-deps/README.md#try-c0801) | [maven.apache.org](https://maven.apache.org/guides/introduction/introduction-to-dependency-mechanism.html)　·　[docs.npmjs.com](https://docs.npmjs.com/cli/v11/commands/npm-ls/) |
| [第三方库（Third-party Library）](05-deps/README.md#learn-c0802) | [做题](05-deps/README.md#try-c0802) | [docs.npmjs.com](https://docs.npmjs.com/about-packages-and-modules/)　·　[GitHub Docs](https://docs.github.com/en/code-security/concepts/supply-chain-security/dependency-graph) |
| [直接依赖与传递依赖（Direct / Transitive Dependencies）](05-deps/README.md#learn-c0803) | [做题](05-deps/README.md#try-c0803) | [GitHub Docs](https://docs.github.com/en/code-security/concepts/supply-chain-security/dependency-graph)　·　[docs.npmjs.com](https://docs.npmjs.com/cli/v11/commands/npm-explain/) |
| [运行时依赖与开发依赖（dependencies / devDependencies）](05-deps/README.md#learn-c0804) | [做题](05-deps/README.md#try-c0804) | [docs.npmjs.com · 1](https://docs.npmjs.com/specifying-dependencies-and-devdependencies-in-a-package-json-file/)　·　[docs.npmjs.com · 2](https://docs.npmjs.com/cli/v11/commands/npm-ci/) |
| [语义化版本与版本范围（SemVer）](05-deps/README.md#learn-c0805) | [做题](05-deps/README.md#try-c0805) | [semver.org](https://semver.org/lang/zh-CN/)　·　[npm/node-semver](https://github.com/npm/node-semver) |
| [锁文件（Lockfile）](05-deps/README.md#learn-c0806) | [做题](05-deps/README.md#try-c0806) | [docs.npmjs.com · 1](https://docs.npmjs.com/cli/v11/configuring-npm/package-lock-json/)　·　[docs.npmjs.com · 2](https://docs.npmjs.com/cli/v11/commands/npm-ci/) |

## [06　只构建一次，把验过的页面送到两个目录](06-delivery/README.md)

| 技术或概念 | 动手验证 | 资料 |
| --- | --- | --- |
| [DevOps](06-delivery/README.md#learn-c0401) | [做题](06-delivery/README.md#try-c0401) | [AWS](https://aws.amazon.com/devops/what-is-devops/) |
| [筒仓效应（Silo Effect）](06-delivery/README.md#learn-c0402) | [做题](06-delivery/README.md#try-c0402) | [AWS](https://aws.amazon.com/devops/what-is-devops/) |
| [CI/CD 工具链](06-delivery/README.md#learn-c0403) | [做题](06-delivery/README.md#try-c0403) | [docs.gitlab.com](https://docs.gitlab.com/ci/)　·　[AWS](https://aws.amazon.com/devops/continuous-delivery/) |
| [持续集成（Continuous Integration / CI）](06-delivery/README.md#learn-c0404) | [做题](06-delivery/README.md#try-c0404) | [AWS](https://aws.amazon.com/devops/continuous-integration/) |
| [持续交付（Continuous Delivery）](06-delivery/README.md#learn-c0405) | [做题](06-delivery/README.md#try-c0405) | [AWS](https://aws.amazon.com/devops/continuous-delivery/) |
| [持续部署（Continuous Deployment）](06-delivery/README.md#learn-c0406) | [做题](06-delivery/README.md#try-c0406) | [AWS](https://aws.amazon.com/devops/continuous-delivery/)　·　[docs.gitlab.com](https://docs.gitlab.com/administration/feature_flags/) |

## [07　在 Jenkins、GitLab CI/CD 和 GitHub Actions 里传同一份制品](07-pipelines/README.md)

| 技术或概念 | 动手验证 | 资料 |
| --- | --- | --- |
| [Jenkins](07-pipelines/README.md#learn-c0407) | [做题](07-pipelines/README.md#try-c0407) | [jenkins.io · 1](https://www.jenkins.io/doc/book/pipeline/)　·　[jenkins.io · 2](https://www.jenkins.io/doc/book/pipeline/jenkinsfile/) |
| [GitLab CI/CD](07-pipelines/README.md#learn-c0408) | [做题](07-pipelines/README.md#try-c0408) | [docs.gitlab.com · 1](https://docs.gitlab.com/ci/)　·　[docs.gitlab.com · 2](https://docs.gitlab.com/ci/caching/) |
| [GitHub Actions](07-pipelines/README.md#learn-c0409) | [做题](07-pipelines/README.md#try-c0409) | [GitHub Docs · 1](https://docs.github.com/en/actions/about-github-actions/understanding-github-actions)　·　[GitHub Docs · 2](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax) |

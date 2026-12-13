# 版本控制与持续交付 · 技术与任务对照

[从头学](../learn/README.md)　·　[基础语法](../learn/basics/README.md)　·　[回到专题首页](../README.md)　·　[闭卷自测](quiz.md)

按技术名搜索，点左栏进入对应操作。右栏直达规范、官方手册、维护方文档或原始论文。

[改错挑战 · 文件名和大小都没变，发布的还是验过的那一份吗](challenge/README.md)

## [01　改一行书名，再找回改动前的原文](01-local/README.md)

| 技术或概念 | 动手验证 | 资料 |
| --- | --- | --- |
| [版本控制系统（VCS，Version Control System）](../learn/version-control.md) | [做题](01-local/README.md#try-c0701) | [Pro Git](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control) |
| [本地版本控制（Local VCS）](../learn/local-vcs.md) | [做题](01-local/README.md#try-c0702) | [Pro Git](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control) |
| [SCCS（Source Code Control System）](../learn/sccs.md) | [做题](01-local/README.md#try-c0703) | [docs.oracle.com · 1](https://docs.oracle.com/cd/E26505_01/html/816-5165/sccs-get-1.html)　·　[docs.oracle.com · 2](https://docs.oracle.com/cd/E26505_01/html/816-5165/sccs-delta-1.html) |
| [RCS（Revision Control System）](../learn/rcs.md) | [做题](01-local/README.md#try-c0704) | [gnu.org](https://www.gnu.org/software/rcs/manual/rcs.html) |

## [02　让作者和校对通过同一个中央仓库交换改动](02-central/README.md)

| 技术或概念 | 动手验证 | 资料 |
| --- | --- | --- |
| [集中式版本控制（CVCS，Centralized VCS）](../learn/centralized-vcs.md) | [做题](02-central/README.md#try-c0705) | [Pro Git](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control) |
| [CVS（Concurrent Versions System）](../learn/cvs.md) | [做题](02-central/README.md#try-c0706) | [gnu.org](https://www.gnu.org/software/trans-coord/manual/cvs/html_node/index.html) |
| [Apache Subversion（SVN）](../learn/subversion.md) | [做题](02-central/README.md#try-c0707) | [svnbook.red-bean.com](https://svnbook.red-bean.com/en/1.8/svn.basic.in-action.html) |

## [03　从 Linux 内核协作史理解克隆、本地提交与拉取](03-bitkeeper/README.md)

| 技术或概念 | 动手验证 | 资料 |
| --- | --- | --- |
| [分布式版本控制（DVCS，Distributed VCS）](../learn/distributed-vcs.md) | [做题](03-bitkeeper/README.md#try-c0708) | [Pro Git · 1](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control)　·　[Pro Git · 2](https://git-scm.com/docs/git-clone) |
| [BitKeeper](../learn/bitkeeper.md) | [做题](03-bitkeeper/README.md#try-c0709) | [bitkeeper.org](https://www.bitkeeper.org/)　·　[Pro Git](https://git-scm.com/book/en/v2/Getting-Started-A-Short-History-of-Git) |
| [Linus Torvalds](../learn/linus-torvalds.md) | [做题](03-bitkeeper/README.md#try-c0710) | [Pro Git](https://git-scm.com/book/en/v2/Getting-Started-A-Short-History-of-Git)　·　[GitHub Docs](https://docs.github.com/en/get-started/start-your-journey/what-is-github) |

## [04　解决一次 Git 同行冲突，再由独立克隆验收](04-git/README.md)

| 技术或概念 | 动手验证 | 资料 |
| --- | --- | --- |
| [Git](../learn/git.md) | [做题](04-git/README.md#try-c0711) | [Pro Git · 1](https://git-scm.com/book/en/v2/Getting-Started-What-is-Git%3F)　·　[Pro Git · 2](https://git-scm.com/book/en/v2/Git-Basics-Recording-Changes-to-the-Repository) |
| [分支（Branch）](../learn/branches.md) | [做题](04-git/README.md#try-c0712) | [Pro Git](https://git-scm.com/book/en/v2/Git-Branching-Branches-in-a-Nutshell) |
| [代码托管平台与 GitHub](../learn/github.md) | [做题](04-git/README.md#try-c0713) | [GitHub Docs · 1](https://docs.github.com/en/get-started/start-your-journey/what-is-github)　·　[GitHub Docs · 2](https://docs.github.com/en/get-started/using-github/github-flow) |

## [05　从一行彩色书名追查七个 npm 包](05-deps/README.md)

| 技术或概念 | 动手验证 | 资料 |
| --- | --- | --- |
| [依赖管理（Dependency Management）](../learn/dependency-management.md) | [做题](05-deps/README.md#try-c0801) | [maven.apache.org](https://maven.apache.org/guides/introduction/introduction-to-dependency-mechanism.html)　·　[docs.npmjs.com](https://docs.npmjs.com/cli/v11/commands/npm-ls/) |
| [第三方库（Third-party Library）](../learn/third-party-library.md) | [做题](05-deps/README.md#try-c0802) | [docs.npmjs.com](https://docs.npmjs.com/about-packages-and-modules/)　·　[GitHub Docs](https://docs.github.com/en/code-security/concepts/supply-chain-security/dependency-graph) |
| [直接依赖与传递依赖（Direct / Transitive Dependencies）](../learn/transitive-dependencies.md) | [做题](05-deps/README.md#try-c0803) | [GitHub Docs](https://docs.github.com/en/code-security/concepts/supply-chain-security/dependency-graph)　·　[docs.npmjs.com](https://docs.npmjs.com/cli/v11/commands/npm-explain/) |
| [运行时依赖与开发依赖（dependencies / devDependencies）](../learn/production-dev-dependencies.md) | [做题](05-deps/README.md#try-c0804) | [docs.npmjs.com · 1](https://docs.npmjs.com/specifying-dependencies-and-devdependencies-in-a-package-json-file/)　·　[docs.npmjs.com · 2](https://docs.npmjs.com/cli/v11/commands/npm-ci/) |
| [语义化版本与版本范围（SemVer）](../learn/semver.md) | [做题](05-deps/README.md#try-c0805) | [semver.org](https://semver.org/lang/zh-CN/)　·　[npm/node-semver](https://github.com/npm/node-semver) |
| [锁文件（Lockfile）](../learn/lockfile.md) | [做题](05-deps/README.md#try-c0806) | [docs.npmjs.com · 1](https://docs.npmjs.com/cli/v11/configuring-npm/package-lock-json/)　·　[docs.npmjs.com · 2](https://docs.npmjs.com/cli/v11/commands/npm-ci/) |

## [06　只构建一次，把验过的页面送到两个目录](06-delivery/README.md)

| 技术或概念 | 动手验证 | 资料 |
| --- | --- | --- |
| [DevOps](../learn/devops.md) | [做题](06-delivery/README.md#try-c0401) | [AWS](https://aws.amazon.com/devops/what-is-devops/) |
| [筒仓效应（Silo Effect）](../learn/silos.md) | [做题](06-delivery/README.md#try-c0402) | [AWS](https://aws.amazon.com/devops/what-is-devops/) |
| [CI/CD 工具链](../learn/cicd-toolchain.md) | [做题](06-delivery/README.md#try-c0403) | [docs.gitlab.com](https://docs.gitlab.com/ci/)　·　[AWS](https://aws.amazon.com/devops/continuous-delivery/) |
| [持续集成（Continuous Integration / CI）](../learn/continuous-integration.md) | [做题](06-delivery/README.md#try-c0404) | [AWS](https://aws.amazon.com/devops/continuous-integration/) |
| [持续交付（Continuous Delivery）](../learn/continuous-delivery.md) | [做题](06-delivery/README.md#try-c0405) | [AWS](https://aws.amazon.com/devops/continuous-delivery/) |
| [持续部署（Continuous Deployment）](../learn/continuous-deployment.md) | [做题](06-delivery/README.md#try-c0406) | [AWS](https://aws.amazon.com/devops/continuous-delivery/)　·　[docs.gitlab.com](https://docs.gitlab.com/administration/feature_flags/) |

## [07　在 Jenkins、GitLab CI/CD 和 GitHub Actions 里传同一份制品](07-pipelines/README.md)

| 技术或概念 | 动手验证 | 资料 |
| --- | --- | --- |
| [Jenkins](../learn/jenkins.md) | [做题](07-pipelines/README.md#try-c0407) | [jenkins.io · 1](https://www.jenkins.io/doc/book/pipeline/)　·　[jenkins.io · 2](https://www.jenkins.io/doc/book/pipeline/jenkinsfile/) |
| [GitLab CI/CD](../learn/gitlab-ci.md) | [做题](07-pipelines/README.md#try-c0408) | [docs.gitlab.com · 1](https://docs.gitlab.com/ci/)　·　[docs.gitlab.com · 2](https://docs.gitlab.com/ci/caching/) |
| [GitHub Actions](../learn/github-actions.md) | [做题](07-pipelines/README.md#try-c0409) | [GitHub Docs · 1](https://docs.github.com/en/actions/about-github-actions/understanding-github-actions)　·　[GitHub Docs · 2](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax) |

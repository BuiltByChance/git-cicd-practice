# 版本控制与持续交付 · 自测

[回到专题首页](../README.md)　·　[按词找练习](index.md)

先回答，再展开核对。能解释原理后，回到对应小节，改动一个输入或条件，预测并检查结果。

[改错挑战 · 文件名和大小都没变，发布的还是验过的那一份吗](challenge/README.md)

<a id="quiz-01"></a>

## [01　改一行书名，再找回改动前的原文](01-local/README.md)

**1**　为什么能查出标题是谁改的，却找不回同目录下一份从未提交的草稿？

<details>
<summary>展开核对</summary>

**[版本控制系统（VCS，Version Control System）](01-local/README.md#learn-c0701)**　VCS 保存文件随时间变化的历史，让人能比较版本、追踪改动并恢复旧内容。记录单元可以是单个文件修订，也可以是项目的一次提交。

某次发布后页面标题出错，先比较两个发布版本的差异，再查引入标题修改的提交，就能确定需要修复的范围。

历史只包含工具记录过的状态。尚未纳入版本控制的本地草稿，换一台机器从仓库取回时可能缺失。

[用具体任务验证](01-local/README.md#try-c0701)

</details>

**2**　拥有完整的本地修订历史，为什么还要另做备份？

<details>
<summary>展开核对</summary>

**[本地版本控制（Local VCS）](01-local/README.md#learn-c0702)**　本地版本控制把文件的多次修订组织在本机历史库中，使用修订标识取回某一版，适合单人跟踪配置文件或文稿的演变。

一份配置文件已改过十次，可以按记录取回第五版，与当前文件逐行比较，省去维护十份靠文件名区分的副本。

若历史库与工作文件只放在同一块磁盘，设备故障可能让两者同时丢失，仍需独立备份。

[用具体任务验证](01-local/README.md#try-c0702)

</details>

**3**　怎样理解两个不同 SCCS 文件都具有修订号 1.2？

<details>
<summary>展开核对</summary>

**[SCCS（Source Code Control System）](01-local/README.md#learn-c0703)**　SCCS 将单个文件的演变保存在历史文件中，以增量记录修改，用 SID 标识修订。`get` 可取出特定版本，`delta` 可把编辑结果记入历史。

若 `s.notes` 中已有 SID 为 1.2 和 1.3 的修订，可用 `get -r1.2 s.notes` 取出 1.2 版工作文件做对照。

SID 属于具体历史文件。两个文件都出现 1.2，不能据此认定它们是在同一次项目发布中一起变更的。

[用具体任务验证](01-local/README.md#try-c0703)

</details>

**4**　甲已锁定某个修订，乙是否还能读取它？锁主要约束哪一步？

<details>
<summary>展开核对</summary>

**[RCS（Revision Control System）](01-local/README.md#learn-c0704)**　RCS 以文件为单位保存修订历史，常见归档名以 `,v` 结尾。`co` 检出工作文件，`ci` 签入新修订，严格锁定模式可协调针对同一修订的修改。

使用严格锁定时，甲执行 `co -l config` 锁定并取出修订，乙仍可读取已有版本，但想基于同一修订签入需要先解决锁的归属。

锁协调的是修订的编辑与签入，通常无需阻止其他人查阅历史。多份文件之间仍要单独协调发布版本。

[用具体任务验证](01-local/README.md#try-c0704)

</details>

<a id="quiz-02"></a>

## [02　让作者和校对通过同一个中央仓库交换改动](02-central/README.md)

**5**　一台开发机仍有项目文件，为什么未必能依靠它恢复中央库全部历史？

<details>
<summary>展开核对</summary>

**[集中式版本控制（CVCS，Centralized VCS）](02-central/README.md#learn-c0705)**　团队共享一个权威版本库，各自在工作副本编辑，通过更新取得其他人的修改，通过提交把自己的更改写入中央历史。CVS 和 Subversion 是常见例子。

中央服务器暂时不可达时，已有工作副本的开发者可以继续编辑和本地测试。恢复连接后，再同步修改并提交。

中央库承担团队历史的保存，普通工作副本通常只含其中一部分。需对中央库单独制定备份和恢复方案。

[用具体任务验证](02-central/README.md#try-c0705)

</details>

**6**　同样执行更新，为什么有时自动合并，有时必须人工选择？

<details>
<summary>展开核对</summary>

**[CVS（Concurrent Versions System）](02-central/README.md#learn-c0706)**　CVS 允许多名开发者分别检出工作副本、并行编辑，再通过更新合并仓库中的修改。它为文件分别维护修订号，可使用标签标出一组发布版本。

甲改文档首段并提交，乙改末段后执行 `cvs update`。若两处改动互不重叠，工具通常能把首段合并进乙的副本。

若两人重写同一行，更新可能留下冲突，需要人工确认预期内容，再测试和提交。

[用具体任务验证](02-central/README.md#try-c0706)

</details>

**7**　仓库已到修订 42，为什么源文件最后修改仍可能显示 37？

<details>
<summary>展开核对</summary>

**[Apache Subversion（SVN）](02-central/README.md#learn-c0707)**　SVN 使用集中式版本库，成功提交后整个版本库树形成一个新修订号。一次提交涉及多个文件时，这些改动作为一组被接受或拒绝。

在修订 41 的基础上，只改一份说明并成功提交得到修订 42。查看修订 42 的整棵树仍能找到未改动的源文件。

仓库修订号标识整体状态。工作副本还可能混合多个修订，某一文件最后改动的编号也可能早于 42。

[用具体任务验证](02-central/README.md#try-c0707)

</details>

<a id="quiz-03"></a>

## [03　从 Linux 内核协作史理解克隆、本地提交与拉取](03-bitkeeper/README.md)

**8**　团队只使用一个公共远端，为何工作方式仍属于分布式？

<details>
<summary>展开核对</summary>

**[分布式版本控制（DVCS，Distributed VCS）](03-bitkeeper/README.md#learn-c0708)**　分布式版本控制允许多个仓库各自形成历史，再通过仓库间同步交换提交。常规完整克隆在本地保留历史，许多操作无需连接远端。

出差时离线完成三次本地提交、比较差异，联网后再获取同事提交并整合，最后把自己的分支推送到共享仓库。

团队可以约定一个共同远端。浅克隆会限制获取的历史深度，也不能直接视作完整的历史备份。

[用具体任务验证](03-bitkeeper/README.md#try-c0708)

</details>

**9**　为什么可以同时说 BitKeeper 曾是专有软件、后来又以开源方式提供？

<details>
<summary>展开核对</summary>

**[BitKeeper](03-bitkeeper/README.md#learn-c0709)**　BitKeeper 是分布式版本控制工具，以变更集组织修改，支持克隆仓库并通过推拉交换变更。Linux 内核项目从 2002 年开始用它协调开发。

开发者在自己的克隆中完成修改并形成变更集，再向协作者推送。接收方可以整合一组相互关联的改动。

内核早期使用的是当时的专有版本，后来 BitKeeper 以开源许可发布。回顾 Git 的起源要区分两个时间点。

[用具体任务验证](03-bitkeeper/README.md#try-c0709)

</details>

**10**　哪项协作需求促使内核开发者重视便捷的分支与历史整合？

<details>
<summary>展开核对</summary>

**[Linus Torvalds](03-bitkeeper/README.md#learn-c0710)**　Linus Torvalds 是 Linux 的发起者。2005 年 Linux 内核社区与 BitKeeper 的合作发生变化，他发起 Git 开发，希望支撑大型项目快速、分布式的并行协作。

多个子系统维护者可以分别维护开发分支，再把一系列提交交给上游整合。这种协作需求有助于理解 Git 为什么重视分支与合并。

2002 年内核项目开始用 BitKeeper，2005 年才启动 Git。GitHub 则是围绕 Git 仓库提供协作服务的平台。

[用具体任务验证](03-bitkeeper/README.md#try-c0710)

</details>

<a id="quiz-04"></a>

## [04　解决一次 Git 同行冲突，再由独立克隆验收](04-git/README.md)

**11**　同一个文件为何会同时显示已暂存修改和未暂存修改？

<details>
<summary>展开核对</summary>

**[Git](04-git/README.md#learn-c0711)**　Git 以快照组织历史。工作区是正在编辑的文件，暂存区记录下次普通提交将使用的内容，本地仓库保存提交及其关联对象。

把标题改成 A 后执行 `git add README.md`，再改成 B 并运行普通的 `git commit`。提交中是 A，工作区仍是 B。

执行 `git add` 后的新编辑不会自动进入暂存区。提交前可用 `git diff --cached` 核对准备记录的改动。

[用具体任务验证](04-git/README.md#try-c0711)

</details>

**12**　明明创建了新分支，提交后为什么可能仍是 `main` 前进？

<details>
<summary>展开核对</summary>

**[分支（Branch）](04-git/README.md#learn-c0712)**　Git 本地分支是指向提交的可移动引用。通常 `HEAD` 指向当前分支，在这个分支上创建提交时，分支前进到新提交。

从 `main` 创建并切换到 `draft`，两者起初指向同一个提交。在 `draft` 上提交一次，再看 `git log --oneline --decorate --all`，两个名字已指向不同提交。

只执行 `git branch draft` 会创建引用，但仍停留在原分支。要同时创建并切换可用 `git switch -c draft`。

[用具体任务验证](04-git/README.md#try-c0712)

</details>

**13**　本地已经提交且远端分支已更新，为什么主分支首页仍没有变化？

<details>
<summary>展开核对</summary>

**[代码托管平台与 GitHub](04-git/README.md#learn-c0713)**　GitHub 托管 Git 仓库，并围绕分支提供拉取请求（Pull Request）、评审和问题跟踪。团队可以通过拉取请求讨论差异，检查完成后再合并到目标分支。

本地提交后，推送主题分支到 GitHub，再从该分支向 `main` 开拉取请求。评审者能看见改动，合并之前主分支仍保持原状。

提交、推送、合并是三个独立动作。若同事看不到修改，先确认是否已推送，以及对方查看的是哪个仓库和分支。

[用具体任务验证](04-git/README.md#try-c0713)

</details>

<a id="quiz-05"></a>

## [05　从一行彩色书名追查七个 npm 包](05-deps/README.md)

**14**　为什么仅保存一份本机能运行的依赖目录，不利于复现和升级？

<details>
<summary>展开核对</summary>

**[依赖管理（Dependency Management）](05-deps/README.md#learn-c0801)**　依赖管理负责声明项目需要哪些外部组件、允许哪些版本、怎样解析间接依赖并重建安装结果。清单表达需求，包管理器计算实际依赖关系。

在 npm 项目里用 `package.json` 声明运行时库和测试工具，安装后用 `npm ls --all` 查看依赖树，比较升级前后具体改变了哪些包。

只把能跑的依赖目录复制给同事，很难追溯引入原因和升级过程。清单、锁文件及适用的运行时版本应能一起复查。

[用具体任务验证](05-deps/README.md#try-c0801)

</details>

**15**　依赖库已有自己的测试，应用为什么仍要验证含换行的 CSV 字段？

<details>
<summary>展开核对</summary>

**[第三方库（Third-party Library）](05-deps/README.md#learn-c0802)**　第三方库是由项目之外的维护者提供、供程序调用的可复用代码。一个包可以分发库，也可以只是命令行工具。选用时要核对公开接口、运行环境和维护状况。

导出报表时借助 CSV 库处理引号和换行，应用负责准备数据。用含逗号、引号和换行的输入测试输出，验证库的行为符合业务预期。

复用库能省去实现细节，升级时仍要验证边界输入。把调用集中到少量模块，有利于后续替换。

[用具体任务验证](05-deps/README.md#try-c0802)

</details>

**16**　项目清单没有 B，为什么删掉 A 之后依赖树里还看得到 B？

<details>
<summary>展开核对</summary>

**[直接依赖与传递依赖（Direct / Transitive Dependencies）](05-deps/README.md#learn-c0803)**　项目自己声明的组件是直接依赖，由这些组件继续引入的包是传递依赖。依赖关系构成有向图，同一个包可能经由多条路径被引入。

应用只声明 A 和 C，两者都依赖 B。用 `npm explain B` 可追踪 B 的来源。移除 A 后，C 仍可能让 B 留在依赖树中。

若应用开始直接调用 B，就应把它声明为自己的直接依赖。依靠当前安装布局偶然可用，升级其他库后容易失效。

[用具体任务验证](05-deps/README.md#try-c0803)

</details>

**17**　同一个项目在生产机能运行，为什么构建机只安装运行时依赖却可能失败？

<details>
<summary>展开核对</summary>

**[运行时依赖与开发依赖（dependencies / devDependencies）](05-deps/README.md#learn-c0804)**　在 npm 应用中，运行阶段需要的包通常放入 `dependencies`，仅构建、测试或检查代码时使用的包通常列入 `devDependencies`。

Node.js 服务启动时要导入的解析库应随生产部署安装。只用于测试的断言工具可以在构建环境安装，最终运行环境可省略。

构建机若过早省略开发依赖，编译器或测试框架可能找不到。先确定在哪个阶段执行构建，再决定各阶段安装范围。

[用具体任务验证](05-deps/README.md#try-c0804)

</details>

**18**　为什么 `^1.2.3` 接受 1.3.0，而 `^0.2.3` 不接受 0.3.0？

<details>
<summary>展开核对</summary>

**[语义化版本与版本范围（SemVer）](05-deps/README.md#learn-c0805)**　语义化版本通过主版本、次版本和修订号表达公开接口的兼容性变化。npm 的范围语法进一步规定安装时允许选择哪些版本。

对正式发布版本，`^1.2.3` 允许从 1.2.3 起到 2.0.0 之前的版本，而 `^0.2.3` 的上界是 0.3.0，且不包含上界。

初始开发阶段的 0.x 接口可能变化很快。版本号表达维护者的兼容性承诺，升级前仍应读变更记录并运行测试。

[用具体任务验证](05-deps/README.md#try-c0805)

</details>

**19**　清单里已写版本范围，为什么仍需提交锁文件，又为什么不能只靠锁文件？

<details>
<summary>展开核对</summary>

**[锁文件（Lockfile）](05-deps/README.md#learn-c0806)**　npm 的 `package-lock.json` 记录实际解析出的依赖树，包括直接和间接包的具体版本等信息。将它与清单一起提交，团队就能审阅版本变化并复现安装。

若清单允许 1.x，锁文件已选 1.3.0，后来发布 1.4.0，符合清单的旧锁仍可让 `npm ci` 按 1.3.0 安装。清单与锁冲突时该命令报错。

锁文件无法固定全部环境。要进一步降低差异，还应核对 Node.js 和 npm 版本、影响依赖树的安装选项以及目标平台。

[用具体任务验证](05-deps/README.md#try-c0806)

</details>

<a id="quiz-06"></a>

## [06　只构建一次，把验过的页面送到两个目录](06-delivery/README.md)

**20**　一次线上故障如何转化为下一轮发布前的检查？

<details>
<summary>展开核对</summary>

**[DevOps](06-delivery/README.md#learn-c0401)**　开发、运维等角色共同承担交付和运行结果，通过自动化、测量、反馈与协作缩短从修改到验证的时间。

上线后查询延迟升高，开发与运维一起用版本标记找出变化，先回滚恢复，再把漏掉的性能场景加入日常检查。

买一套流水线工具无法自动建立共同责任。需要明确值守、回退条件、反馈渠道和改进负责人。

[用具体任务验证](06-delivery/README.md#try-c0401)

</details>

**21**　新增配置总在上线时才被发现，应把哪一步提前？

<details>
<summary>展开核对</summary>

**[筒仓效应（Silo Effect）](06-delivery/README.md#learn-c0402)**　团队按职能独立优化、信息与责任停留在边界内，容易把问题推迟到移交环节才暴露，增加等待和反复沟通。

开发只交压缩包，运维上线才发现新增配置没有记录。可在合并前共同评审配置、健康指标和回退方法。

保留专业分工也能减少隔阂。观察交接等待时间、部署返工与恢复耗时，比统计会议次数更有用。

[用具体任务验证](06-delivery/README.md#try-c0402)

</details>

**22**　为什么建议构建一次，再把同一份制品逐级推广？

<details>
<summary>展开核对</summary>

**[CI/CD 工具链](06-delivery/README.md#learn-c0403)**　把版本事件、构建、验证、制品保存和发布串联起来。CI 关注尽早集成，CD 可能指持续交付，也可能指持续部署。

同一提交只构建一次，测试环境和生产环境按相同摘要领取产物。流水线记录每个阶段用的版本和检查结果。

在不同环境重复构建可能改变依赖和制品。判断流程是否可信要能从线上版本追溯到测试过的内容。

[用具体任务验证](06-delivery/README.md#try-c0403)

</details>

**23**　有自动构建但长期不合并分支，还缺少哪部分持续集成实践？

<details>
<summary>展开核对</summary>

**[持续集成（Continuous Integration / CI）](06-delivery/README.md#learn-c0404)**　频繁合并小批改动，通过自动构建与测试尽早验证改动能否和主线共同工作，快速把失败反馈给提交者。

改接口字段后触发编译、单元和契约测试，旧客户端解析失败使检查变红，开发者在合并前发现兼容问题。

只有定时打包且分支持续数周不合并，集成冲突会滞后。通过检查也只证明覆盖的场景成立。

[用具体任务验证](06-delivery/README.md#try-c0404)

</details>

**24**　生产仍须人工批准，为什么也能达到持续交付？

<details>
<summary>展开核对</summary>

**[持续交付（Continuous Delivery）](06-delivery/README.md#learn-c0405)**　自动将通过检查的变更准备到随时可发布的状态。生产上线可以由人工或业务决策触发，发布过程本身应可重复。

制品已在预发布环境完成验证，值班人员选择低峰时段批准上线，后续部署和验证按同一流程执行。

人工批准与人工逐台复制文件是两回事。能随时发布要求制品、配置、验证和回滚路径都已准备好。

[用具体任务验证](06-delivery/README.md#try-c0405)

</details>

**25**　如何做到代码自动上线，功能却暂时只对部分用户开放？

<details>
<summary>展开核对</summary>

**[持续部署（Continuous Deployment）](06-delivery/README.md#learn-c0406)**　每个满足自动化质量门槛的变更都自动进入生产环境，无需逐次等待人工批准。可先灰度，再按指标扩大范围。

小流量阶段错误率超过阈值，流水线停止推广并恢复旧版。通过后才向剩余用户部署。

自动部署与把功能开放给所有人可以分开。功能开关可延迟开放，但仍需可观测性与回退机制。

[用具体任务验证](06-delivery/README.md#try-c0406)

</details>

<a id="quiz-07"></a>

## [07　在 Jenkins、GitLab CI/CD 和 GitHub Actions 里传同一份制品](07-pipelines/README.md)

**26**　换一台代理构建后，为什么测试阶段可能找不到上一阶段的产物？

<details>
<summary>展开核对</summary>

**[Jenkins](07-pipelines/README.md#learn-c0407)**　提供可扩展的自动化任务系统。把流水线放入 Jenkinsfile，按 stage 划分过程，由 agent 提供执行步骤所需的环境。

构建阶段生成应用包并归档，后续验证阶段领取制品，只有验证通过才允许走到发布阶段。

跨代理时工作目录未必共享，不能假设后续节点能看到上一阶段的本地文件。显式传递制品与参数。

[用具体任务验证](07-pipelines/README.md#try-c0407)

</details>

**27**　为何不能把缓存命中当作集成测试拿到应用包的保证？

<details>
<summary>展开核对</summary>

**[GitLab CI/CD](07-pipelines/README.md#learn-c0408)**　在 `.gitlab-ci.yml` 描述作业、阶段、条件和依赖。Runner 执行作业，可用 needs 指明前置作业，让独立任务提前开始。

单元测试和静态检查并行，构建产物用 artifacts 交给集成测试，生产环境可设置手动部署作业。

cache 主要加速依赖复用，可能不存在。正确性依赖的构建结果应通过制品机制传递。

[用具体任务验证](07-pipelines/README.md#try-c0408)

</details>

**28**　两个 job 写在同一文件里，如何保证构建在测试成功后才开始？

<details>
<summary>展开核对</summary>

**[GitHub Actions](07-pipelines/README.md#learn-c0409)**　仓库在 `.github/workflows/` 中描述工作流。事件触发运行，job 分配到 runner，每个 job 内有按序执行的步骤。

拉取请求触发测试，构建 job 用 needs 依赖测试通过，再上传带提交标识的制品。不同 job 的工作目录需要显式衔接。

让发布与普通检查拥有不同权限。来自外部贡献的变更仅在受限环境中进行所需检查，避免授予部署凭据。

[用具体任务验证](07-pipelines/README.md#try-c0409)

</details>

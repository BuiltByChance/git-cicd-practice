# 07　在 Jenkins、GitLab CI/CD 和 GitHub Actions 里传同一份制品

[← 上一章](../06-delivery/README.md)　·　[从零学](../../learn/README.md)　·　[专题首页](../../README.md)　·　[按词找练习](../index.md)　·　[本章自测](../quiz.md#quiz-07)

**验收目标**　能从空配置安排检查与发布顺序，解释跨工作区怎样取回同一份文件，判断为什么任务跳过、阻塞或缺少制品。

**部分实测**　Jenkins 2.580.3 真实执行，gitlab-ci-local 4.78.0 隔离运行三个任务，actionlint 1.7.12 静态检查 Actions。未调用托管执行器或生产环境

<details>
<summary>本章文件 · 3 份</summary>

- [actions.sample.yml](actions.sample.yml)
- [gitlab.sample.yml](gitlab.sample.yml)
- [Jenkinsfile](Jenkinsfile)

</details>

## 先对齐目录和运行条件

本章从仓库根目录操作。需要保留 `practice/05-deps`、`practice/06-delivery`、`practice/07-pipelines`。执行机准备 Linux、Bash、Node.js 24 或 26、npm 11 与可访问的依赖源。先在干净的本地副本执行。

```sh
bash practice/06-delivery/ci.sh
node practice/06-delivery/verify.cjs
node practice/06-delivery/release.cjs promote preview
```

把输出的 verified 摘要记作 A。后续预览与演示环节要得到 A。缓存用于加速依赖获取，随时可能失效。制品是指定构建实际产出的文件，必须有明确标识、保存期限和消费任务。不要依靠上次执行遗留的目录。以下三个模板只选一种，在自己的隔离练习项目中启用。运行托管任务前检查权限、额度、仓库可见性和执行器规则。

<a id="learn-c0407"></a>

**先读懂这一步**　[Jenkins](../../learn/jenkins.md)

<details>
<summary>先修回顾与原始资料 · Jenkins</summary>

**Jenkins**　提供可扩展的自动化任务系统。把流水线放入 Jenkinsfile，按 stage 划分过程，由 agent 提供执行步骤所需的环境。

[jenkins.io · 1](https://www.jenkins.io/doc/book/pipeline/)　·　[jenkins.io · 2](https://www.jenkins.io/doc/book/pipeline/jenkinsfile/)　·　[独立练习](#try-c0407)

</details>

## Jenkins　从一个任务读懂阶段

1. 在练习实例准备 Pipeline、Declarative Pipeline、Git 插件与一台符合条件的 Linux agent。模板用 `agent any`，多种节点并存时应改成匹配的标签。生产环境让专用 agent 执行构建。
2. 新建 Pipeline 任务。选择 Pipeline script from SCM，选择 Git，填写自己的练习仓库与分支，Script Path 填 `practice/07-pipelines/Jenkinsfile`。第一次运行用默认值。要让参数出现在页面上，可能需要先保存并跑一次。
3. 在 Stage View 或 Console Output 里找 Build and test、Preview 以及跳过的 Local demo。再用 Build with Parameters 选中 PROMOTE_DEMO。比较本次两条 ready 日志和本次归档页的摘要。

**[Jenkinsfile](Jenkinsfile)**

```
pipeline {
  agent any
  options {
    disableConcurrentBuilds()
    timeout(time: 10, unit: 'MINUTES')
  }
  parameters {
    booleanParam(name: 'PROMOTE_DEMO', defaultValue: false, description: 'Also verify the local demo copy')
  }
  stages {
    stage('Build and test') {
      steps {
        dir('practice/06-delivery') {
          sh 'bash ci.sh'
          sh 'node verify.cjs'
          archiveArtifacts artifacts: 'release/*', fingerprint: true
          stash name: 'book-page', includes: 'release/*,release.cjs'
        }
      }
    }
    stage('Preview') {
      steps {
        dir('lab-preview') {
          unstash 'book-page'
          sh 'node release.cjs promote preview'
        }
      }
    }
    stage('Local demo') {
      when { expression { params.PROMOTE_DEMO } }
      steps {
        dir('lab-demo') {
          unstash 'book-page'
          sh 'node release.cjs promote demo'
        }
      }
    }
  }
}
```

`dir` 改变相对路径的起点。`stash` 将 release 和脚本保存在本次运行中，`unstash` 放进新的阶段目录。`archiveArtifacts` 把 release 文件留给这次构建的读者，fingerprint 方便跟踪，另设保留策略控制占用。`disableConcurrentBuilds` 限制同一任务的并发。勾选参数发生在构建前，不能充当看完预览后的审批。本次实测把源码预置在本地工作区，执行同一个 Jenkinsfile，核对归档原件和两个目标目录逐字节相同。SCM 拉取和远程 agent 配置按上述步骤另行验证。见 [Pipeline 语法](https://www.jenkins.io/doc/book/pipeline/syntax/) 和 [核心步骤](https://www.jenkins.io/doc/pipeline/steps/core/)。

<a id="learn-c0408"></a>

**先读懂这一步**　[GitLab CI/CD](../../learn/gitlab-ci.md)

<details>
<summary>先修回顾与原始资料 · GitLab CI/CD</summary>

**GitLab CI/CD**　在 `.gitlab-ci.yml` 描述作业、阶段、条件和依赖。Runner 执行作业，可用 needs 指明前置作业，让独立任务提前开始。

[docs.gitlab.com · 1](https://docs.gitlab.com/ci/)　·　[docs.gitlab.com · 2](https://docs.gitlab.com/ci/caching/)　·　[独立练习](#try-c0408)

</details>

## GitLab　让最后一个任务等待点击

使用仅接受可信练习项目的隔离 Shell runner，先在任务环境执行 `node -v`、`npm -v`。把 [gitlab.sample.yml](gitlab.sample.yml) 复制到练习项目根目录并命名为 `.gitlab-ci.yml`，保留示例的相对路径，用 [CI Lint](https://docs.gitlab.com/ci/yaml/lint/) 校验，再提交到练习分支。若 runner 需要标签，在任务上声明与其一致的 tags。

**[gitlab.sample.yml](gitlab.sample.yml)**

```yaml
stages: [check, preview, demo]

build_page:
  stage: check
  script:
    - bash practice/06-delivery/ci.sh
    - node practice/06-delivery/verify.cjs
  artifacts:
    name: "shelf-$CI_COMMIT_SHORT_SHA"
    paths:
      - practice/06-delivery/release/
    expire_in: 1 day

preview_page:
  stage: preview
  needs:
    - job: build_page
      artifacts: true
  script:
    - node practice/06-delivery/release.cjs promote preview

demo_page:
  stage: demo
  when: manual
  allow_failure: false
  needs:
    - job: build_page
      artifacts: true
    - job: preview_page
      artifacts: false
  script:
    - node practice/06-delivery/release.cjs promote demo
```

build_page 打包 release。preview_page 通过 needs 指明从哪项任务取文件。demo_page 除了等待 preview_page，还直接从 build_page 获取原件。`when: manual` 和 `allow_failure: false` 使这一步需要显式操作。预览通过后核对摘要，在流水线页面点击 demo_page 的运行按钮。制品过期时应重新确认候选构建，不要在发布任务临时拼凑一份替代品。参考 [任务制品](https://docs.gitlab.com/ci/jobs/job_artifacts/) 和 [手动任务](https://docs.gitlab.com/ci/jobs/job_control/)。

本机验证可在已提交示例文件的练习 Git 仓库根目录使用 [gitlab-ci-local](https://github.com/firecow/gitlab-ci-local)。第一次省略 `--manual demo_page`，第二次用下列命令。Shell 执行器能执行项目代码，只对自己已检查的练习副本使用。

```sh
gitlab-ci-local --file practice/07-pipelines/gitlab.sample.yml --shell-isolation --shell-executor-no-image --manual demo_page
```

实测三个任务均为 PASS。它验证了脚本、路径和制品传递。GitLab 服务端的分支规则、真实 runner 权限、阻塞状态和审批记录仍须在自己的实例核对。

<a id="learn-c0409"></a>

**先读懂这一步**　[GitHub Actions](../../learn/github-actions.md)

<details>
<summary>先修回顾与原始资料 · GitHub Actions</summary>

**GitHub Actions**　仓库在 `.github/workflows/` 中描述工作流。事件触发运行，job 分配到 runner，每个 job 内有按序执行的步骤。

[GitHub Docs · 1](https://docs.github.com/en/actions/about-github-actions/understanding-github-actions)　·　[GitHub Docs · 2](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax)　·　[独立练习](#try-c0409)

</details>

## GitHub Actions　从手动触发一次开始

把示例复制到自己练习库的 `.github/workflows/shelf.yml`。只有放入工作流目录、在默认分支上存在并允许 Actions，才可按 [手动运行说明](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/manually-run-a-workflow) 在 Actions 中选择 Verify book release 和 Run workflow。本仓库的样本仍放在章节目录，不会自动执行。

**[actions.sample.yml](actions.sample.yml)**

```yaml
name: Verify book release
on:
  workflow_dispatch:
    inputs:
      promote_demo:
        description: Also verify the local demo copy
        required: false
        type: boolean
        default: false
permissions:
  contents: read
jobs:
  build:
    runs-on: ubuntu-latest
    timeout-minutes: 10
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - uses: actions/setup-node@8fccf151e3ba8038c300f83b40c8fd1e94f9c5ce # v7.2.0
        with:
          node-version: '24'
          package-manager-cache: false
      - run: bash practice/06-delivery/ci.sh
      - run: node practice/06-delivery/verify.cjs
      - uses: actions/upload-artifact@cf430e030ddbb5b0abf93d22962f4752f3646cd9 # v7.0.2
        with:
          name: shelf
          path: practice/06-delivery/release/
          if-no-files-found: error
          retention-days: 1
  preview:
    needs: build
    runs-on: ubuntu-latest
    timeout-minutes: 10
    steps:
      - uses: actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7.0.1
        with:
          persist-credentials: false
      - uses: actions/setup-node@8fccf151e3ba8038c300f83b40c8fd1e94f9c5ce # v7.2.0
        with:
          node-version: '24'
          package-manager-cache: false
      - uses: actions/download-artifact@9000827ccba6bdab643e8b6fd33ac0654aef8333 # v8.0.2
        with:
          name: shelf
          path: practice/06-delivery/release
      - run: node practice/06-delivery/release.cjs promote preview
      - if: ${{ inputs.promote_demo }}
        run: node practice/06-delivery/release.cjs promote demo
```

build 上传名为 shelf 的制品。preview 的 `needs: build` 控制依赖顺序，文件还要通过 download-artifact 下载。checkout 带回脚本，下载步骤补齐 release 目录。先保留默认的 false 运行一轮，再选中 promote_demo。第二个 job 的最后一步应从跳过变成执行。检查任务摘要、制品清单和 ready 输出。

这里用完整提交 SHA 固定 Action，给仓库内容只读权限，关闭持久化检出凭据。升级前核对维护者发布页、执行器版本和 [安全使用建议](https://docs.github.com/en/actions/reference/security/secure-use)。配置在 [actionlint](https://github.com/rhysd/actionlint) 中通过静态检查。托管运行时的平台权限、网络、配额和下载行为仍需实际运行确认。只想本机检查时执行 `actionlint practice/07-pipelines/actions.sample.yml`。

## 故障题

1. 在新的副本中改错下载路径，让制品多嵌套一层。预测本应读取 index.html 的任务首先会报什么。列出相对工作目录和取回的文件再修复。
2. 在检查后、复制前给临时副本加一行。校验失败时，必须找不到这轮新的 ready 日志，旧页面仍可回读。
3. 提交一段错误的标题规则，观察哪条断言最早发现。恢复后验证 Jenkins 的归档文件、GitLab 的制品或 GitHub 的下载包和预览页一致。写下工具表达同一业务决策的不同方式，以及哪一步真能等待人工复核。

## 分项练习

先合上示例，完成下列改写或推演，再展开核对。每次保留一份能证明结果的记录，例如测试输出、前后对照或时序图。

<a id="try-c0407"></a>

### Jenkins

在 Jenkins 先不开 PROMOTE_DEMO，再打开它。确认第二轮归档、预览与演示用的是同一页。

<details>
<summary>核对做法与结果</summary>

第一轮 Local demo 应跳过，第二轮执行。查看 stash、unstash 的相对目录和归档 release/index.html。比较本次日志摘要与三个文件，构建前的布尔参数不能替代预览后的审批。

[回看讲解](#learn-c0407)

</details>

<a id="try-c0408"></a>

### GitLab CI/CD

把 GitLab 的 demo_page 对 build_page 的制品依赖移走，保留对 preview_page 的等待。会发生什么？

<details>
<summary>核对做法与结果</summary>

在干净的独立工作区，前置任务成功不保证制品存在。preview_page 未重新上传页面。让 demo_page 直接 needs 原构建且 artifacts 为 true，再查手动任务和过期策略。

[回看讲解](#learn-c0408)

</details>

<a id="try-c0409"></a>

### GitHub Actions

用 GitHub Actions 模板解释为什么 build 成功后 preview 仍可能找不到 index.html。

<details>
<summary>核对做法与结果</summary>

needs 只决定执行依赖。核对 upload 与 download 的制品名、相对目录、保留期及脚本检出。手动触发需默认分支上的工作流，布尔输入决定最后一项，静态检查还不能证明真实执行环境。

[回看讲解](#learn-c0409)

</details>

---

[← 上一章](../06-delivery/README.md)　·　[从零学](../../learn/README.md)　·　[专题首页](../../README.md)　·　[按词找练习](../index.md)　·　[本章自测](../quiz.md#quiz-07)

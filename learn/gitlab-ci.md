# GitLab CI/CD 写三个任务，让最后一个等人看完预览

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/07-pipelines/README.md)　·　[独立练习](../practice/07-pipelines/README.md#try-c0408)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[配置文件、缩进、环境变量与占位符](basics/config.md)　·　[目录、版本与 Git 命令](basics/git.md)　·　[Bash 引号、变量、管道和参数](basics/bash.md)　·　[Node.js、npm、模块和 import](basics/modules.md)

**需要时回看**　[Git](git.md)　·　[CI/CD 工具链](cicd-toolchain.md)　·　[持续交付](continuous-delivery.md)

你希望提交进入练习分支后，第一项工作生成页面，第二项自动核对预览，第三项等你亲自点击。还有一个要求，最后一项必须用第一次已经测过的文件。

在 GitLab CI/CD 中，一次流水线可以包含多个任务（job）。Runner 是接收并执行任务的程序。项目里的 `.gitlab-ci.yml` 描述这些任务及条件。YAML 用缩进表达包含关系，短横线表示列表中的一项，冒号把名字和值分开。

## 从最小配置读起

```yaml
stages: [check]

show_tools:
  stage: check
  script:
    - node --version
    - npm --version
```

`stages` 规定阶段列表。`show_tools` 是自己给任务取的名字，`stage` 指它归属的阶段。`script` 中两行在执行这个任务的环境里依次运行。假如练习 Runner 缺少 Node.js，配置语法可能完全正确，运行时仍然失败。先在你自己能控制的练习项目里用 CI Lint 验证文件，再确认执行环境。

## 从书目页反推完整配置

打开配套 07-pipelines 的 `gitlab.sample.yml`。实际要启用时，在自己的隔离 GitLab 练习项目根目录放成 `.gitlab-ci.yml`，并保留 `practice/05-deps` 和 `practice/06-delivery`。别覆盖现有项目的流水线。示例在仓库里只是样本。

| 任务 | 在哪一阶段 | 自己负责什么 |
| --- | --- | --- |
| build_page | check | 运行脚本，保留 release |
| preview_page | preview | 取回构建的原件，核对并生成预览 |
| demo_page | demo | 预览通过且人工操作后，从构建取原件 |

第一项的 `artifacts` 指明任务产物。`paths` 选择要保留的目录。`"shelf-$CI_COMMIT_SHORT_SHA"` 让文件名带上提交的短标识。`expire_in: 1 day` 指定到期策略，实际保留还与实例和项目设置有关。缓存用于提速，制品用来让后续任务拿到确定的交付物。

## 把最后一个任务逐行读完

```yaml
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

`when: manual` 要求手动触发。`allow_failure: false` 配合手动任务，让它成为需要处理的阻塞步骤。`needs` 列出直接依赖的任务，说明这项工作开始前哪些结果必须就绪。

为什么跟在两项 needs 下面的 artifacts 值恰好相反？要用的是 build_page 给出的 release 原件，所以第一项 true。preview_page 提供的是检查完成的先后关系，本题不需要从它再下载文件，第二项为 false。最后一行从检出的源码运行 release.cjs，读取下载到原相对路径的 release，重新验证后才生成 demo。

## 真正操作时逐处验收

准备只执行可信练习项目的独立 Runner，确认其环境包含 Linux、Bash、Node.js 24 或 26 和 npm 11。Shell 执行器会直接运行项目命令，限制到专用练习环境。检查配置后在自己的练习分支提交。进入项目的流水线页面，按任务查看日志。

1. build_page 应出现 verified。在该任务的制品列表核对 index.html 和 SHA256SUMS。
2. preview_page 应出现 preview ready 和相同摘要。若任务一直等待，核对 Runner 是否在线、标签是否匹配、依赖任务是否成功。
3. 预览通过后，demo_page 需要你手动运行。点击前先确认要放行的是同一次流水线。执行后比较 demo ready 后的摘要。这里的目标仍是执行目录里的文件，作业清理后不保证保留，没有向线上部署。

配套还给出 gitlab-ci-local 的本机运行命令。它已验证示例的三个任务、脚本路径和制品传递。GitLab 托管端的权限、审批和实际 Runner 的队列状态需要单独验证。

<details>
<summary>练习　如果 demo_page 只需要 preview_page，能不能自然继承 build_page 的制品？</summary>

不能依赖这种传递。本例 preview_page 没有重新声明输出制品，使用 needs 时要明确从需要的任务获取文件。让 demo_page 直接列出 build_page 并获取制品，同时依赖 preview_page 的成功。若文件已过期，先查原任务是否还有有效制品和批准记录。

</details>

[CI Lint](https://docs.gitlab.com/ci/yaml/lint/)　·　[配置语法](https://docs.gitlab.com/ci/yaml/)　·　[任务制品](https://docs.gitlab.com/ci/jobs/job_artifacts/)　·　[手工控制任务](https://docs.gitlab.com/ci/jobs/job_control/)

## 换个情况，自己判断

GitLab 的 demo&#95;page 要等 preview&#95;page 成功，但交付的文件必须来自 build&#95;page。怎样表达这两个不同需求？

- **A**　只保存依赖缓存，把它当作经过检查的页面制品
- **B**　用 needs 声明两项依赖，只从 build&#95;page 获取产物
- **C**　只在任务名字里加上 after&#95;preview，就会自动建立依赖并取回文件

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 B。** 等待哪个任务完成和下载哪份文件可以分别配置。让 preview&#95;page 负责验收，build&#95;page 提供已经生成的原件。

**如果你选了 A**　缓存主要用来加快重复工作。明确的构建产物才适合传递本次待交付的页面。

**如果你选了 C**　任务名是一种标识。先后关系与文件获取还需要配置实际规则。

</details>

---

**继续动手**　[在 Jenkins、GitLab CI/CD 和 GitHub Actions 里传同一份制品](../practice/07-pipelines/README.md)　·　[独立完成一道变式](../practice/07-pipelines/README.md#try-c0408)

**原始资料**　[docs.gitlab.com · 1](https://docs.gitlab.com/ci/)　·　[docs.gitlab.com · 2](https://docs.gitlab.com/ci/caching/)

[← Jenkins](jenkins.md)　·　[专题目录](README.md)　·　[GitHub Actions →](github-actions.md)

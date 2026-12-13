# Jenkins 读懂 Jenkinsfile，找到预览拿到的那份文件

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/07-pipelines/README.md)　·　[独立练习](../practice/07-pipelines/README.md#try-c0407)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[配置文件、缩进、环境变量与占位符](basics/config.md)　·　[目录、版本与 Git 命令](basics/git.md)　·　[Bash 引号、变量、管道和参数](basics/bash.md)　·　[Node.js、npm、模块和 import](basics/modules.md)

**需要时回看**　[CI/CD 工具链](cicd-toolchain.md)　·　[持续交付](continuous-delivery.md)

你已经能在终端执行 `bash ci.sh`，现在希望团队里谁提交都按同一组步骤检查，还要能翻看某次运行的日志和产物。Jenkins 是可自行部署的自动化服务器，可以把这些步骤写进随项目版本管理的 Jenkinsfile。

## 先分清按下按钮后发生的事

Jenkins 控制端安排任务。真正运行命令的环境叫 agent，它有自己的工作目录 workspace。一次任务运行有自己的编号、日志和结果。流水线（Pipeline）里可以有多个阶段（stage），阶段中再排具体步骤（step）。本例使用声明式流水线，外层块规定要在什么条件下执行哪些工作。

先读一个只显示版本号的最小文件。在自己的隔离 Jenkins 练习环境中，需要装好 Pipeline 及 Declarative Pipeline 插件，且可供选择的执行节点已准备好 Linux、Bash 和 Node.js。若暂时没有实例，可以在本机运行内层两条命令，再对照下一段完整实作。

```groovy
pipeline {
  agent any
  stages {
    stage('Tools') {
      steps {
        sh 'node --version'
        sh 'npm --version'
      }
    }
  }
}
```

`pipeline { ... }` 包住整份说明。`agent any` 请求一个可用执行节点，前提是候选节点都合适。`stages` 里放一组阶段，`stage('Tools')` 的括号中是显示名称。`sh` 把引号里的字符串交给执行节点上的 shell。这里使用 Groovy 风格的语法，花括号描述嵌套，不能把整段直接粘进 Bash。

在个人练习实例中可新建 Pipeline 任务，用 Pipeline script 保存这段内容。运行后到 Console Output 核对两行版本号。若一直排队，先看节点是否在线及标签是否匹配。若能执行却说 node 找不到，确认 agent 的命令路径。在你电脑上能运行，不代表另一台机器已经安装。

## 再操作仓库中的完整示例

1. 在本机完整仓库根目录执行 `bash practice/06-delivery/ci.sh` 和 `node practice/06-delivery/verify.cjs`，确认基础脚本本身能工作。
2. 对你有权限使用且已经审查的练习源码，在 Jenkins 建立 Pipeline 任务。选择 Pipeline script from SCM，让它从 Git 获取版本管理中的脚本。配置自己的练习仓库与分支，脚本路径填 `practice/07-pipelines/Jenkinsfile`。
3. 让节点能运行 Node.js 24 或 26、npm 11 和 Bash。先使用默认参数运行，在日志中找到 Build and test、Preview，并观察最后阶段为何跳过。再在练习任务的参数页选中 PROMOTE_DEMO 运行一次，核对两次结果。

## 用一份文件追过三个阶段

打开配套 Jenkinsfile。`dir('practice/06-delivery')` 让里面的相对路径从交付目录算起。`sh 'bash ci.sh'` 完成安装、测试、生成和校验。`sh 'node verify.cjs'` 再验证损坏文件会被拒绝。

```groovy
archiveArtifacts artifacts: 'release/*', fingerprint: true
stash name: 'book-page', includes: 'release/*,release.cjs'
```

第一行把 release 中的文件归档到这次构建的记录中，便于日后查看。fingerprint 是 Jenkins 追踪文件使用情况的选项。第二行叫 stash，给**这一轮运行中**待传递的文件集合起名 book-page。`includes` 同时选择页面、摘要和执行检查所需的脚本。两个用途不同，不能指望 stash 自然成为下周还能下载的正式归档。

```groovy
dir('lab-preview') {
  unstash 'book-page'
  sh 'node release.cjs promote preview'
}
```

现在进入 lab-preview，再将刚才保存的集合放回来。相对位置成为 `lab-preview/release.cjs` 和 `lab-preview/release/index.html`。它没有重新运行 build，直接核对再复制。最后阶段在 lab-demo 里做同一件事。

## 为什么有时呈现为跳过

`booleanParam` 定义一个真假参数，默认 false。`when { expression { params.PROMOTE_DEMO } }` 在进入演示阶段前检查这个值。它通常是构建开始时选定的，不能代表某人已经看了本次预览才批准。要让人看完再决定，需要设计真正位于预览之后的输入或审批步骤。

配套在独立 Jenkins 实例中用预先放好的源码实际运行，检查了归档和两个目标文件字节一致。从 Git 拉取和多台远程执行节点的连接仍需在自己的环境验证。

<details>
<summary>排错练习　删掉 stash 里的 release.cjs，为什么构建通过，预览却失败？</summary>

构建仍在源码目录里，脚本原本就存在。预览在新目录里只拿到 release 下的文件，Node 找不到入口。先对照 dir 和 includes 推出真实路径，再把脚本加回集合，使用新的干净工作区复跑。旧工作区里遗留的脚本可能遮住这个错误。

</details>

[声明式语法](https://www.jenkins.io/doc/book/pipeline/syntax/)　·　[stash 与 unstash](https://www.jenkins.io/doc/pipeline/steps/workflow-basic-steps/)　·　[文件归档](https://www.jenkins.io/doc/pipeline/steps/core/)

## 换个情况，自己判断

自己的终端能执行 node --version，Jenkins 任务却在 sh 步骤报找不到 node。首先检查哪里？

- **A**　只在本机再打开一个新终端验证版本
- **B**　任务所在节点的 Node 与命令路径
- **C**　把 stage 的显示名称从 Tools 改成 node

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 B。** 流水线命令在分配到的执行环境里运行，那里能看到的软件和本机可能不同。

**如果你选了 A**　这只能重复验证本机环境。需要直接确认该次任务分配到的节点。

**如果你选了 C**　阶段名帮助阅读日志，不能在节点上安装程序。

</details>

---

**继续动手**　[在 Jenkins、GitLab CI/CD 和 GitHub Actions 里传同一份制品](../practice/07-pipelines/README.md)　·　[独立完成一道变式](../practice/07-pipelines/README.md#try-c0407)

**原始资料**　[jenkins.io · 1](https://www.jenkins.io/doc/book/pipeline/)　·　[jenkins.io · 2](https://www.jenkins.io/doc/book/pipeline/jenkinsfile/)

[← 持续部署](continuous-deployment.md)　·　[专题目录](README.md)　·　[GitLab CI/CD →](gitlab-ci.md)

# GitHub Actions 从手动运行一次，到验证两个任务用的是同一份文件

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/07-pipelines/README.md)　·　[独立练习](../practice/07-pipelines/README.md#try-c0409)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[配置文件、缩进、环境变量与占位符](basics/config.md)　·　[目录、版本与 Git 命令](basics/git.md)　·　[Bash 引号、变量、管道和参数](basics/bash.md)　·　[Node.js、npm、模块和 import](basics/modules.md)

**需要时回看**　[代码托管平台与 GitHub](github.md)　·　[CI/CD 工具链](cicd-toolchain.md)　·　[持续交付](continuous-delivery.md)

书目仓库已经有测试和打包脚本。希望点一下按钮就能在干净的机器上检查，既看见日志，也能下载已经检查过的页面。更重要的是，第二个任务不能偷偷重新构建一份别的页面。

GitHub Actions 用工作流（workflow）描述要自动执行的过程。某个事件触发一次运行，每次运行包含任务（job），任务安排到执行器（runner）上。一个任务里有顺序执行的步骤（step）。有的步骤直接运行命令，有的调用别人封装好的 Action。

## 一份最小的手动工作流

先用眼睛从上到下读这段 YAML。实际启用要在自己的可控练习项目中检查 Actions 设置、权限和运行额度。下面这段只确认能不能运行命令，不需要检出源码。

```yaml
name: Read the runtime
on:
  workflow_dispatch:
permissions:
  contents: read
jobs:
  tools:
    runs-on: ubuntu-latest
    steps:
      - run: node --version
      - run: npm --version
```

- `name` 决定列表里显示什么。`on` 下面的 `workflow_dispatch` 允许从页面手动启动。行末冒号后没有文字，下面也没有子配置，表示这里使用简单事件声明。
- `permissions` 给本次所用仓库令牌声明权限。例子只给仓库内容读取权限。
- `jobs` 下的 tools 是任务标识。`runs-on` 指选择执行环境。`ubuntu-latest` 对应由平台维护的 Ubuntu 镜像，其中的软件版本会变化。
- `steps` 下短横线开始一个步骤。`run` 后面是交给执行器的命令。这里使用镜像已有的 Node 环境，完整例子会明确设置 Node 24。

实际在自己的独立练习库使用时，把它作为 `.github/workflows/tools.yml` 提交到默认分支。打开 Actions，选择 Read the runtime，再用 Run workflow 运行。点进 tools 展开两行日志。文件夹名开头有一个点。找不到按钮时先检查默认分支上是否已有文件，是否允许 Actions，自己是否有运行权限。

## 用完整页面做一次跨任务传递

打开 07-pipelines 里的 `actions.sample.yml`。这是一个完整模板。仓库把它放在示例目录，阅读和下载无需启用工作流。要复现，先在自己的练习仓库根目录保留 practice/05-deps 与 practice/06-delivery 的完整源码。先在本机执行下面两条命令，验证与平台无关的部分。

```bash
bash practice/06-delivery/ci.sh
node practice/06-delivery/verify.cjs
```

记下 verified 后的摘要。读完模板、确认权限和额度后，把模板复制为自己练习仓库的 `.github/workflows/shelf.yml`，让它出现在默认分支。选择 Verify book release 手动运行，第一次让 promote_demo 保持关闭。

## 第一个任务 build 如何得到制品

1. `uses` 指调用一个已有 Action。`actions/checkout@...` 把本次对应版本的源码取到工作区。@ 之后的长标识固定所使用的 Action 提交。`with` 下面是交给该 Action 的参数。`persist-credentials: false` 让后续本地 Git 操作不依赖持久保存的检出凭据。
2. `actions/setup-node` 让后续步骤使用 Node 24。模板里 `'24'` 写成字符串。两条 run 调用的还是刚才本机执行的脚本。
3. `actions/upload-artifact` 将 `practice/06-delivery/release/` 下的制品上传到这一次运行中，名字叫 shelf。若找不到文件，本例要求这一项失败。`retention-days: 1` 设置短的保存期限，注意及时检查。

## 第二个任务 preview 怎样取回

```yaml
preview:
  needs: build
  runs-on: ubuntu-latest
```

这是第二个 job 开头的节选。`needs` 建立先后依赖，默认等待 build 成功。两个 job 通常在相互独立的托管工作环境里。第一个任务里的磁盘文件不会仅因为写了 needs 就自然出现在第二个里面。

因此第二个任务重新 checkout 获取 release.cjs，再通过 `actions/download-artifact` 按名字 shelf 取回那组文件，目标是 `practice/06-delivery/release`。此时才可以执行 `node practice/06-delivery/release.cjs promote preview`。脚本核验摘要后复制，日志里的 preview ready 应与本次 build 的摘要相同。

## 为什么最后一个步骤呈灰色

```yaml
- if: ${{ inputs.promote_demo }}
  run: node practice/06-delivery/release.cjs promote demo
```

`${{ ... }}` 是工作流的表达式语法，平台先读取手动输入的布尔值。默认 false 时跳过这一项。第二轮启用参数时，应多出 demo ready，并与**同一轮**的前两次摘要一致。输入是在这次运行开始前给的，若需要看完预览再批准，就要设计实际的等待审批步骤。

任务结束后，到运行摘要里找下载的制品，解压核对 index.html 和 SHA256SUMS。preview 和 demo 只是执行器上的练习目录，没有发布网站。模板经过 actionlint 静态检查，底层脚本在本地执行过。托管执行器上的运行、上传、下载和权限要在获准的项目中另外验证。

<details>
<summary>排查题　build 是绿色，preview 提示找不到 index.html。先查 needs，还是先查文件？</summary>

既然 preview 已经在执行，说明它已走过等待阶段。先查本次 build 是否真的有名为 shelf 的制品，再看第二个任务的下载日志、保存路径和目录层级。若实际是 release/shelf/index.html，而脚本读 release/index.html，就应调整下载路径或文件组织。不要靠在第二个任务重建一份来掩盖文件没交接的问题。

</details>

[手动执行](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/manually-run-a-workflow)　·　[工作流语法](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax)　·　[跨任务保存和传递制品](https://docs.github.com/en/actions/tutorials/store-and-share-data)

## 换个情况，自己判断

GitHub Actions 中 preview 写了 needs: build，却在新任务目录里找不到上个任务生成的 HTML。应怎样传文件？

- **A**　将两个任务的运行系统都写成 ubuntu-latest 就能共用目录
- **B**　用 upload-artifact 保留成品，预览任务下载同名制品并核对
- **C**　把第二个任务显示名称也改成 build 就会继承所有文件

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 B。** needs 建立任务的先后依赖。独立托管执行环境通常没有共享工作目录，需要明确传递文件。

**如果你选了 A**　相同系统标签只规定环境类型，不保证拿到同一台机器和上一份目录。

**如果你选了 C**　显示名称不决定文件如何存取。需要按制品名称及目标路径完成下载。

</details>

---

**继续动手**　[在 Jenkins、GitLab CI/CD 和 GitHub Actions 里传同一份制品](../practice/07-pipelines/README.md)　·　[独立完成一道变式](../practice/07-pipelines/README.md#try-c0409)

**原始资料**　[GitHub Docs · 1](https://docs.github.com/en/actions/about-github-actions/understanding-github-actions)　·　[GitHub Docs · 2](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax)

[← GitLab CI/CD](gitlab-ci.md)　·　[专题目录](README.md)

# 筒仓效应，为什么每一组都说成功，页面仍是旧的

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/06-delivery/README.md)　·　[独立练习](../practice/06-delivery/README.md#try-c0402)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[打开终端、进入目录、读命令、停止服务](basics/terminal.md)　·　[Node.js、npm、模块和 import](basics/modules.md)　·　[Node.js 进程、Map、require 与导出](basics/node-data.md)　·　[配置文件、缩进、环境变量与占位符](basics/config.md)

**需要时回看**　[DevOps](devops.md)

开发交出的是提交 B。构建记录只写「完成」，交付人员拿到一个叫 index.html 的文件。运维看到的是「页面返回 200」。读者报告没有编号。每组的描述都可能是真的，却没有一份记录能把它们串起来。

**筒仓效应**描述团队之间的目标、信息或责任被隔开，各自优化自己的环节，交接时缺少共同的上下文和反馈。这里的症状是无法回答一个具体问题，发布的究竟是哪次改动产生的文件？

## 做一次找断点的纸面练习

假设从四处得到下面的信息，A、B 是两次不同提交，h1、h2 是两个不同文件摘要的简写。

| 来源 | 记录 |
| --- | --- |
| 开发 | 提交 B，标题包含编号 |
| 构建 | B 测试通过，产物摘要 h2 |
| 交付 | preview 写入 h2，demo 仍报告 h1 |
| 读者反馈 | 打开的正是 demo，标题没有编号 |

先别去改代码。能确认的第一处不一致是从 preview 到 demo。也许 demo 的人工步骤还没执行，也许发布作业取回了旧制品。要继续区分这两种原因，去看任务是否运行、拿到哪份制品，不能仅凭 h1 就认定某人操作失误。

## 在本机观察两份目录怎么分离

进入一份干净的配套 06-delivery 副本，确认与 05-deps 相邻，按上一课准备环境。执行下面命令。

```bash
bash ci.sh
node release.cjs promote preview
test -f sandbox/preview/index.html && printf 'preview exists\n'
test -f sandbox/demo/index.html || printf 'demo missing\n'
```

`test -f` 检查文件是否存在。`&&` 表示前面成功才执行后面，`||` 则是前面失败才执行后面。干净副本应出现 preview exists 与 demo missing。此时预览人员说「页面已更新」没有错，但这个判断只针对 preview。若目录被之前的实验用过，demo 也可能存在而且是旧的，所以还需要核对内容和摘要。

## 怎样把信息接起来

用一行共同的记录把提交、测试、制品摘要、目标、回读结果连起来。任何人都能从读者看到的目标往回定位到本次变更。再把问题转成改进措施，例如把任务名称写为「更新预览」，把正式放行与发布后复核分成可观察的动作。不要用一条含糊的「成功」覆盖所有步骤。

<details>
<summary>练习　若 demo 回读也是 h2，读者却仍看到旧标题，应该把问题交给哪一组？</summary>

先共同补齐证据。确认读者访问的实际域名、路径、响应版本，以及中间缓存是否仍然有效。让维护交付和请求路径的人一起复现，找到第一处从 h2 变回 h1 的位置，再决定谁修复、怎样加检查。不能仅凭最后呈现的症状划定责任。

</details>

## 换个情况，自己判断

开发说交了 B，发布人员只拿到 index.html，值班人员只知道页面返回 200。如何减少部门之间的信息断点？

- **A**　只把所有文件继续统一命名为 index.html
- **B**　增加更多只在各自小组内部能看到的成功状态
- **C**　让交接双方按同一个版本标识追踪产物，共享最终验收要求

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 C。** 使用同一组版本信息和具体预期，才能发现哪次交接出现了错位。

**如果你选了 A**　固定文件名便于访问，但同名文件可能来自不同版本，仍缺少对应证据。

**如果你选了 B**　各自记录更多状态仍未让下一组知道拿到的是哪一次工作的结果。

</details>

---

**继续动手**　[只构建一次，把验过的页面送到两个目录](../practice/06-delivery/README.md)　·　[独立完成一道变式](../practice/06-delivery/README.md#try-c0402)

**原始资料**　[AWS](https://aws.amazon.com/devops/what-is-devops/)

[← DevOps](devops.md)　·　[专题目录](README.md)　·　[CI/CD 工具链 →](cicd-toolchain.md)

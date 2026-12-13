# 持续交付，先准备好一份随时可发的页面

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/06-delivery/README.md)　·　[独立练习](../practice/06-delivery/README.md#try-c0405)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[打开终端、进入目录、读命令、停止服务](basics/terminal.md)　·　[Node.js、npm、模块和 import](basics/modules.md)　·　[Node.js 进程、Map、require 与导出](basics/node-data.md)　·　[配置文件、缩进、环境变量与占位符](basics/config.md)

**需要时回看**　[持续集成](continuous-integration.md)

今天下午两点，代码已经合入并通过检查。负责人希望晚上八点再决定是否正式发布。怎样保证八点拿到的还是两点验过的那份页面，而且不必临时重做构建？

**持续交付**强调让通过检查的改动保持可发布状态。自动准备、测试和传递候选版本，正式放行可以保留明确的人为决策。本例只用 preview、demo 两个本机目录模拟两个阶段。

## 做一次“上午构建，下午放行”

在完整配套副本的 06-delivery 目录运行。需 Bash、Node.js 24 或 26、npm 11，保持前一章依赖目录相邻。

```bash
bash ci.sh
node verify.cjs
node release.cjs promote preview
cat release/SHA256SUMS
cat sandbox/preview/index.html
```

打开预览 HTML，核对标题和编号。保留日志中的摘要，先**停在这里**。只要是全新副本，demo 页面还没有产生。这一停就是人工决定的地方。如果内容不符，拒绝当前候选版本，回到代码修正并产生新的候选。

若通过检查，继续执行以下命令，无需再 build。

```bash
node release.cjs promote demo
sha256sum release/index.html sandbox/preview/index.html sandbox/demo/index.html
```

Linux 或 Git Bash 的 `sha256sum` 会按文件内容计算 64 位十六进制表示的 SHA-256 摘要。三个路径前面的摘要字符串应完全一样。在 PowerShell 也可分别执行 `Get-FileHash -LiteralPath ".\release\index.html"` 等命令核对三个文件。

## 看懂 promote 函数内部怎样把关

打开 release.cjs 找到 `promote(stage)`。`stage` 收到 preview 或 demo。`["preview","demo"].includes(stage)` 只接受这两个目标。`check()` 读出原件并核验摘要和页面标题，成功后才返回需要复制的字节。

接着 `path.join` 拼出目标路径，`mkdirSync` 确保目录存在。程序先写一个新临时文件，再用 `renameSync` 切换到目标文件名，最后重读并比较摘要。把核验放在替换之前，可以避免已知损坏的候选版本先覆盖上一份完好的页面。多文件、并发发布、数据库变更还需要另外设计。

## 为什么还要检查标题

摘要能帮助核对内容是否与预期文件一致。若源文件本来就错，生成摘要时它照样有摘要。`assert.ok(...includes("<h1>Blue Sea, revised [17]</h1>"))` 另外验证业务要求。若来源文件和清单同时被替换，单靠摘要也不能证明是谁发布的。实际部署还要保护制品的来源、权限和保留时间。

<details>
<summary>练习　审批通过后发现候选文件已经过期，可以在发布任务重新执行 build 吗？</summary>

重新构建可能受依赖、环境、时间或源码变化影响。应先取得可追溯的原制品并核对标识和摘要。若无法找回，就把重新构建的版本当作新的候选，重新验证和确认。不要把原先的批准直接套到身份不明的同名文件上。

</details>

## 换个情况，自己判断

下午两点已经验证完网页，业务负责人晚八点再决定是否发布。怎样保持持续交付所要求的可发布状态？

- **A**　两点只要验证成功就必须立即自动推给所有用户
- **B**　留存并在获批后使用两点验证过的制品
- **C**　晚八点才开始第一次安装依赖和运行测试

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 B。** 自动化完成到可放行阶段，正式发布时间仍可由业务决定。延迟期间还要确保制品可用。

**如果你选了 A**　持续交付允许保留人工放行决定。自动进入生产还需要更进一步的部署安排。

**如果你选了 C**　这样批准时还不知道这一版能否交付，临近发布才会发现失败。

</details>

---

**继续动手**　[只构建一次，把验过的页面送到两个目录](../practice/06-delivery/README.md)　·　[独立完成一道变式](../practice/06-delivery/README.md#try-c0405)

**原始资料**　[AWS](https://aws.amazon.com/devops/continuous-delivery/)

[← 持续集成](continuous-integration.md)　·　[专题目录](README.md)　·　[持续部署 →](continuous-deployment.md)

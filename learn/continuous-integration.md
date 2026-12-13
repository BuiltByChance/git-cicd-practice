# 持续集成，改坏一行代码，看哪一步先把它拦住

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/06-delivery/README.md)　·　[独立练习](../practice/06-delivery/README.md#try-c0404)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[打开终端、进入目录、读命令、停止服务](basics/terminal.md)　·　[Node.js、npm、模块和 import](basics/modules.md)　·　[Node.js 进程、Map、require 与导出](basics/node-data.md)　·　[配置文件、缩进、环境变量与占位符](basics/config.md)

**需要时回看**　[CI/CD 工具链](cicd-toolchain.md)

两个人都在改书目程序。一个把编号改成圆括号，另一个仍按方括号读取。两边各自看着正常，放到一起就不符合约定。持续集成（CI）的核心做法是频繁整合小改动，并尽快在共同的代码状态上进行自动验证，让问题还容易定位时就暴露。

本课先做一个本机检查脚本。把它接到提交或评审事件上，并且团队持续合入和处理失败后，才形成持续的工作方式。

## 第一轮先见到绿色

用全新的配套练习副本，保持相邻的 05-deps 与 06-delivery。准备 Bash、Node.js 24 或 26 和 npm 11。在 06-delivery 目录执行。

```bash
bash ci.sh
node verify.cjs
```

第一条依次安装、测试、构建、检查。应看见两项测试通过，以及 verified 后的摘要。第二条验证若一份临时复制的页面被改坏，程序会拒绝把它放到目标位置。出现 `changed copy rejected, previous page intact` 表示这个反例也通过。

## 第二轮故意把一行改错

打开 05-deps/label.cjs，找到 label 函数里的 return。只在练习副本暂时换成下列一行。

```js
return chalk.blue(book.title.trim()) + " (" + book.id + ")";
```

这个写法在语法上没有错误，仍然能返回一句书名，只是格式从 `[17]` 变成 `(17)`。打开同目录 label.test.cjs，找到 `assert.ok(text.endsWith(" [17]"))`。`endsWith` 检查结尾，返回 true 或 false，`assert.ok` 遇到 false 就让用例失败。

回到 06-delivery，分开输入下面两行。用普通交互式 Bash 运行。

```bash
bash ci.sh
echo $?
```

这一次要看到测试失败，上一条命令的退出码非零。先找失败的测试名与断言所在行，别被最后几行汇总吓住。检查本轮有无新的 verified 输出。脚本中的测试先失败，后面的 build 不应执行。

## 旧文件为什么还在

第一轮已经生成过 release/index.html。第二轮失败后，目录可能原封不动留在磁盘。如果后续平台只看「文件存在」，就可能把旧页面当作本次新结果。每轮用独立目录，要求本次检查成功，再让下游取得有明确来源的制品，才能区分这两个版本。

把 return 恢复成原句，重跑 `bash ci.sh`。确认两个测试重新通过，构建与验证都完成。这样你已经经历了通过、失败、恢复三轮。

<details>
<summary>练习　如果把测试也改成期望圆括号，是否就能交付了？</summary>

还要看需求是否真的改了。这个工程的 release.cjs 在构建时还会检查完整书名，check 又会检查页面里的 h1。只改测试会让后一层继续失败。若需求确实更新，需要一起更新业务约定、依赖它的代码、测试与发布验证，并让评审看到变化。

</details>

## 换个情况，自己判断

同伴把编号格式从 &#91;17&#93; 改成 (17)，下游读取器仍只接受方括号。哪项 CI 检查最早能把这个冲突暴露出来？

- **A**　验证读取器能接受生成的编号
- **B**　只检查两个文件是否都存在
- **C**　只让编辑者自己确认喜欢哪一种括号

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 A。** 用共同的接口预期连接两边，小改动合在一起就能尽早暴露不兼容。

**如果你选了 B**　文件在目录中并未证明内容能配合，两个版本都可能通过存在性检查。

**如果你选了 C**　这个问题涉及下游的读取约定。只看显示偏好不能代替兼容性验证。

</details>

---

**继续动手**　[只构建一次，把验过的页面送到两个目录](../practice/06-delivery/README.md)　·　[独立完成一道变式](../practice/06-delivery/README.md#try-c0404)

**原始资料**　[AWS](https://aws.amazon.com/devops/continuous-integration/)

[← CI/CD 工具链](cicd-toolchain.md)　·　[专题目录](README.md)　·　[持续交付 →](continuous-delivery.md)

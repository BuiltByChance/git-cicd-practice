# 持续部署，把最后一次人为点击换成能验证的放行条件

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/06-delivery/README.md)　·　[独立练习](../practice/06-delivery/README.md#try-c0406)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[打开终端、进入目录、读命令、停止服务](basics/terminal.md)　·　[Node.js、npm、模块和 import](basics/modules.md)　·　[Node.js 进程、Map、require 与导出](basics/node-data.md)　·　[配置文件、缩进、环境变量与占位符](basics/config.md)

**需要时回看**　[持续交付](continuous-delivery.md)

昨天的流程停在 preview，等人核对。现在团队希望符合检查条件的每个改动都自动进入生产。怎样保证失败的改动停下来，发布后出了问题还能恢复？

**持续部署**让符合约定的变更自动进入生产环境。持续交付可以把是否上生产留给人决定。自动化程度提高后，自动验收、发布后的健康检查和失败恢复会直接影响读者体验。

## 先把最后一步接起来，只操作本机

在完整配套练习副本的 06-delivery 目录新建 `auto.sh`。只使用练习自带的两个目标。本例用于模拟控制流程，没有连接生产环境。

```bash
set -euo pipefail
bash ci.sh
node verify.cjs
node release.cjs promote preview
grep -Fq '<h1>Blue Sea, revised [17]</h1>' sandbox/preview/index.html
node release.cjs promote demo
grep -Fq '<h1>Blue Sea, revised [17]</h1>' sandbox/demo/index.html
printf 'demo accepted\n'
```

运行 `bash auto.sh`。`set -e` 让这里未处在条件判断中的失败命令停止脚本。`-u` 帮助发现未设变量，`pipefail` 处理管道里的失败。`grep` 在文件中寻找内容，`-F` 当作固定文字，方括号不会被当成特殊匹配规则。`-q` 只通过退出状态表达是否找到。

预览中确实读到标题，才进入 demo。最后再读一次 demo 中的内容才打印成功。这个脚本仍由你手工启动，目标只有本机文件夹。真实持续部署还需由合入等事件自动触发，经过已定义的检查后自动抵达真正的生产目标。

## 让它失败一次

在 `auto.sh` 中，**只改第一次 grep** 的预期编号，把 17 改成 99，保留第二次的 17。重新执行并立即用 `echo $?` 查看退出状态。应有 preview ready，随后停止，不再出现本轮的 demo ready 和 demo accepted。此时上一轮的 demo 文件可能仍在，比较日志与文件时间时要注意它属于哪一次。恢复编号再试。

## 在生产环境还缺什么

1. 先让小部分流量接触新版本，确认请求失败率、关键业务结果和延迟符合要求。有些关键能力还需要主动发出已知答案的请求。
2. 发现退化时停止增加流量，按事先验证的方式切回旧制品，并确认真正的用户入口恢复。若数据库结构已经改变，必须确认旧程序仍能处理数据。
3. 功能开关可以让代码先部署，但暂不向所有人开放新功能。部署完成、功能开放、实际使用成功是不同的时刻。

脚本里最后一条 grep 若失败，demo 文件已经写过了。`set -e` 只能阻止继续执行，不能自动让已完成的步骤倒退。配套的回退题要求保留旧版文件和对应的验证逻辑，再次送回目标并读回。

<details>
<summary>判断题　每天凌晨定时部署一次已经由人逐个批准的版本，是否说明实现了持续部署？</summary>

仅有定时脚本还不足以下结论。逐个改动必须先等人工最终放行，说明关键决策仍在人手里。还要看每次合入怎样触发检查、哪些条件允许继续、合格改动能否无需每次人工决定就进入生产，以及失败能否及时被发现和处理。

</details>

## 换个情况，自己判断

团队希望符合检查条件的每次改动无需人工批准就进入生产。哪种流程同时保留了失败处理？

- **A**　每次完成测试后都固定等人点击批准再发布
- **B**　达标自动发布，监测异常并按需恢复
- **C**　自动发布就是连检查失败也继续上线

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 B。** 自动放行仍要有前置检查和发布后反馈。实际运行异常时需要能及时限制影响。

**如果你选了 A**　人工审批适合保留业务决策的交付流程，但这里明确要求满足条件后无需逐次批准。

**如果你选了 C**　自动化仍须尊重放行条件。忽略失败会把有问题的版本送出去。

</details>

---

**继续动手**　[只构建一次，把验过的页面送到两个目录](../practice/06-delivery/README.md)　·　[独立完成一道变式](../practice/06-delivery/README.md#try-c0406)

**原始资料**　[AWS](https://aws.amazon.com/devops/continuous-delivery/)　·　[docs.gitlab.com](https://docs.gitlab.com/administration/feature_flags/)

[← 持续交付](continuous-delivery.md)　·　[专题目录](README.md)　·　[Jenkins →](jenkins.md)

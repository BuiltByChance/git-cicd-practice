# 版本控制与持续交付 · 从头学

[专题首页](../README.md)　·　[从保存文件开始](basics/README.md)　·　[查语法](basics/symbols.md)　·　[逐步看](walk.md)　·　[按词找练习](../practice/index.md)　·　[闭卷自测](../practice/quiz.md)

在一个临时目录写一句话、保存版本、修改并比较差异。再把一次能通过检查的版本变成可重复交付的文件。

## 先完成一件小事　保存一次修改，再找回旧内容

[打开终端、进入目录、读命令、停止服务](basics/terminal.md) → [Bash 引号、变量、管道和参数](basics/bash.md) → [目录、版本与 Git 命令](basics/git.md) → [版本控制系统](version-control.md) → [Git](git.md) → [分支](branches.md)

查出工作文件、已选中的内容、已提交的版本，再把两个分支的改动都保留下来。

## 逐篇学习

第一次读代码，先按 [基础课目录](basics/README.md) 选择要补的写法。每篇开头给出本篇会用到的基础。遇到长程序先跟一组明确输入，看执行到哪一行时结果发生变化。每篇结尾有一道情境题，先选答案，再展开三种说法的理由，最后独立修改配套程序。

| 顺序 | 这篇解决什么问题 | 动手 |
| ---: | --- | --- |
| 01 | [版本控制，到底要记住文件的哪几件事](version-control.md) | [实作 01](../practice/01-local/README.md#learn-c0701) · [自己试](../practice/01-local/README.md#try-c0701) |
| 02 | [Git 一次 add 到底存了什么，为什么提交后还有改动](git.md) | [实作 04](../practice/04-git/README.md#learn-c0711) · [自己试](../practice/04-git/README.md#try-c0711) |
| 03 | [Git 分支，把版次和编号合到一起，亲手解决同一行冲突](branches.md) | [实作 04](../practice/04-git/README.md#learn-c0712) · [自己试](../practice/04-git/README.md#try-c0712) |
| 04 | [GitHub 从本地提交到别人能评审的改动](github.md) | [实作 04](../practice/04-git/README.md#learn-c0713) · [自己试](../practice/04-git/README.md#try-c0713) |
| 05 | [本地版本控制，工作文件消失后还能找回哪一版](local-vcs.md) | [实作 01](../practice/01-local/README.md#learn-c0702) · [自己试](../practice/01-local/README.md#try-c0702) |
| 06 | [SCCS 在改书名以前登记编辑，在改完以后交回修订](sccs.md) | [实作 01](../practice/01-local/README.md#learn-c0703) · [自己试](../practice/01-local/README.md#try-c0703) |
| 07 | [RCS 一份存档、一个工作文件和一把编辑锁](rcs.md) | [实作 01](../practice/01-local/README.md#learn-c0704) · [自己试](../practice/01-local/README.md#try-c0704) |
| 08 | [集中式版本控制，作者提交了，校对为什么还看不到](centralized-vcs.md) | [实作 02](../practice/02-central/README.md#learn-c0705) · [自己试](../practice/02-central/README.md#try-c0705) |
| 09 | [CVS 一个中央仓库、两份工作副本和一张发行标签](cvs.md) | [实作 02](../practice/02-central/README.md#learn-c0706) · [自己试](../practice/02-central/README.md#try-c0706) |
| 10 | [SVN 用一个修订号交付两份文件，再解决一次过期提交](subversion.md) | [实作 02](../practice/02-central/README.md#learn-c0707) · [自己试](../practice/02-central/README.md#try-c0707) |
| 11 | [分布式版本控制，两个人都能离线提交，下一次见面会怎样](distributed-vcs.md) | [实作 03](../practice/03-bitkeeper/README.md#learn-c0708) · [自己试](../practice/03-bitkeeper/README.md#try-c0708) |
| 12 | [BitKeeper 为什么改了文件还要再记录一个变更集](bitkeeper.md) | [实作 03](../practice/03-bitkeeper/README.md#learn-c0709) · [自己试](../practice/03-bitkeeper/README.md#try-c0709) |
| 13 | [Linus Torvalds 和 Git，为什么内核协作会需要另一种工作方式](linus-torvalds.md) | [实作 03](../practice/03-bitkeeper/README.md#learn-c0710) · [自己试](../practice/03-bitkeeper/README.md#try-c0710) |
| 14 | [依赖管理，别人发来的项目为什么不能直接运行](dependency-management.md) | [实作 05](../practice/05-deps/README.md#learn-c0801) · [自己试](../practice/05-deps/README.md#try-c0801) |
| 15 | [第三方库，把书名格式化和终端着色分开](third-party-library.md) | [实作 05](../practice/05-deps/README.md#learn-c0802) · [自己试](../practice/05-deps/README.md#try-c0802) |
| 16 | [直接依赖与传递依赖，只写两个名字为什么装来七个包](transitive-dependencies.md) | [实作 05](../practice/05-deps/README.md#learn-c0803) · [自己试](../practice/05-deps/README.md#try-c0803) |
| 17 | [运行依赖与开发依赖，为什么能启动却跑不了测试](production-dev-dependencies.md) | [实作 05](../practice/05-deps/README.md#learn-c0804) · [自己试](../practice/05-deps/README.md#try-c0804) |
| 18 | [语义化版本，^ 和 ~ 让哪些更新进得来](semver.md) | [实作 05](../practice/05-deps/README.md#learn-c0805) · [自己试](../practice/05-deps/README.md#try-c0805) |
| 19 | [锁文件，清单允许多个版本，另一台电脑怎样拿到这一次的组合](lockfile.md) | [实作 05](../practice/05-deps/README.md#learn-c0806) · [自己试](../practice/05-deps/README.md#try-c0806) |
| 20 | [DevOps 一行书名从提交到读者看见，中间谁来负责](devops.md) | [实作 06](../practice/06-delivery/README.md#learn-c0401) · [自己试](../practice/06-delivery/README.md#try-c0401) |
| 21 | [筒仓效应，为什么每一组都说成功，页面仍是旧的](silos.md) | [实作 06](../practice/06-delivery/README.md#learn-c0402) · [自己试](../practice/06-delivery/README.md#try-c0402) |
| 22 | [CI/CD 工具链，把五条命令连成一条可检查的流程](cicd-toolchain.md) | [实作 06](../practice/06-delivery/README.md#learn-c0403) · [自己试](../practice/06-delivery/README.md#try-c0403) |
| 23 | [持续集成，改坏一行代码，看哪一步先把它拦住](continuous-integration.md) | [实作 06](../practice/06-delivery/README.md#learn-c0404) · [自己试](../practice/06-delivery/README.md#try-c0404) |
| 24 | [持续交付，先准备好一份随时可发的页面](continuous-delivery.md) | [实作 06](../practice/06-delivery/README.md#learn-c0405) · [自己试](../practice/06-delivery/README.md#try-c0405) |
| 25 | [持续部署，把最后一次人为点击换成能验证的放行条件](continuous-deployment.md) | [实作 06](../practice/06-delivery/README.md#learn-c0406) · [自己试](../practice/06-delivery/README.md#try-c0406) |
| 26 | [Jenkins 读懂 Jenkinsfile，找到预览拿到的那份文件](jenkins.md) | [实作 07](../practice/07-pipelines/README.md#learn-c0407) · [自己试](../practice/07-pipelines/README.md#try-c0407) |
| 27 | [GitLab CI/CD 写三个任务，让最后一个等人看完预览](gitlab-ci.md) | [实作 07](../practice/07-pipelines/README.md#learn-c0408) · [自己试](../practice/07-pipelines/README.md#try-c0408) |
| 28 | [GitHub Actions 从手动运行一次，到验证两个任务用的是同一份文件](github-actions.md) | [实作 07](../practice/07-pipelines/README.md#learn-c0409) · [自己试](../practice/07-pipelines/README.md#try-c0409) |

---

[专题首页](../README.md)　·　[从保存文件开始](basics/README.md)　·　[查语法](basics/symbols.md)　·　[逐步看](walk.md)　·　[按词找练习](../practice/index.md)　·　[闭卷自测](../practice/quiz.md)

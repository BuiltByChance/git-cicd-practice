# BitKeeper 为什么改了文件还要再记录一个变更集

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/03-bitkeeper/README.md)　·　[独立练习](../practice/03-bitkeeper/README.md#try-c0709)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[保存、修改和重新打开第一个网页](basics/files.md)　·　[打开终端、进入目录、读命令、停止服务](basics/terminal.md)　·　[Bash 引号、变量、管道和参数](basics/bash.md)　·　[目录、版本与 Git 命令](basics/git.md)

**需要时回看**　[分布式版本控制](distributed-vcs.md)　·　[SCCS](sccs.md)

书名发生一次修改，这是一份文件的新修订。若这次工作还同时修改了状态文件，怎样告诉另一份仓库「请把这两项当成一次完整改动拿走」？BitKeeper 的命令把文件修订与变更集分成了可观察的几步。

BitKeeper 是分布式版本控制系统。每份仓库有自己的历史，`ChangeSet`（变更集）把相关修订组织成可在仓库之间交换的工作单位。下面按配套实测的 7.3.3 版本读一遍。

## 先决定要在哪一边执行

在独立的 Linux 历史软件练习环境，按配套 03-bitkeeper 说明准备 bk，运行 `bk version`。可以直接执行 `sh distributed.sh`，它会在新临时目录验证三阶段结果。若逐行操作，另选全新空目录，使用普通用户，无需任何网络仓库。

```bash
bk setup -f -Fcheckout=get library
cd library
printf 'Blue Sea\n' > title.txt
bk new title.txt
bk commit -yfirst
cd ..
bk clone library reader
```

`setup` 创建 library 仓库。这里用脚本中的非交互设置，`-Fcheckout=get` 将默认检出模式设为 get，准备修改时再显式执行 edit。`new` 让 title.txt 进入管理。`commit` 把相关修改收成一份变更集，`-yfirst` 为它提供说明。`clone` 复制到 reader 并记录它的父仓库关系。

## 在来源仓库做第二次修改

```bash
cd library
bk edit title.txt
printf 'Blue Sea, revised\n' > title.txt
bk delta -yrevised title.txt
bk commit -ysecond
cd ../reader
cat title.txt
```

`edit` 表示准备编辑这个文件。`delta` 把本次修改登记成文件修订，说明为 revised。`commit` 形成带说明 second 的变更集。两条命令后的说明不同，是为了看清它们属于不同层次。现在位于 reader，cat 应仍显示 Blue Sea。

## 让读者接收变更集

```bash
bk pull
cat title.txt
bk changes -r+
```

`pull` 在这里使用克隆时记下的来源取得新变更。这个例子里 reader 没有另改过同一处，结果应直接变成 Blue Sea, revised。`changes` 查看变更集，`-r+` 选最新端，可找出说明 second。不要拿首次文件修订号去推断仓库总共有几个变更集，仓库初始化本身会建立历史。

如果 edit 提示已在编辑状态，先查默认检出设置与此练习是否一致。如果另一侧拉不到刚改的标题，检查是否只写了工作文件、只做了 delta，或去错了来源路径。先在产生改动的地方查最新变更集，再查读取方。

<details>
<summary>反向练习　改成由 reader 加编号，再让 library 来取。最后一个 pull 在哪边运行？</summary>

先留在 reader 执行 `bk edit title.txt`，用编辑器补 [17]，再执行 `bk delta -yid title.txt` 和 `bk commit -ythird`。此时进入 library 查最新说明应仍是 second。在 library 中执行 `bk pull ../reader`，显式指向对方，再核对 third 和最终内容。

</details>

[建立仓库](https://www.bitkeeper.org/man/setup.html)　·　[文件修订](https://www.bitkeeper.org/man/delta.html)　·　[变更集](https://www.bitkeeper.org/man/commit.html)　·　[取得更新](https://www.bitkeeper.org/man/pull.html)

## 换个情况，自己判断

BitKeeper 中两个关联文件各有新的文件修订。要让另一份仓库作为一项完整工作取得它们，本课还要做什么？

- **A**　只在接收方修改目录名字就会出现新的变更集
- **B**　只保存工作文件，另一份独立克隆会自动读到它们
- **C**　用 bk commit 记录变更集再同步

<details>
<summary>选好了，再看每种说法的理由</summary>

**选 C。** 文件修订描述单个文件怎样变化。ChangeSet 组织一次工作的相关修订，仓库之间再交换这项工作。

**如果你选了 A**　生成变更集需要在有修订的仓库执行对应记录动作，目录名没有这样的含义。

**如果你选了 B**　两个克隆有自己的历史与文件，普通保存不会在它们之间传递。

</details>

---

**继续动手**　[从 Linux 内核协作史理解克隆、本地提交与拉取](../practice/03-bitkeeper/README.md)　·　[独立完成一道变式](../practice/03-bitkeeper/README.md#try-c0709)

**原始资料**　[bitkeeper.org](https://www.bitkeeper.org/)　·　[Pro Git](https://git-scm.com/book/en/v2/Getting-Started-A-Short-History-of-Git)

[← 分布式版本控制](distributed-vcs.md)　·　[专题目录](README.md)　·　[Linus Torvalds →](linus-torvalds.md)

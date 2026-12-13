# 集中式版本控制，作者提交了，校对为什么还看不到

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/02-central/README.md)　·　[独立练习](../practice/02-central/README.md#try-c0705)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[目录、版本与 Git 命令](basics/git.md)　·　[Bash 引号、变量、管道和参数](basics/bash.md)　·　[Python 变量、缩进、列表、字典和循环](basics/python.md)　·　[保存、修改和重新打开第一个网页](basics/files.md)

**需要时回看**　[版本控制系统](version-control.md)　·　[本地版本控制](local-vcs.md)

两人都在修改书目。作者说「我已经交了」，校对打开自己的 title.txt，仍是旧版。他俩可能说的都对。把桌面分成三个位置，就能看出差在哪一步。

## 在纸上摆三份内容

**集中式版本控制**通常把团队共享的版本历史集中管理在一份中央仓库中。成员先签出一份工作副本，在里面改文件，提交给中央仓库。其他成员需要再获取更新。中央仓库可以通过网络提供服务，本课把它放在本机的独立路径。

| 动作完成后 | 作者副本 | 中央仓库 | 校对副本 |
| --- | --- | --- | --- |
| 两人都签出 | 原名 | 原名 | 原名 |
| 作者在编辑器保存 | 带版次 | 原名 | 原名 |
| 作者提交成功 | 带版次 | 带版次 | 原名 |
| 校对更新成功 | 带版次 | 带版次 | 带版次 |

签出（checkout）在这里先取得受版本控制的工作副本。提交（commit）将变更交给服务器管理的历史。更新（update）把仓库中的新内容带回自己的副本。若两边都改过同一处，更新可能还需要解决冲突。

## 用三个变量体验「各自停在不同版本」

在 `central.py` 写下以下内容并执行 `python central.py`。这里假设没有冲突，只模拟文字的变化，不会连接仓库。

```python
central = "Blue Sea"
author = central
reader = central
author += ", revised"
print(author, central, reader, sep=" | ")
central = author
print(author, central, reader, sep=" | ")
reader = central
print(author, central, reader, sep=" | ")
```

`=` 把右边当前的值交给左边的名字。它没有让两个名字永远同步。`+=` 这里接上新文字，`sep` 规定 print 在各项之间插入什么。输出第一行只有左边变了，第二行左、中相同，第三行三者才一致。真实的 update 会考虑你是否也有本地修改，不能把简单赋值当成完整合并算法。

## 如果中央仓库暂时不能访问

已签出的普通文件还在，可以继续编辑。某些检查能依靠本地保存的基础版本完成，例如 SVN 能对照基础内容查看本地差异。但向团队中央历史提交、从中央取得新修订通常需要等恢复连接。下一篇用 CVS 看单个文件的修订，再用 SVN 看一次提交如何包含两个文件。

<details>
<summary>自查　仓库管理员看到新书名，校对已经更新却还是旧名，应该先问哪几件事？</summary>

先核对双方指向的是不是同一个仓库与项目路径，再检查工作副本是否固定了旧标签、分支或修订，更新过程中有没有冲突以及校对最后打开的是哪一份文件。不要直接把作者目录覆盖到校对副本，可能会丢掉对方还没提交的工作。

</details>

---

**继续动手**　[让作者和校对通过同一个中央仓库交换改动](../practice/02-central/README.md)　·　[独立完成一道变式](../practice/02-central/README.md#try-c0705)

**原始资料**　[Pro Git](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control)

[← RCS](rcs.md)　·　[专题目录](README.md)　·　[CVS →](cvs.md)

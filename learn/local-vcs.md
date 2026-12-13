# 本地版本控制，工作文件消失后还能找回哪一版

[专题首页](../README.md)　·　[从头学](README.md)　·　[配套实作](../practice/01-local/README.md)　·　[独立练习](../practice/01-local/README.md#try-c0702)

**第一次读代码**　[基础课](basics/README.md)　·　[术语和符号](basics/symbols.md)　·　[目录、版本与 Git 命令](basics/git.md)　·　[Bash 引号、变量、管道和参数](basics/bash.md)　·　[Python 变量、缩进、列表、字典和循环](basics/python.md)　·　[保存、修改和重新打开第一个网页](basics/files.md)

**需要时回看**　[版本控制系统](version-control.md)

你在同一台电脑里有两个位置。桌面上的 title.txt 是正在修改的工作文件，另一个位置保存它每次登记过的历史。假设工作文件没了，能从历史里取回什么？假设损坏的是历史文件，答案又有什么不同？

## 先画出工作文件与历史的分工

| 时刻 | 正在编辑的内容 | 历史中已有的版本 |
| --- | --- | --- |
| 刚登记 | Blue Sea | 1.1 原名 |
| 编辑器按保存 | Blue Sea, revised | 仍只有 1.1 |
| 提交本次修订 | Blue Sea, revised | 1.1 和 1.2 |
| 再加 [17]，只在编辑器保存 | Blue Sea, revised [17] | 仍只有 1.1 和 1.2 |

**本地版本控制**把记录修订的资料放在本机，读写本地文件就能管理历史。SCCS 与 RCS 是理解这件事的经典工具。它们的历史结构各有特点，这里先看共同结果。

## 用四行数据模拟「从历史里读」

新建 `local_book.py`，运行 `python local_book.py`。下面用一个字典当练习模型，运行结束就消失，真正的版本文件会保存在磁盘上。

```python
history = {"1.1": "Blue Sea"}
working = history["1.1"] + ", revised"
history["1.2"] = working
working += " [17]"
print(history["1.1"])
print(history["1.2"])
print(working)
```

版本号写成字符串，避免把 1.10 当成和 1.1 数值相同的小数。第二行取出文字并拼出新字符串，第三行按编号记下它。第四行只让 working 指向更长的文字。最后打印三行，只有第三行带编号。想查看原名，读取 `history["1.1"]` 就行，无需覆盖工作文件。

## 在实际目录里应该保护什么

SCCS 示例的历史在 `SCCS/s.title.txt`，RCS 的在 `RCS/title.txt,v`。两者旁边的可编辑文件都叫 title.txt。如果只复制当前工作文件到另一个目录，就带不走全部说明和历史。若工作文件丢失，通常能从完整历史重建已登记的版本，未登记的 [17] 没有这个保证。不要为了验证而删除任何实际文件，下一课会把旧版本另存出来。

<details>
<summary>练习　书名和价格分别有 1.2 版本，能证明它们是经过同一轮审批的组合吗？</summary>

仅凭两个文件恰好同号不能证明。它们可以有各自独立的修订序列。需要额外记录这次发布选择了哪些修订，或者使用能在一次提交里为整个项目保存一致状态的工具。版本控制也不能单凭修订号告诉你谁完成了业务审批。

</details>

---

**继续动手**　[改一行书名，再找回改动前的原文](../practice/01-local/README.md)　·　[独立完成一道变式](../practice/01-local/README.md#try-c0702)

**原始资料**　[Pro Git](https://git-scm.com/book/en/v2/Getting-Started-About-Version-Control)

[← 代码托管平台与 GitHub](github.md)　·　[专题目录](README.md)　·　[SCCS →](sccs.md)

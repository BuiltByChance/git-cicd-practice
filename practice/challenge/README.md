# 改错挑战 · 文件名和大小都没变，发布的还是验过的那一份吗

[专题首页](../../README.md)　·　[技术索引](../index.md)　·　[闭卷自测](../quiz.md)

**目标**　按文件清单、SHA-256 和提交号复核整个制品目录，识别同大小替换、漏文件和混入的旧产物。

**实测**　Python 3.13。已验证初始实现触发失败，参考实现通过同一套 6 项检查。

## 先复现失败

工作目录 `practice/challenge`。运行环境为 Python 3.10+ 标准库。初始文件特意保留了问题，第一次出现失败属于预期。只改 [work.py](work.py)，保留 [检查程序](check.py) 作为对照。

预览环境显示书号 17，演示目录显示 18。两个 HTML 文件名称相同、长度相同，流水线也说复制成功。检查程序会创建一棵临时目录，生成一份模拟构建时保存的清单，再分别改变提交号、内容或文件集合。练习不连接 GitHub，不执行部署。

输入是本机受控的普通文件目录，没有符号链接。`root` 为 pathlib.Path，`manifest` 含 `commit` 和 `files`。files 用相对路径映射到小写 SHA-256 十六进制摘要，文件分隔符统一为 `/`。`expected_commit` 由验收方给定。

```sh
python check.py
```

修好后用 `python check.py --answer` 对照。Windows 也可用 `py -3` 代替 python。

## 写下预测后再改

1. 判断清单的提交号是否等于本次要发布的完整提交号。清单空或没有目标文件时拒绝。
2. 遍历整个目录，包括子目录。文件缺失、多余、内容不符都返回 False。不要修改输入、重建清单或删除额外文件。
3. 按原始字节计算摘要，包括换行和非文本内容。想一想清单和待检查目录同时被重新生成时，这个测试还能证明什么。

**[work.py](work.py)**

```python
def verify(root, manifest, expected_commit):
    return all((root / name).is_file() for name in manifest.get("files", {}))
```

## 对照答案

<details>
<summary>先尝试自己修好，再展开看原因和参考代码</summary>

受信的构建结果和独立记录的提交号是比对基准。文件集合相等才能避免遗漏资源或捎带上次的文件。逐个相对路径核对原始字节，把同名、同大小内容变化也识别出来。分块读取避免较大文件一次全部载入内存。摘要用于核对内容，清单的可信来源与制品的授权还需要由交付流程另行保证。

**[answer.py](answer.py)**

```python
import hashlib


def sha256(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(65536), b""):
            digest.update(chunk)
    return digest.hexdigest()


def verify(root, manifest, expected_commit):
    if manifest.get("commit") != expected_commit or not manifest.get("files"):
        return False
    actual = {p.relative_to(root).as_posix(): sha256(p)
              for p in root.rglob("*") if p.is_file()}
    return actual == manifest["files"]
```

</details>

## 再加一条测试

在第六章本地交付流程里加入一个 CSS 文件。复制到两个目录，给其中一份 CSS 结尾增加一个空格。验证通过的目录不受影响，失败的目录停止放行。回到旧标签重新取已留存制品，重跑相同检查。

[Python 摘要计算](https://docs.python.org/3/library/hashlib.html)　·　[GitHub Actions 制品验证](https://docs.github.com/en/actions/using-workflows/storing-workflow-data-as-artifacts)

**回到对应章节**　[04-git](../04-git/README.md)　·　[06-delivery](../06-delivery/README.md)　·　[07-pipelines](../07-pipelines/README.md)

---

**全部文件**　[answer.py](answer.py)　·　[check.py](check.py)　·　[work.py](work.py)

[专题首页](../../README.md)　·　[技术索引](../index.md)　·　[闭卷自测](../quiz.md)

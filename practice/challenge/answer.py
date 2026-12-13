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

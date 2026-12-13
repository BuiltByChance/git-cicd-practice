def verify(root, manifest, expected_commit):
    return all((root / name).is_file() for name in manifest.get("files", {}))

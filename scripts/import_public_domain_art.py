import json, pathlib, time, urllib.request, hashlib
root = pathlib.Path(__file__).resolve().parents[1] / "media/public-domain"
root.mkdir(parents=True, exist_ok=True)
ids = [14003,14004,17455,221483,14944]
manifest = []
def fetch(url):
    with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "Rhythm art archive/1.0"}), timeout=45) as response:
        return response.read()
for ident in ids:
    data = json.loads(fetch(f"https://collectionapi.metmuseum.org/public/collection/v1/objects/{ident}"))
    if data.get("isPublicDomain") is not True or not data.get("primaryImage"):
        raise RuntimeError(f"Rights or image unavailable: {ident}")
    url = data["primaryImage"]
    if not url.startswith("https://images.metmuseum.org/"):
        raise RuntimeError("Unexpected image host")
    raw = fetch(url)
    if not raw.startswith(b"\xff\xd8\xff"):
        raise RuntimeError("Expected JPEG")
    name = f"met-{ident}.jpg"
    (root / name).write_bytes(raw)
    manifest.append(dict(file=name, title=data.get("title"), artist=data.get("artistDisplayName"), source=data.get("objectURL"), image=url, license="CC0", sha256=hashlib.sha256(raw).hexdigest()))
    time.sleep(1)
(root / "manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")

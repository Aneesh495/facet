from pathlib import Path
import hashlib, json, shutil, sys, tarfile

root = Path(__file__).resolve().parents[1]
output = root / "build-demo"
archive = root / "dist/facet-symbolic-proofs.tar.gz"
output.mkdir(exist_ok=True)
bundle = archive.read_bytes()
modules = ("Boundary","Incidence","VertexLink","GlobalLinks","Connectedness","Cut","ChainSummary","EdgeClasses","PairedClasses","IncidenceCardinality","PairedEuler","FacePermutation","PermutationIncidence","PermutationCounts")
def sha(data): return hashlib.sha256(data).hexdigest()
with tarfile.open(archive, "r:gz") as tar:
    def read(name):
        member = tar.getmember(name)
        assert member.isfile() and member.size <= 1_000_000
        return tar.extractfile(member).read()
    manifest = dict(line.split("  ",1)[::-1] for line in read("MANIFEST.sha256").decode().splitlines())
    records = []
    for name in modules:
        texts = []
        for path in [f"src/Facet/Topology/{name}.agda",f"tests/agda/{name}Proof.agda",f"tests/agda/{name}Negative.agda"]:
            data = read(path)
            assert manifest[path] == sha(data)
            assert data.startswith(b"module ") or b"module " in data[:1500]
            texts.append({"path":path,"sha256":sha(data),"source":data.decode()})
        records.append({"name":name,"files":texts})
    assert len(records)==14 and sum(len(x["files"]) for x in records)==42
for name in ["index.html","style.css","app.mjs"]:
    shutil.copy(root / "pages-proof" / name, output / name)
shutil.copy(archive, output / archive.name)
(output/"proofs.json").write_text(json.dumps({"compiler":"Agda 2.6.3","scope":"Isolated symbolic chain proofs; no geometry engine","archive_sha256":sha(bundle),"records":records},ensure_ascii=False),encoding="utf-8")
print("14 actual proof modules, 14 positive and 14 negative fixtures; 42 archive manifest digests match.")

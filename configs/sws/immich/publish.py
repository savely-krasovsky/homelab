import subprocess
import sys
from pathlib import Path
from tempfile import TemporaryDirectory
from urllib.parse import quote


source = Path(__file__).parent
root = Path(sys.argv[1])

# Render the protected map URLs on the host to keep the key out of OpenTofu state.
key = subprocess.check_output(
    ["podman", "secret", "inspect", "--showsecret", "--format={{.SecretData}}", "immich-map-key"],
    text=True,
).strip()
if not key:
    raise SystemExit("Empty Immich map key")

for path in source.glob("*.json"):
    content = path.read_bytes().replace(b"__IMMICH_MAP_KEY__", quote(key, safe="").encode())
    target = root / path.name
    if target.is_file() and target.read_bytes() == content:
        continue
    with TemporaryDirectory(dir=target.parent) as staging:
        temp = Path(staging) / target.name
        temp.write_bytes(content)
        temp.chmod(0o644)
        temp.replace(target)

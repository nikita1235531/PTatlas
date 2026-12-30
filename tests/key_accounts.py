"""Exercise the CLI against a disposable registry, never the active key list."""
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

with tempfile.TemporaryDirectory() as tmp:
    repo = Path(tmp) / "copy"
    tools = repo / "tools"
    tools.mkdir(parents=True)
    cli = tools / "keys.py"
    shutil.copy(Path(__file__).resolve().parents[1] / "tools" / cli.name, cli)
    registry = repo / "keys.json"
    registry.write_text("{}")
    output = Path(tmp) / "example.txt"

    def run(*args, ok=True):
        result = subprocess.run([sys.executable, cli, *args], capture_output=True)
        assert (result.returncode == 0) == ok, result.stderr
        return json.loads(registry.read_text())

    run("issue", "--output", output, ok=False)
    run("issue", "--output", output, "--user-id", "0", ok=False)
    user = "12345678901"
    records = run("issue", "--output", output, "--user-id", user)
    ident, entry = next(iter(records.items()))
    digest = hashlib.sha256(output.read_text().strip().encode()).hexdigest()
    assert entry["accountDigest"] == digest and "digest" not in entry
    assert entry["account"] == hashlib.sha256(f"UNI-account:{ident}:{user}".encode()).hexdigest()
    assert run("account", ident, "42", ok=False) == records
    run("bind", ident + "-" + "1" * 24)
    old = run("reset-account", ident)[ident]
    assert old["digest"] == digest and "device" in old and "account" not in old
    rebound = run("account", ident, "42")[ident]
    assert rebound["device"] == old["device"] and rebound["account"] != entry["account"]
    assert run("reset", ident)[ident]["account"] == rebound["account"]
    run("extend", ident, "--days", "1", ok=False)
    assert run("revoke", ident) == {}
    temp = run("issue", "--days", "1", "--output", Path(tmp) / "temp.txt", "--user-id", user)
    ident, entry = next(iter(temp.items()))
    run("extend", ident, "--days", "0", ok=False)
    extended = run("extend", ident, "--days", "7")[ident]
    assert extended == dict(entry, expires=entry["expires"]+7*86400)
    extended["expires"] = 1
    registry.write_text(json.dumps({ident:extended}))
    import time
    start = int(time.time())
    renewed = run("extend", ident, "--days", "1")[ident]
    assert start+86400 <= renewed["expires"] <= int(time.time())+86400
print("Account issuance, migration, independent resets and revocation passed")

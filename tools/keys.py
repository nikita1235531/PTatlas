"""Manage the public Universe key registry. Never commit the generated key file."""
import argparse
import hashlib
import json
from pathlib import Path
import secrets
import time

registry = Path(__file__).resolve().parents[1] / "keys.json"


def main():
    parser = argparse.ArgumentParser()
    commands = parser.add_subparsers(dest="action", required=True)
    issue = commands.add_parser("issue")
    issue.add_argument("--days", type=int, default=0, choices=range(36501), metavar="0..36500")
    issue.add_argument("--output", type=Path, required=True)
    commands.add_parser("revoke").add_argument("id")
    commands.add_parser("list")
    args = parser.parse_args()
    records = json.loads(registry.read_text())
    if args.action == "list":
        for ident, record in records.items():
            expiry = record["expires"]
            print(ident, time.strftime("%F %T UTC", time.gmtime(expiry)) if expiry else "permanent")
        return
    if args.action == "issue":
        if args.output.resolve().is_relative_to(registry.parent):
            parser.error("Choose an output path outside the repository")
        ident = secrets.token_hex(6)
        if ident in records:
            parser.error("Duplicate ID, retry")
        key = f"UNI-{ident}-{secrets.token_hex(16)}"
        records[ident] = dict(digest=hashlib.sha256(key.encode()).hexdigest(),
                              expires=int(time.time()) + args.days * 86400 if args.days else 0)
        args.output.touch(mode=0o600, exist_ok=False)
        args.output.write_text(key + "\n")
        print("Issued", ident)
    elif records.pop(args.id, None) is None:
        parser.error("Unknown key ID")
    temp = registry.with_suffix(".json.tmp")
    temp.write_text(json.dumps(records, indent=2, sort_keys=True) + "\n")
    temp.replace(registry)


if __name__ == "__main__":
    main()

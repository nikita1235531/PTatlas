"""Manage the public Universe key registry. Never commit the generated key file."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import secrets
import time

registry = Path(__file__).resolve().parents[1] / "keys.json"


def user_id(value):
    if not re.fullmatch(r"[1-9][0-9]{0,15}", value) or int(value) > 2**53 - 1:
        raise argparse.ArgumentTypeError("Expected a positive numeric Roblox UserId")
    return value


def bind_account(record, ident, owner):
    # Old clients only recognize digest. Require the account-aware client after binding.
    record["accountDigest"] = record.pop("digest")
    record["account"] = hashlib.sha256(f"UNI-account:{ident}:{owner}".encode()).hexdigest()


def main():
    parser = argparse.ArgumentParser()
    commands = parser.add_subparsers(dest="action", required=True)
    issue = commands.add_parser("issue")
    issue.add_argument("--days", type=int, default=0, choices=range(36501), metavar="0..36500")
    issue.add_argument("--output", type=Path, required=True)
    issue.add_argument("--user-id", type=user_id)
    extend = commands.add_parser("extend")
    extend.add_argument("id")
    extend.add_argument("--days", type=int, required=True, choices=range(1,36501), metavar="1..36500")
    account = commands.add_parser("account")
    account.add_argument("id")
    account.add_argument("user_id", type=user_id)
    commands.add_parser("reset-account").add_argument("id")
    commands.add_parser("revoke").add_argument("id")
    commands.add_parser("bind").add_argument("code")
    commands.add_parser("reset").add_argument("id")
    commands.add_parser("list")
    args = parser.parse_args()
    records = json.loads(registry.read_text())
    if args.action == "list":
        for ident, record in records.items():
            expiry = record["expires"]
            print(ident, time.strftime("%F %T UTC", time.gmtime(expiry)) if expiry else "permanent", "HWID" if "device" in record else "-", "UserId" if "account" in record else "-")
        return
    if args.action == "issue":
        if not args.days and not args.user_id:
            parser.error("Permanent keys require --user-id")
        if args.output.resolve().is_relative_to(registry.parent):
            parser.error("Choose an output path outside the repository")
        ident = secrets.token_hex(6)
        while ident.startswith("c10d"):
            ident = secrets.token_hex(6)
        if ident in records:
            parser.error("Duplicate ID, retry")
        key = f"UNI-{ident}-{secrets.token_hex(16)}"
        records[ident] = dict(digest=hashlib.sha256(key.encode()).hexdigest(),
                              expires=int(time.time()) + args.days * 86400 if args.days else 0)
        if args.user_id:
            bind_account(records[ident], ident, args.user_id)
        args.output.touch(mode=0o600, exist_ok=False)
        args.output.write_text(key + "\n")
        print("Issued", ident)
    elif args.action == "extend":
        record = records.get(args.id)
        if not record or not record.get("expires"):
            parser.error("Expected an existing temporary key")
        record["expires"] = max(record["expires"], int(time.time())) + args.days * 86400
        print("Expires", time.strftime("%F %T UTC", time.gmtime(record["expires"])))
    elif args.action in {"account", "reset-account"}:
        if args.id not in records:
            parser.error("Unknown key ID")
        record = records[args.id]
        if args.action == "account":
            if "account" in record:
                parser.error("Already bound. Reset the account first.")
            bind_account(record, args.id, args.user_id)
        else:
            if "account" not in record:
                parser.error("No account binding")
            record["digest"] = record.pop("accountDigest")
            del record["account"]
    elif args.action == "bind":
        match = re.fullmatch(r"([0-9a-f]{12})-([0-9a-f]{24})", args.code.strip().lower())
        if not match or match[1] not in records:
            parser.error("Invalid device code or unknown key")
        ident, code = match.groups()
        record = records[ident]
        if "device" in record:
            parser.error("Already bound. Reset the binding first.")
        record["device"] = hashlib.sha256(f"UNI-device:{ident}:{code}".encode()).hexdigest()
    elif args.action == "reset":
        if args.id not in records:
            parser.error("Unknown key ID")
        records[args.id].pop("device", None)
        records[args.id]["generation"] = secrets.token_hex(8)
    elif records.pop(args.id, None) is None:
        parser.error("Unknown key ID")
    temp = registry.with_suffix(".json.tmp")
    temp.write_text(json.dumps(records, indent=2, sort_keys=True) + "\n")
    temp.replace(registry)


if __name__ == "__main__":
    main()

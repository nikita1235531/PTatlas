"""Local terminal dashboard. Uses keys.py as the only registry writer."""
import json
from pathlib import Path
import subprocess
import sys
import time

from keys import registry


def panel():
    while True:
        records = json.loads(registry.read_text())
        print("\n  UNIVERSE   /   Ключи доступа\n")
        for idx, (ident, row) in enumerate(records.items(), 1):
            expiry = row["expires"]
            status = "Бессрочно" if not expiry else (
                time.strftime("%Y-%m-%d %H:%M UTC", time.gmtime(expiry))
                if expiry > time.time() else "Истёк")
            print(f"  {idx:3}   {ident}    {status}", "HWID ✓" if "device" in row else "—", "UserId ✓" if "account" in row else "—")
        print("\n  1 / 7 / 30 — выдать на срок в днях     0 — бессрочно")
        print("  a — привязать Roblox UserId     x — снять привязку UserId")
        print("  b — привязать HWID     u — сбросить HWID")
        print("  e — продлить     r — отозвать     q — выход")
        choice = input("> ").strip().lower()
        if choice == "q":
            return
        if choice in {"1", "7", "30", "0"}:
            folder = registry.parent.parent / "Universe-private"
            folder.mkdir(mode=0o700, exist_ok=True)
            out = folder / f"key-{time.time_ns()}.txt"
            args = ["issue", "--days", choice, "--output", str(out)]
            if choice == "0":
                args += ["--user-id", input("Roblox UserId получателя > ").strip()]
        elif choice in {"a", "x"}:
            ident = input("ID ключа > ").strip().lower()
            if ident not in records:
                continue
            if choice == "a":
                owner = input("Roblox UserId получателя > ").strip()
                if input(f"Привязать {ident} к {owner}? [да] > ").strip() != "да":
                    continue
                args = ["account", ident, owner]
            else:
                if input(f"Разрешить {ident} на всех аккаунтах? [да] > ").strip() != "да":
                    continue
                args = ["reset-account", ident]
        elif choice == "b":
            code = input("Код HWID из окна активации > ").strip()
            if code[:12] not in records or input(f"Привязать {code[:12]}? [да] > ").strip() != "да":
                continue
            args = ["bind", code]
        elif choice == "u":
            ident = input("ID для сброса HWID > ").strip()
            if ident not in records or input(f"Снять привязку {ident}? [да] > ").strip() != "да":
                continue
            args = ["reset", ident]
        elif choice == "e":
            ident = input("ID для продления > ").strip().lower()
            days = input("Добавить дней > ").strip()
            if ident not in records or not days.isdecimal():
                continue
            args = ["extend", ident, "--days", days]
        elif choice == "r":
            ident = input("ID для отзыва > ").strip()
            if ident not in records or input(f"Отозвать {ident}? [да] > ").strip() != "да":
                continue
            args = ["revoke", ident]
        else:
            continue
        result = subprocess.run([sys.executable, str(Path(__file__).with_name("keys.py")), *args])
        if result.returncode == 0:
            if args[0] == "issue":
                print("Файл ключа", out)
            print("Изменения локальные. Для активации опубликуйте keys.json в main.")


if __name__ == "__main__":
    try:
        panel()
    except (KeyboardInterrupt, EOFError):
        pass

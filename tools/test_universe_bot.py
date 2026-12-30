"""Offline smoke tests. No Discord connection or GitHub push."""
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile
import time
import universe_bot as bot


def test():
    assert bot.permitted(bot.GUILD.id,10,10)
    assert not bot.permitted(bot.GUILD.id,10,11)
    assert not bot.permitted(1,10,10)
    assert not bot.permitted(bot.GUILD.id,None,None)
    assert set(bot.TERMS)=={1,7,30,90,0}
    assert bot.issue.name=="ключ"
    with tempfile.TemporaryDirectory() as folder:
        def git(*args):
            return subprocess.check_output(["git",*args],cwd=folder).decode().strip()
        git("init","-q","-b","main")
        Path(folder,"keys.json").write_text("{}")
        Path(folder,"untouched").write_text("ok")
        git("add",".")
        git("-c","user.name=Test","-c","user.email=test@localhost","commit","-qm","init")
        git("switch","--detach","-q")
        try:
            bot.publish(0,None,folder)
            raise AssertionError("permanent key without account")
        except ValueError:
            pass
        for i,days in enumerate(bot.TERMS,1):
            start=int(time.time())
            key=bot.publish(days,None if days else "5225",folder)
            raw=git("show","main:keys.json")
            records=json.loads(raw)
            assert len(records)==i and key not in raw
            row=records[key.split("-")[1]]
            if days:
                assert start+86400*days<=row["expires"]<=int(time.time())+86400*days
            else:
                assert row["expires"]==0 and "account" in row and "digest" not in row
            assert row.get("digest",row.get("accountDigest"))==hashlib.sha256(key.encode()).hexdigest()
            assert git("diff","--name-only","main^","main")=="keys.json"
    print("Owner checks and all five expiry choices passed in an isolated Git repository")


if __name__=="__main__":
    test()

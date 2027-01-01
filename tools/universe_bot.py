"""Universe guild-only access command. Run locally, never store the bot token here."""
import argparse
import asyncio
import getpass
import hashlib
import json
import os
import secrets
import subprocess
import tempfile
import time

import discord
from discord import app_commands

import keys

GUILD = discord.Object(id=1587538007530152010)
REMOTE = "https://github.com/nikita1235531/PTatlas.git"
TERMS = {1:"24 часа", 7:"7 дней", 30:"30 дней", 90:"90 дней", 0:"Бессрочно"}
lock = asyncio.Lock()


def permitted(server, owner, caller):
    return server == GUILD.id and owner is not None and owner == caller


def publish(days, account, remote=REMOTE):
    if days not in TERMS or (days == 0 and not account):
        raise ValueError("Invalid key term or missing account")
    if account is not None:
        account = keys.user_id(account)
    # A disposable index avoids touching the player's branch, staged files or worktree.
    with tempfile.TemporaryDirectory() as repo:
        def git(*args, data=None):
            result = subprocess.run(["git", *args], input=data, cwd=repo, capture_output=True,
                                    env={**os.environ,"GIT_TERMINAL_PROMPT":"0"}, timeout=60, check=True)
            return result.stdout.decode().strip()

        git("init","--bare","--quiet")
        git("fetch","--quiet","--depth=1","--no-tags",remote,"refs/heads/main")
        base = git("rev-parse","FETCH_HEAD")
        records = json.loads(git("show",base+":keys.json"))
        ident = secrets.token_hex(6)
        while ident.startswith("c10d"):
            ident = secrets.token_hex(6)
        if ident in records:
            raise RuntimeError("ID collision")
        secret = f"UNI-{ident}-{secrets.token_hex(16)}"
        record = {"expires":int(time.time())+days*86400 if days else 0,
                  "digest":hashlib.sha256(secret.encode()).hexdigest()}
        if account:
            keys.bind_account(record,ident,account)
        records[ident] = record
        blob = git("hash-object","-w","--stdin",data=(json.dumps(records,indent=2,sort_keys=True)+"\n").encode())
        git("read-tree",base)
        git("update-index","--add","--cacheinfo",f"100644,{blob},keys.json")
        tree = git("write-tree")
        commit = git("-c","user.name=Universe","-c","user.email=universe@localhost",
                     "commit-tree",tree,"-p",base,"-m","Issue Universe access via Discord")
        # No force push. Concurrent changes reject this command rather than losing keys.
        git("push","--quiet",remote,commit+":refs/heads/main")
        return secret


class Universe(discord.Client):
    async def setup_hook(self):
        # Do not replace unrelated commands in an existing application.
        if any(c.name != "ключ" for c in await tree.fetch_commands(guild=GUILD)):
            raise RuntimeError("Use a dedicated Universe application")
        await tree.sync(guild=GUILD)


client = Universe(intents=discord.Intents(guilds=True), allowed_mentions=discord.AllowedMentions.none())
tree = app_commands.CommandTree(client)


@tree.command(name="ключ",description="Выдать ключ Universe (только владелец)",guild=GUILD)
@app_commands.guild_only()
@app_commands.default_permissions(administrator=True)
@app_commands.describe(срок="Период доступа",игрок="Roblox UserId цифрами. Обязательно для бессрочного ключа")
@app_commands.choices(срок=[app_commands.Choice(name=name,value=days) for days,name in TERMS.items()])
async def issue(interaction:discord.Interaction, срок:app_commands.Choice[int], игрок:str|None=None):
    guild = interaction.guild
    if not guild or not permitted(interaction.guild_id,guild.owner_id,interaction.user.id):
        await interaction.response.send_message("Только владелец Universe может выдавать ключи.",ephemeral=True)
        return
    try:
        if игрок is not None:
            keys.user_id(игрок)
        if срок.value not in TERMS or (not срок.value and not игрок):
            raise ValueError
    except (ValueError,argparse.ArgumentTypeError):
        await interaction.response.send_message("Проверь срок и числовой Roblox UserId. Для бессрочного ключа он обязателен.",ephemeral=True)
        return
    if lock.locked():
        await interaction.response.send_message("Выдача уже идёт. Дождись завершения.",ephemeral=True)
        return
    async with lock:
        await interaction.response.defer(ephemeral=True,thinking=True)
        try:
            secret = await asyncio.to_thread(publish,срок.value,игрок)
        except Exception:
            await interaction.edit_original_response(content="Не удалось подтвердить публикацию. Проверь доступ Git и реестр перед повтором.")
            return
        await interaction.edit_original_response(content=f"**Universe · {TERMS[срок.value]}**\n`{secret}`\nСкопируй сейчас. Передай покупателю в личные сообщения.")


if __name__ == "__main__":
    token = os.environ.pop("UNIVERSE_DISCORD_TOKEN",None) or getpass.getpass("Discord Bot Token: ")
    client.run(token,log_handler=None)

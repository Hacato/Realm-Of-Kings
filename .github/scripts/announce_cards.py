"""Publish only newly committed, explicitly requested Discord announcements."""
import json
import mimetypes
import os
import pathlib
import re
import sqlite3
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid

ROOT = pathlib.Path(__file__).resolve().parents[2]
REQUEST = re.compile(r"announcements/discord/[A-Za-z0-9_-]+\.json")
SHA = re.compile(r"[0-9a-f]{40}")
ID = re.compile(r"[1-9][0-9]{0,9}")

def changed_requests(before, after):
    if not SHA.fullmatch(before) or not SHA.fullmatch(after) or before == "0" * 40:
        raise ValueError("Invalid push comparison; no messages posted")
    paths = subprocess.check_output(
        ["git", "diff", "--no-renames", "--name-only", "--diff-filter=A", "-z",
         before, after, "--", "announcements/discord"], cwd=ROOT
    ).decode().split("\0")
    return [ROOT / p for p in paths if REQUEST.fullmatch(p)]

def read_request(path, root=ROOT):
    data = json.loads(path.read_text(encoding="utf-8"))
    if set(data) - {"card_id", "text", "database", "text_only", "message_id"} or not {"card_id", "text"}.issubset(data):
        raise ValueError("Expected card_id and text, with optional database or text_only")
    if "text_only" in data and data["text_only"] is not True:
        raise ValueError("text_only must be explicitly true")
    database_name = data.get("database", "Realm Of Kings.cdb")
    if database_name not in ("Realm Of Kings.cdb", "Best Packs.cdb", "C.Studios.cdb", "saint-seiya.cdb", "Slayers Society.cdb", "Apophis.cdb", "Arcana-Force.cdb", "Blackwing.cdb", "Blue-Eyes.cdb", "Chemicals.cdb", "Crystal-Beast.cdb", "Cubics.cdb", "Cyberdark.cdb", "Dark-Machine.cdb", "Darkness.cdb", "DDM.cdb", "Destiny-HERO.cdb", "Dragon.cdb", "Egyptian-God.cdb", "Exodia.cdb", "Fiend.cdb", "Flamvell.cdb", "Generics.cdb", "Genex.cdb", "Guardian.cdb", "Harpie.cdb", "Herald.cdb", "Labyrinth.cdb", "Light-Machine.cdb", "LV.cdb", "Madoka.cdb", "Madoka2.cdb", "Madolche.cdb", "Magnets.cdb", "Meklord.cdb", "Neos.cdb", "Nordic.cdb", "Poker.cdb", "Psychic-Armor.cdb", "Red-Eyes.cdb", "Roids.cdb", "Silent.cdb", "Synchro.cdb", "ToonMan.cdb", "Undertale.cdb", "Venom.cdb", "Volcanic.cdb", "Worm.cdb", "Yubel.cdb", "Ojama.cdb"):
        raise ValueError("Unsupported announcement database")
    card_id = str(data["card_id"])
    if not ID.fullmatch(card_id):
        raise ValueError("Invalid card ID")
    text = data["text"]
    if not isinstance(text, str) or not text.strip() or len(text) > 4096:
        raise ValueError("Announcement text must contain 1–4096 characters")
    database = root / database_name
    with sqlite3.connect(database.resolve().as_uri() + "?mode=ro", uri=True) as db:
        row = db.execute("SELECT texts.name FROM texts JOIN datas USING(id) WHERE id=? AND (ot & 32) != 0", (int(card_id),)).fetchone()
    if not row:
        raise ValueError("Card not found in the custom database")
    message_id = data.get("message_id")
    if message_id is not None and (not isinstance(message_id, str) or not re.fullmatch(r"[1-9][0-9]{16,20}", message_id)):
        raise ValueError("Invalid Discord message ID")
    matches = [root / folder / (card_id + ext) for folder in ("announcements/cards", "pics")
               for ext in (".png", ".jpg", ".jpeg", ".webp", ".PNG", ".JPG", ".JPEG", ".WEBP")]
    image = next((p for p in matches if p.is_file()), None)
    if message_id and (image is None or image.parent.name != "cards"):
        raise ValueError("An announcement edit requires a complete card image")
    if image is None and data.get("text_only") is not True:
        raise ValueError("Missing card image")
    if image is not None and image.stat().st_size > 10 * 1024 * 1024:
        raise ValueError("Oversized card image")
    payload = {"allowed_mentions": {"parse": []}}
    if len(text) <= 2000:
        payload["content"] = text
    else:
        payload["embeds"] = [{"description": text}]
    return card_id, row[0], image, payload, message_id

def multipart(image, payload):
    boundary = uuid.uuid4().hex
    def field(name, value, filename=None, content_type=None):
        header = f"--{boundary}\r\nContent-Disposition: form-data; name=\"{name}\""
        if filename:
            header += f'; filename="{filename}"'
        header += "\r\n"
        if content_type:
            header += f"Content-Type: {content_type}\r\n"
        return header.encode() + b"\r\n" + value + b"\r\n"
    data = field("payload_json", json.dumps(payload, ensure_ascii=False).encode(), content_type="application/json")
    data += field("files[0]", image.read_bytes(), image.name, mimetypes.guess_type(image)[0] or "application/octet-stream")
    data += f"--{boundary}--\r\n".encode()
    return data, f"multipart/form-data; boundary={boundary}"

class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None

def send(item, webhook):
    card_id, name, image, payload, message_id = item
    u = urllib.parse.urlsplit(webhook)
    if (u.scheme != "https" or u.netloc != "discord.com" or
        not re.fullmatch(r"/api(?:/v[0-9]+)?/webhooks/[0-9]+/[A-Za-z0-9_.-]+", u.path)):
        raise ValueError("Repository secret is not a valid Discord webhook URL")
    path = u.path + ("/messages/" + message_id if message_id else "")
    url = urllib.parse.urlunsplit((u.scheme, u.netloc, path, "" if message_id else "wait=true", ""))
    if message_id and image is not None:
        payload["attachments"] = [{"id": 0, "filename": image.name}]
    if image is None:
        data, content_type = json.dumps(payload, ensure_ascii=False).encode(), "application/json"
    else:
        data, content_type = multipart(image, payload)
    req = urllib.request.Request(url, data=data, headers={"Content-Type": content_type, "User-Agent": "Realm-of-Kings-card-updates/1.0"}, method="PATCH" if message_id else "POST")
    try:
        with urllib.request.build_opener(NoRedirect).open(req, timeout=30) as response:
            result = json.load(response)
        if not result.get("id"):
            raise RuntimeError("Discord did not confirm a message ID")
        if message_id and result["id"] != message_id:
            raise RuntimeError("Discord returned an unexpected message ID")
        if message_id:
            if not any(a.get("filename") == image.name for a in result.get("attachments", [])):
                raise RuntimeError("Discord edit did not confirm the replacement card image")
            print(f"Updated card {card_id}; Discord message ID {result['id']}")
        else:
            print(f"Announced card {card_id}; Discord message ID {result['id']}")
    except urllib.error.HTTPError as e:
        raise RuntimeError(f"Discord returned HTTP {e.code} for card {card_id}") from None
    except (urllib.error.URLError, TimeoutError):
        raise RuntimeError(f"Delivery uncertain for card {card_id}; check Discord before retrying") from None

def main():
    paths = changed_requests(os.environ["BEFORE"], os.environ["AFTER"])
    if not paths:
        print("No new announcement requests; nothing posted")
        return
    items = [read_request(p) for p in paths]  # validate all before sending anything
    webhook = os.environ.get("DISCORD_WEBHOOK", "").strip()
    if not webhook:
        raise ValueError("DISCORD_WEBHOOK repository secret is missing")
    for i, item in enumerate(items):
        if i:
            time.sleep(2)
        send(item, webhook)

if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        # Never print a URL, request or response body that could contain credentials.
        print(f"Announcement failed: {exc}" if isinstance(exc, (ValueError, RuntimeError)) else "Announcement failed; check configuration")
        sys.exit(1)








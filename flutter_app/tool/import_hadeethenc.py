"""Build assets/data/hadith/*.txt from the API of HadeethEnc.com.

Its terms allow storing the content for offline use in an app, unmodified and
with the source named: https://hadeethenc.com/en/api-docs

One file for each language: a JSON line with the ids and
topics, then a JSON line for
each hadith. The answers are kept in CACHE, so a stopped run can go on.

Usage:  python tool/import_hadeethenc.py CACHE [language ...]
"""
import concurrent.futures
import datetime
import html
import json
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

API = "https://hadeethenc.com/api/v1"
OUT = Path(__file__).resolve().parent.parent / "assets" / "data" / "hadith"
LANGUAGES = ["ar", "en", "ur", "id", "tr", "fr", "bn", "hi", "ms"]

# The site has no Malay names for its topics; the Indonesian ones are close.
TOPIC_NAMES = {"ms": "id"}


def get(path, cache):
    """The answer to one request, from [cache] if it is there."""
    if cache.exists():
        return json.loads(cache.read_text("utf-8"))
    for attempt in range(6):
        try:
            request = urllib.request.Request(
                f"{API}/{path}", headers={"User-Agent": "hadith-importer/1.0"})
            with urllib.request.urlopen(request, timeout=60) as reply:
                raw = reply.read().decode("utf-8")
            data = json.loads(raw)
            break
        except (OSError, ValueError) as error:
            if isinstance(error, urllib.error.HTTPError) and \
                    error.code in (403, 404):
                raise
            time.sleep(2 ** attempt)
    else:
        raise SystemExit(f"No answer to {path}")
    cache.parent.mkdir(parents=True, exist_ok=True)
    cache.write_text(raw, "utf-8")
    return data


def topics_of(lang, cache):
    return get(f"categories/list/?language={lang}", cache / lang / "topics.json")


def ids_of(lang, cache):
    ids, roots = set(), [t["id"] for t in topics_of(lang, cache)
                         if not t["parent_id"]]
    for root in roots:
        page, last = 1, 1
        while page <= last:
            data = get(f"hadeeths/list/?language={lang}&category_id={root}"
                       f"&page={page}&per_page=500",
                       cache / lang / f"list-{root}-{page}.json")
            ids.update(int(h["id"]) for h in data["data"])
            last = int(data["meta"]["last_page"])
            page += 1
    return sorted(ids)


def lines(items):
    """List entries without the line ends the site leaves on them."""
    return [clean(i) for i in items or [] if clean(i)]


def clean(text):
    """The text without outer spaces, and with &apos; and such as the
    characters they stand for."""
    return html.unescape(text or "").strip()


def build(lang, cache):
    ids = ids_of(lang, cache)
    parts = [ids[i:i + 50] for i in range(0, len(ids), 50)]
    with concurrent.futures.ThreadPoolExecutor(3) as pool:
        answers = pool.map(
            lambda part: get(f"hadeeths/multiple/?language={lang}&ids="
                             + ",".join(map(str, part)),
                             cache / lang / f"part-{part[0]}.json"), parts)
        hadiths = [h for answer in answers for h in answer]
    missing = set(ids) - {int(h["id"]) for h in hadiths}
    if missing:
        print(f"{lang}: not delivered: {sorted(missing)}")
    topics = {t["id"]: t for t in topics_of(lang, cache)}
    names = {t["id"]: t["title"].strip()
             for t in topics_of(TOPIC_NAMES.get(lang, lang), cache)}

    def path(topic):
        """The topic and those above it, down to the third level."""
        up = []
        while topic:
            up.append(topic)
            topic = topics[topic]["parent_id"] if topic in topics else None
        return up[-3:]

    rows, within = [], {}
    for hadith in hadiths:
        for topic in {t for c in hadith["categories"] for t in path(c)
                      if t in topics}:
            within.setdefault(topic, []).append(len(rows))
        rows.append([
            int(hadith["id"]), clean(hadith["title"]),
            clean(hadith["hadeeth"]), clean(hadith["attribution"]),
            clean(hadith["grade"]), clean(hadith["explanation"]),
            lines(hadith["hints"]),
            # Hard words, which only the Arabic explains.
            [[clean(w["word"]), clean(w["meaning"])]
             for w in hadith.get("words_meanings") or []
             if w["word"] and w["meaning"]],
        ])
    header = {
        "date": datetime.date.today().isoformat(),
        "ids": [row[0] for row in rows],
        "topics": [[int(t), int(topics[t]["parent_id"] or 0),
                    names.get(t, topics[t]["title"].strip()), within[t]]
                   for t in topics if t in within],
    }
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / f"{lang}.txt").write_text("\n".join(
        json.dumps(x, ensure_ascii=False, separators=(",", ":"))
        for x in [header, *rows]) + "\n", "utf-8")
    empty = {name: sum(not row[i] for row in rows) for i, name in
             enumerate(["id", "title", "text", "attribution", "grade",
                        "explanation", "lessons", "words"])}
    print(f"{lang}: {len(rows)} hadiths, {len(header['topics'])} topics, "
          f"empty: { {k: v for k, v in empty.items() if v} }", flush=True)


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    for code in sys.argv[2:] or LANGUAGES:
        build(code, Path(sys.argv[1]))

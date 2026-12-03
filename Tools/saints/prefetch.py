"""Step 2a: download (into the cache) the pages step 2 will read, one site at
a time, so several sites can be fetched side by side while each one is
asked politely, one request at a time.

Run: python3 -I Tools/saints/prefetch.py ce|co|csi|refs|va
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import fetch, load, norm, reputable_title
import candidates


def urls(site):
    if site == "ce":
        return [(u, "na") for u in load("ce_index.json")]
    if site == "co":
        return [(f"https://www.catholic.org/saints/saint.php?saint_id={i}", "co") for i in load("co_index.json")]
    if site == "csi":
        return [(u, "csi") for u in candidates.csi_pages_to_read()]
    if site == "refs":
        return [(u, "refs") for u in candidates.reputable_reference_urls()]
    if site == "va":
        out = []
        for x in load("va_listed.json"):
            out += [(b, "va") for b in x["bios"]]
        for h in load("va_homilies.json"):
            out.append((h["url"], "va"))
            out.append((h["url"].replace("/en/", "/it/"), "va"))
        return out
    raise SystemExit("unknown site " + site)


if __name__ == "__main__":
    todo = list(dict.fromkeys(urls(sys.argv[1])))
    for i, (u, d) in enumerate(todo):
        fetch(u, d)
        if i % 200 == 0:
            print(sys.argv[1], i, "/", len(todo), flush=True)
    print(sys.argv[1], "done", len(todo))

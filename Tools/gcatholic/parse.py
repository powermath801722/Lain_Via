"""Parse GCatholic.org yearly calendar pages into (date, rank, color, title, key) entries."""
import re, html

RANKS = {"Solemnity": "solemnity", "Feast": "feast", "Memorial": "memorial", "Optional Memorial": "optionalMemorial"}
COLORS = {"feastw": "white", "feastr": "red", "feastg": "green", "feastv": "violet", "feastp": "violet",
          "feastk": "rose", "feasto": "rose", "feastb": "black", "feasty": "gold"}

def text(fragment):
    t = re.sub(r"<[^>]+>", "", fragment)
    t = html.unescape(t)
    return re.sub(r"\s+", " ", t).strip()

def parse(path):
    s = open(path, encoding="utf-8", errors="ignore").read()
    entries = []
    current = None
    for row in re.finditer(r"<tr(?: id=\"(\d{4})\")?[^>]*>(.*?)</tr>", s, re.S):
        if row.group(1):
            current = row.group(1)
        if not current:
            continue
        body = row.group(2)
        rank_m = re.search(r'title="(Solemnity|Feast|Memorial|Optional Memorial)"', body)
        p = re.search(r'<p class="indent">(.*?)</p>', body, re.S)
        if not rank_m or not p:
            continue
        inner = p.group(1)
        color_m = re.search(r'<span class="(feast[a-z])"></span>', inner)
        anchors = re.findall(r'href="[^"]*?#([^"]+)"', inner)
        saint_pages = re.findall(r'href="(?:\.\./)+(saints/[^"]+)"', inner)
        title = text(inner)
        entries.append({
            "mmdd": current, "rank": RANKS[rank_m.group(1)],
            "color": COLORS.get(color_m.group(1), "white") if color_m else "white",
            "title": title, "key": anchors[0] if anchors else title.lower(),
            "starred": "*" in text(body[:rank_m.end()+20]),
            "page": saint_pages[0] if saint_pages else None,
        })
    return entries

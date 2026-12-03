"""Step 1: gather the lists.

  - Wikipedia's "List of Catholic saints" (wikitext, through the MediaWiki
    API) — used only as a list of names and as a pointer to its references.
    Every reference in a row, and every external link on the saint's own
    article, is kept so step 2 can follow it to the source it cites.
  - Catholic Online's A–Z list (catholic.org/saints/new_bio.php).
  - CatholicSaints.Info's A–Z index (catholicsaints.info/saints--a … --z).
  - The Catholic Encyclopedia's article index (newadvent.org/cathen/a.htm …),
    keeping the articles whose title names a saint or saints.
  - vatican.va: the Office of Liturgical Celebrations' list of canonizations
    (1982–2010, with each saint's dates) and the canonization homilies in
    each pope's homily index (1958 on).

Writes JSON to /tmp/saints_work. Run: python3 -I Tools/saints/gather.py
"""
import re, sys, os, html, json, urllib.parse
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import fetch, save, text_of, norm, MONTHS

API = "https://en.wikipedia.org/w/api.php"


# MARK: Wikipedia list

def clean_cell(s):
    s = re.sub(r"<ref[^>/]*/>", "", s)
    s = re.sub(r"<ref[^>]*>.*?</ref>", "", s, flags=re.S)
    s = re.sub(r"\{\{anchor\|[^}]*\}\}", "", s, flags=re.I)
    for _ in range(3):
        s = re.sub(r"\{\{(?:sort|sortname)\|[^|{}]*\|([^{}]*?)\}\}", r"\1", s, flags=re.I)
        s = re.sub(r"\{\{(?:circa|c\.)\|([^{}|]*)[^{}]*\}\}", r"c. \1", s, flags=re.I)
        s = re.sub(r"\{\{(?:floruit|fl\.)\|([^{}|]*)[^{}]*\}\}", r"fl. \1", s, flags=re.I)
    s = re.sub(r"\{\{[^{}]*\}\}", "", s)
    s = re.sub(r"\[\[(?:[^|\]]*\|)?([^\]]*)\]\]", r"\1", s)
    s = re.sub(r"'{2,}", "", s)
    s = re.sub(r"<[^>]+>", "", s)
    return html.unescape(re.sub(r"\s+", " ", s)).strip()


URL = re.compile(r"https?://[^\s|\]}<>\"]+")


def ref_urls(ref_body):
    """URLs a reference cites, leaving out archive copies (their originals
    are kept) and Wikipedia's own pages."""
    out = []
    for u in URL.findall(ref_body):
        u = u.rstrip(".,;)'")
        if "web.archive.org" in u or "wikipedia.org" in u or "wikimedia.org" in u or "wikidata.org" in u:
            continue
        out.append(u)
    return out


def parse_list(wikitext):
    named = {}
    for m in re.finditer(r'<ref\s+name\s*=\s*"?([^">/]+?)"?\s*>(.*?)</ref>', wikitext, flags=re.S):
        named[m.group(1).strip()] = m.group(2)
    rows = []
    # Only the main table and the short sections after it are lists of saints.
    for section_title, body in re.findall(r"==\s*([^=]+?)\s*==\n(.*?)(?=\n==[^=]|\Z)", wikitext, flags=re.S):
        if section_title in ("See also", "References", "External links"):
            continue
        for chunk in body.split("\n|-")[1:]:
            lines = [l for l in chunk.strip().split("\n") if l.startswith("|") and not l.startswith("|}")]
            cells = []
            for l in lines:
                cells.extend(c for c in l[1:].split("||"))
            if not cells:
                continue
            raw_name = cells[0]
            link = re.search(r"\[\[([^|\]]+)(?:\|([^\]]+))?\]\]", raw_name)
            if not link:
                continue
            article = link.group(1).strip()
            name = clean_cell(raw_name) or (link.group(2) or article)
            row_raw = "\n".join(cells)
            urls = []
            for body_ in re.findall(r"<ref[^>/]*>(.*?)</ref>", row_raw, flags=re.S):
                urls += ref_urls(body_)
            for ref_name in re.findall(r'<ref\s+name\s*=\s*"?([^">/]+?)"?\s*/>', row_raw):
                urls += ref_urls(named.get(ref_name.strip(), ""))
            get = lambda i: clean_cell(cells[i]) if len(cells) > i else ""
            rows.append({
                "section": section_title, "name": name, "article": article,
                "born": get(1), "died": get(2), "canonized": get(3), "notes": get(4),
                "refs": list(dict.fromkeys(urls)),
            })
        # The short sections after the table are bulleted lists of names.
        if section_title in ("Archangels", "Old Testament", "Martyrs"):
            for line in body.split("\n"):
                m = re.match(r"\*\s*\[\[([^|\]]+)(?:\|([^\]]+))?\]\](.*)", line)
                if not m:
                    continue
                rest = clean_cell(m.group(3))
                rows.append({"section": section_title, "name": (m.group(2) or m.group(1)).strip(),
                             "article": m.group(1).strip(), "born": "", "died": "", "canonized": "",
                             "notes": rest.strip(" -—()"), "refs": []})
    return rows


def wiki_extlinks(titles):
    """External links on each article (following redirects), 50 at a time."""
    out = {}
    titles = sorted(set(titles))
    for i in range(0, len(titles), 50):
        batch = titles[i:i + 50]
        cont = {}
        while True:
            params = {"action": "query", "format": "json", "prop": "extlinks", "ellimit": "max",
                      "redirects": "1", "titles": "|".join(batch), **cont}
            url = API + "?" + urllib.parse.urlencode(params)
            page = fetch(url, "wiki")
            if not page:
                break
            data = json.loads(page)
            q = data.get("query", {})
            back = {}
            for n in q.get("normalized", []):
                back[n["to"]] = n["from"]
            for r in q.get("redirects", []):
                back[r["to"]] = back.get(r["from"], r["from"])
            for p in q.get("pages", {}).values():
                t = back.get(p.get("title"), p.get("title"))
                links = [l.get("*", "") for l in p.get("extlinks", [])]
                out.setdefault(t, []).extend(links)
            if "continue" in data:
                cont = {k: v for k, v in data["continue"].items()}
            else:
                break
    return {t: [u for u in dict.fromkeys(v) if u.startswith("http")] for t, v in out.items()}


# MARK: Catholic Online

def catholic_online():
    page = fetch("https://www.catholic.org/saints/new_bio.php", "co")
    out = {}
    for sid, name in re.findall(r'saint_id=(\d+)"\s+title="Learn more about ([^"]+)"', page):
        out[sid] = html.unescape(name).strip()
    return out


def catholic_online_feasts():
    """Each saint's feast day from Catholic Online's month-by-month lists."""
    out = {}
    for i, mon in enumerate("jan feb mar apr may jun jul aug sep oct nov dec".split(), start=1):
        page = fetch(f"https://www.catholic.org/saints/f_day/{mon}.php", "co")
        for block in re.split(r'<a name="\d{4}-\d{2}-', page)[1:]:
            m = re.match(r'(\d{2})"', block)
            if not m:
                continue
            day = int(m.group(1))
            for sid in re.findall(r"saint_id=(\d+)", block):
                out.setdefault(sid, []).append(f"{i}/{day}")
    return out


# MARK: CatholicSaints.Info

def catholicsaints_info():
    out = []
    for letter in "abcdefghijklmnopqrstuvwxyz":
        page = fetch(f"https://catholicsaints.info/saints--{letter}", "csi")
        for url, name, rest in re.findall(
                r'<li><a href="(https://catholicsaints\.info/(?:saint|saints|blessed|venerable|pope|servant)[^"]*)"[^>]*>([^<]+)</a>(.*?)</li>', page):
            date = None
            m = re.search(r"<em>\s*(\d{1,2})\s+([A-Za-z]{3,})", rest)
            if m and m.group(2).lower()[:3] in MONTHS:
                date = f"{MONTHS[m.group(2).lower()[:3]]}/{int(m.group(1))}"
            out.append({"url": url.rstrip("/") + "/", "name": html.unescape(name).strip(), "date": date})
    return out


# MARK: Catholic Encyclopedia

SAINTLY = re.compile(r"\b(Saint|Saints|Blessed|Pope Saint)\b")


def catholic_encyclopedia():
    out, pages = {}, []
    for letter in "abcdefghijklmnopqrstuvwxyz":
        url = f"https://www.newadvent.org/cathen/{letter}.htm"
        page = fetch(url, "na")
        pages.append(page)
        for sub in sorted(set(re.findall(r'href="\.\./cathen/([a-z]-[a-z]+\.htm)"', page))):
            pages.append(fetch("https://www.newadvent.org/cathen/" + sub, "na"))
    for page in pages:
        for path, title in re.findall(r'<a href="\.\./cathen/(\d+[a-z]?\.htm)">([^<]+)</a>', page):
            title = html.unescape(title).strip()
            if SAINTLY.search(title):
                out["https://www.newadvent.org/cathen/" + path] = title
    return out


# MARK: vatican.va

POPES = [  # (slug on vatican.va, name, first year, last year)
    ("john-xxiii", "Pope John XXIII", 1958, 1963),
    ("paul-vi", "Pope Paul VI", 1963, 1978),
    ("john-paul-ii", "Pope John Paul II", 1978, 2005),
    ("benedict-xvi", "Pope Benedict XVI", 2005, 2013),
    ("francesco", "Pope Francis", 2013, 2025),
    ("leo-xiv", "Pope Leo XIV", 2025, 2026),
]
IT_MONTHS = {m: i + 1 for i, m in enumerate(
    "gennaio febbraio marzo aprile maggio giugno luglio agosto settembre ottobre novembre dicembre".split())}


def vatican_canonizations():
    """The 1982–2010 list (one row per saint) and the canonization homilies."""
    base = "https://www.vatican.va/news_services/liturgy/saints/"
    page = fetch(base + "index_saints_en.html", "va")
    listed = []
    for block in re.split(r'<a name="', page)[1:]:
        m = re.match(r'(\d{1,2}) (\w+) (\d{4})', block)
        if not m or m.group(2) not in IT_MONTHS:
            continue
        date = f"{m.group(3)}-{IT_MONTHS[m.group(2)]:02d}-{int(m.group(1)):02d}"
        for name, life, rest in re.findall(r"<b><i>([^<]+)</i>\s*(?:\(([^)]*)\))?\s*</b>(.*?)(?=<b><i>|$)", block, flags=re.S):
            name = html.unescape(name).replace("\xa0", " ").strip()
            bios = [base + h for h in re.findall(r'href="(ns_lit_doc_[^"]+_(?:en|it|fr|sp|es|po|pl|ge|de)\.html)"', rest)]
            listed.append({"name": name.rstrip(","), "life": life.strip(),
                           "date": date, "bios": bios, "index": base + "index_saints_en.html"})
    homilies = []
    for slug, pope, y0, y1 in POPES:
        for year in range(y0, y1 + 1):
            for lang in ("en", "it"):
                idx = fetch(f"https://www.vatican.va/content/{slug}/{lang}/homilies/{year}.index.html", "va")
                found = re.findall(r'<a href="(/content/[^"]+/%s/homilies/[^"]+\.html)"[^>]*>([^<]*)' % lang, idx)
                for h, t in found:
                    t = re.sub(r"\s+", " ", html.unescape(t)).strip()
                    m = re.search(r"[/_](\d{4})(\d{2})(\d{2})[-_]", h)
                    if not m or not re.search(r"canoni[sz]", h + " " + t, re.I) or len(t) < 6:
                        continue
                    if any(x["url"] == "https://www.vatican.va" + h for x in homilies):
                        continue
                    homilies.append({"pope": pope, "url": "https://www.vatican.va" + h, "title": t,
                                     "date": f"{m.group(1)}-{m.group(2)}-{m.group(3)}", "lang": lang})
    return listed, homilies


if __name__ == "__main__":
    wt = fetch(API + "?action=parse&page=List_of_Catholic_saints&prop=wikitext&format=json&formatversion=2", "wiki")
    wikitext = json.loads(wt)["parse"]["wikitext"]
    rows = parse_list(wikitext)
    save("wiki_rows.json", rows)
    print("wikipedia rows", len(rows))
    links = wiki_extlinks([r["article"] for r in rows])
    save("wiki_extlinks.json", links)
    print("articles with external links", len(links))
    co = catholic_online()
    save("co_index.json", co)
    co_feasts = catholic_online_feasts()
    save("co_feasts.json", co_feasts)
    print("catholic online feast days", len(co_feasts))
    print("catholic online", len(co))
    csi = catholicsaints_info()
    save("csi_index.json", csi)
    print("catholicsaints.info index entries", len(csi), "pages", len({e["url"] for e in csi}))
    ce = catholic_encyclopedia()
    save("ce_index.json", ce)
    print("catholic encyclopedia saint articles", len(ce))
    listed, homilies = vatican_canonizations()
    save("va_listed.json", listed)
    save("va_homilies.json", homilies)
    print("vatican.va canonization list", len(listed), "homilies", len(homilies))

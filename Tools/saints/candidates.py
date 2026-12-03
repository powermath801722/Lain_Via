"""The names step 2 looks for, gathered from the lists in step 1."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import load, norm, reputable_title
import re


def name_keys(name):
    """Normalized forms a name may be listed under: 'Abbo of Fleury',
    'Abbo'; 'Kolbe, Maximilian' -> 'maximilian kolbe'."""
    keys = set()
    n = norm(name)
    if n:
        keys.add(n)
    if "," in name:  # "Azevedo, Ignatius de" -> "ignatius de azevedo"
        a, b = name.split(",", 1)
        keys.add(norm(b + " " + a))
    return {k for k in keys if len(k) >= 3}


def wiki_rows():
    return load("wiki_rows.json")


def co_saints():
    """Catholic Online's saints (not its blesseds or popes without 'St.')."""
    return {sid: n for sid, n in load("co_index.json").items() if re.match(r"(St|Sts|Saint|Saints|Pope St)\.?\s", n)}


def candidate_keys():
    keys = set()
    for r in wiki_rows():
        keys |= name_keys(r["name"])
    for n in co_saints().values():
        keys |= name_keys(n)
    return keys


def csi_pages_to_read():
    keys = candidate_keys()
    out = []
    for e in load("csi_index.json"):
        if not re.search(r"/(saint|saints|pope-saint)-", e["url"]):
            continue
        if name_keys(e["name"]) & keys:
            out.append(e["url"])
    return list(dict.fromkeys(out))


def reputable_reference_urls():
    ext = load("wiki_extlinks.json")
    out = []
    for r in wiki_rows():
        for u in r["refs"] + ext.get(r["article"], []):
            if reputable_title(u):
                out.append(u)
    return list(dict.fromkeys(out))

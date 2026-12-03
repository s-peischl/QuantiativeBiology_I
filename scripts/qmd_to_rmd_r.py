#!/usr/bin/env python3
"""Make notebook.Rmd and notebook.R from a student notebook.qmd.

Usage (from the week folder):
    python3 ../../scripts/qmd_to_rmd_r.py "Woche 13" "Farbe und Form" "Kurzbeschreibung fuer die R-Datei"

Handles: callouts (-> blockquote in Rmd, '# Titel' in R), chunk options
fig-height / fig-width / eval: false, collapsed callouts, links and images.
"""
import re
import sys

woche, untertitel, kurz = sys.argv[1:4]
src = open("notebook.qmd", encoding="utf-8").read()
body = src.split("---", 2)[2].lstrip("\n")
author = re.search(r'^author: "(.*)"', src, re.M).group(1)

ASCII = {"ä": "ae", "ö": "oe", "ü": "ue", "Ä": "Ae", "Ö": "Oe", "Ü": "Ue", "→": "->",
         "«": '"', "»": '"', "…": "...", "·": "-", "—": "-", "–": "-", "°C": "Grad C", "°": " Grad"}


def ascii(s):
    for k, v in ASCII.items():
        s = s.replace(k, v)
    return s


def chunk_opts(lines):
    opts, code = {}, []
    for l in lines:
        m = re.match(r"#\| *([\w-]+): *(.*)", l)
        if m:
            opts[m.group(1)] = m.group(2).strip()
        else:
            code.append(l)
    return opts, code


def rmd_header(opts):
    parts = []
    if "fig-height" in opts:
        parts.append("fig.height=" + opts["fig-height"])
    if "fig-width" in opts:
        parts.append("fig.width=" + opts["fig-width"])
    if opts.get("eval") == "false":
        parts.append("eval=FALSE")
    return "```{r" + (", " + ", ".join(parts) if parts else "") + "}"


rmd, r = [], []
lines = body.split("\n")
i, quote = 0, False
while i < len(lines):
    l = lines[i]
    if l.startswith("```{r}"):
        j = i + 1
        while not lines[j].startswith("```"):
            j += 1
        opts, code = chunk_opts(lines[i + 1:j])
        pre = "> " if quote else ""
        rmd += [pre + rmd_header(opts)] + [pre + c for c in code] + [pre + "```"]
        if opts.get("eval") == "false":
            r += ["# " + c if c else "#" for c in code]
        else:
            r += code
        r.append("")
        i = j + 1
        continue
    if l.startswith("```"):          # plain code block (e.g. ```r): keep in Rmd, comment in R
        j = i + 1
        while not lines[j].startswith("```"):
            j += 1
        pre = "> " if quote else ""
        rmd += [pre + x for x in lines[i:j + 1]]
        r += ["# " + x for x in lines[i + 1:j]]
        i = j + 1
        continue
    m = re.match(r"::: *\{\.callout-\w+.*\}", l)
    if m:
        quote = True
        title = lines[i + 1][3:] if lines[i + 1].startswith("## ") else ""
        rmd.append("> **" + title + "**")
        rmd.append(">")
        r.append("# " + ascii(title.replace("`", "")))
        r.append("#")
        i += 2 if title else 1
        continue
    if l.strip() == ":::":
        quote = False
        i += 1
        continue
    if l.startswith("Andere Formate:"):
        rmd.append("Falls Quarto fehlt: dieses `.Rmd` in RStudio öffnen und **Knit** drücken. "
                   "Noch einfacher: die reine R-Datei [`notebook.R`](notebook.R).")
        i += 1
        continue
    # Rmd text
    rmd.append(("> " + l if l else ">") if quote else l)
    # R text
    t = re.sub(r"!\[(.*?)\]\((.*?)\)(\{.*?\})?", r"Abbildung (\2): \1", l)
    t = re.sub(r"\[(.*?)\]\((.*?)\)", r"\1 (\2)", t)
    t = t.replace("**", "").replace("`", "").replace("*", "")
    if l.startswith("# "):
        r += ["#", "# " + "=" * 75, "# " + ascii(t[2:]), "# " + "=" * 75, "#"]
    elif l.startswith("## "):
        r += ["#", "# --- " + ascii(t[3:]) + " ---", "#"]
    elif l.startswith("---"):
        r.append("#")
    else:
        r.append("# " + ascii(t) if t else "#")
    i += 1

head = f'''---
title: "{woche} — Notebook (R Markdown)"
subtitle: "{untertitel}"
author: "{author}"
output:
  html_document:
    toc: true
    toc_depth: 2
    theme: flatly
---

```{{r setup, include=FALSE}}
knitr::opts_chunk$set(echo = TRUE, warning = FALSE, message = FALSE,
                      fig.height = 4.6, fig.width = 7.5)
```

<style>
table {{ width: auto !important; margin: 1em auto; border-collapse: collapse; }}
th, td {{ padding: 0.4em 1.2em !important; border: 1px solid #ccc; }}
blockquote {{ font-size: 1em; border-left: 4px solid #2c7fb8; background: #f2f8fc; padding: 0.6em 1em; }}
</style>

'''
open("notebook.Rmd", "w", encoding="utf-8").write(head + "\n".join(rmd).rstrip() + "\n")

rhead = [f"# {woche} - Notebook (nur R)", f"# {ascii(untertitel)}: {ascii(kurz)}",
         f"# In RStudio: Working Directory = Ordner dieser Datei, dann Zeile fuer Zeile ausfuehren.",
         "# Quarto: notebook.qmd. Knit ohne Quarto: notebook.Rmd.", ""]
out = "\n".join(rhead + r)
out = re.sub(r"(#\n){2,}", "#\n", out)
open("notebook.R", "w", encoding="utf-8").write(out.rstrip() + "\n")
print("ok")

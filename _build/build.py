#!/usr/bin/env python3
"""Build the Letters from Leo link-in-bio page from ig.json (Instagram grid order, newest first).
Each ig.json entry: code, kind ('p' or 'reel'), alt (caption), url (essay), title (essay title or None).
Thumbnails live in ig/<code>.jpg."""
import json, html, os
HERE = os.path.dirname(os.path.abspath(__file__))

ig = json.load(open(os.path.join(HERE,'ig.json')))

NAVY = '#1B3A5C'
NAVY_DEEP = '#142D48'
ACCENT = '#4A90D9'
MUTED = '#8FB0DA'
CREAM = '#FCFBF7'

reel_icon = ('<svg class="ic" viewBox="0 0 24 24" aria-hidden="true"><path fill="#fff" d="M4 3h16a1 1 0 0 1 1 1v16a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1zm6 6.2v5.6a.5.5 0 0 0 .76.43l4.66-2.8a.5.5 0 0 0 0-.86l-4.66-2.8A.5.5 0 0 0 10 9.2z"/></svg>')

tiles = []
for o in ig:
    label = o.get('title') or o['alt'].split('\n')[0]
    tiles.append(
        f'<a class="t" href="{html.escape(o["url"])}" aria-label="{html.escape(label)}">'
        f'<img src="{o["code"]}.jpg" alt="" loading="lazy" decoding="async">'
        + (reel_icon if o['kind'] == 'reel' else '')
        + '</a>')

page = f'''<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<title>Letters from Leo — Read the Latest</title>
<meta name="description" content="Tap any post from our Instagram to read the full story on Letters from Leo.">
<meta name="theme-color" content="{NAVY}">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Playfair+Display:ital,wght@0,400;0,700;1,400&family=Source+Serif+4:opsz,wght@8..60,400;8..60,600&display=swap" rel="stylesheet">
<style>
:root{{--navy:{NAVY};--deep:{NAVY_DEEP};--accent:{ACCENT};--muted:{MUTED};--cream:{CREAM}}}
*{{box-sizing:border-box}}
html,body{{margin:0;background:var(--navy);color:var(--cream);font-family:'Source Serif 4',Georgia,serif;-webkit-font-smoothing:antialiased}}
.wrap{{max-width:620px;margin:0 auto;padding:max(28px,env(safe-area-inset-top)) 0 40px}}
header{{text-align:center;padding:10px 22px 22px}}
.wm{{display:block;width:min(78%,420px);height:auto;margin:6px auto 0}}
.tag{{margin:16px 0 0;font-size:12.5px;letter-spacing:.22em;text-transform:uppercase;color:var(--muted)}}
.blurb{{margin:18px auto 0;max-width:30em;font-size:16px;line-height:1.5;color:#dbe5f1}}
.btns{{display:flex;gap:10px;justify-content:center;margin:22px 0 0;flex-wrap:wrap}}
.btn{{display:inline-block;min-width:150px;padding:12px 20px;border-radius:999px;font-weight:600;font-size:15px;text-decoration:none;text-align:center}}
.btn.p{{background:var(--cream);color:var(--navy)}}
.btn.s{{border:1.5px solid rgba(252,251,247,.55);color:var(--cream)}}
.hint{{display:flex;align-items:center;gap:12px;margin:30px 16px 12px;font-size:12px;letter-spacing:.18em;text-transform:uppercase;color:var(--muted)}}
.hint:before,.hint:after{{content:"";flex:1;height:1px;background:rgba(143,176,218,.35)}}
.grid{{display:grid;grid-template-columns:repeat(3,1fr);gap:3px;background:var(--deep)}}
.t{{position:relative;display:block;aspect-ratio:3/4;overflow:hidden;background:var(--deep)}}
.t img{{width:100%;height:100%;object-fit:cover;display:block;transition:transform .25s,opacity .25s}}
.t:hover img{{transform:scale(1.03);opacity:.9}}
.t:focus-visible{{outline:3px solid var(--accent);outline-offset:-3px}}
.ic{{position:absolute;top:7px;right:7px;width:20px;height:20px;filter:drop-shadow(0 1px 2px rgba(0,0,0,.6))}}
footer{{text-align:center;margin:28px 22px 0;font-size:14px;color:var(--muted)}}
footer a{{color:var(--cream);text-decoration:none;border-bottom:1px solid var(--accent)}}
</style></head><body><div class="wrap">
<header>
<img class="wm" src="lfl_wordmark_white.png" alt="Letters from Leo" width="1079" height="151">
<p class="tag">The American Pope &amp; US Politics</p>
<p class="blurb">The top-read newsletter in the U.S. covering Pope Leo XIV and American politics.</p>
<div class="btns"><a class="btn p" href="https://www.thelettersfromleo.com/subscribe">Subscribe free</a><a class="btn s" href="https://www.thelettersfromleo.com/">Read the latest</a></div>
</header>
<div class="hint">Tap a post to read the story</div>
<main class="grid">
{chr(10).join(tiles)}
</main>
<footer><a href="https://www.thelettersfromleo.com/archive">Browse every essay</a></footer>
</div></body></html>
'''
open(os.path.join(HERE,'..','index.html'), 'w').write(page)
print('built', len(tiles), 'tiles')

# Link page update steps

1. Open https://www.instagram.com/thelettersfromleo/ and compare the grid (newest first) with `_build/ig.json`.
2. For each new post: save a 480px-wide JPEG thumbnail as `<shortcode>.jpg` in the repo root, and add an entry at the top of `ig.json`:
   `{"code": "<shortcode>", "kind": "p" or "reel", "alt": "<first line of caption>", "url": "<matching thelettersfromleo.com essay URL>", "title": "<essay title>"}`
   Match each post to the essay it promotes (caption topic vs. recent Substack posts).
3. Run `python3 _build/build.py` (rewrites `index.html` in the root), commit, push to `main`.
4. Confirm https://links.thelettersfromleo.com shows the new tile.

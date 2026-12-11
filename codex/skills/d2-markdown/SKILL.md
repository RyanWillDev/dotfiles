---
name: d2-markdown
description: Write D2 diagrams in markdown and render them to interactive inline SVG for peek.nvim, with pan/zoom, clickable nodes and instant tooltips. Use when a markdown doc needs a diagram whose nodes link somewhere (PR diff lines, source) or carry hover notes, or when asked to render ```d2 fences.
---

# D2 in markdown

Mermaid stays the default for diagrams in markdown, because it renders everywhere with no build step.
Reach for D2 when the diagram is a **map**: nodes that link to code and carry tooltips, worth exploring by pan and zoom.
peek.nvim renders only Mermaid, so D2 fences are rendered ahead of time into a sibling file that peek previews.

## Steps

1. **Check `d2` is installed** (`d2 --version`).
   If it is missing, run `brew install d2` with any required command approval.
   If installation is unavailable, report the missing dependency.
2. **Write the source** as ordinary markdown with ```` ```d2 ```` fences, following the conventions below.
   Name it `<NAME>.d2.md` when a Mermaid version of the same doc also exists, otherwise `<NAME>.md`.
3. **Render** it:
   ```
   <skill-directory>/scripts/render-d2md SOURCE.md [OUTPUT.md]
   ```
   Resolve `<skill-directory>` from this skill's location.
   OUTPUT defaults to `SOURCE.rendered.md`.
   A D2 syntax error stops the script and prints the failing fence's source; fix the source and rerun.
4. **Hand off**: tell Ryan to open the rendered file in peek.
   It carries a "generated, edit the source" banner, so every later change goes to the source followed by a rerender.

Done when the script's `N diagram(s) -> OUTPUT` count equals the number of d2 fences in the source.

The rendered file is large (about 50 KB per diagram of inline SVG).
Check it with `grep` or `wc` rather than reading it whole.

## Authoring conventions

- **URL prefixes in `vars`**, so each node's link stays short: `link: ${pr}${ev}R138`.
- **GitHub PR diff links** use `https://github.com/<org>/<repo>/pull/<n>/files#diff-<sha>R<line>`,
  where `<sha>` is `printf %s <repo-relative path> | shasum -a 256`, and `R` is a line on the new side (`L` the old).
  These links go stale whenever the PR head moves, so note the head SHA the line numbers came from.
- **Status classes** for review maps, declared once under `classes` and applied with `class:`:
  `new` (green `#dff5e1`/`#2e7d32`), `changed` (amber `#fff3cd`/`#b8860b`), `same` (grey `#eeeeee`/`#888888`).
- **Tooltips** are plain text and one sentence long; D2 draws an ⓘ icon on each node that has one.
- **Containers** group functions by module; `direction: down` suits call maps, `direction: right` suits decision flows.
- **`shape: sequence_diagram`** handles call sequences, with named groups (`lock timeout: { ... }`) for alternative branches.

## How the rendered page works

The script's docstring is the reference for viewer behaviour (controls, browser support) and peek's constraints.
Read it before changing the script.
The constraints that shape any change:

- peek runs no inserted `<script>`, but inline `on*` attributes do run, so the viewer lives in an `<img onerror>` handler.
- markdown-it ends a raw HTML block at the first blank line, so the output must contain none.
- Tooltips trigger on the ⓘ icon only; on the whole node they covered neighbouring nodes and blocked their links.

Verify a script change in headless Chrome (screenshot, plus simulated wheel and drag) before asking Ryan to check it in peek.

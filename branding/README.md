# Bitcoin Vibe — Brand Assets

Brand assets for **Bitcoin Vibe Node**, a downstream fork of **Bitcoin Knots**.
Everything here is rendered **locally** from hand-authored SVG (plain text) via
`rsvg-convert`. No image-generation model was used to produce the final assets
(see "Image-model status" below).

## Files

| File | What it is | Size |
| --- | --- | --- |
| `logo.svg` | Horizontal lockup: app mark + "Bitcoin Vibe" wordmark (SVG `<text>`) | 1120 × 340 |
| `logo-icon.svg` | Square app mark | 512 × 512 |
| `logo-icon-mono.svg` | Single-colour app mark (`currentColor`, B knocked out) | 512 × 512 |
| `preview.png` | Raster of `logo.svg` (white background) | 1120 × 340 |
| `preview-512.png` | Raster of `logo-icon.svg` (white background) | 512 × 512 |
| `preview-mono-512.png` | Raster of `logo-icon-mono.svg` (white background) | 512 × 512 |
| `avatar.svg` / `avatar-512.png` | **Org avatar** — full-bleed square (no rounded corners, so GitHub's circular crop is clean) | 512 × 512 |
| `social-preview.svg` / `social-preview-1280x640.png` | **Repo social preview** — icon tile + wordmark on white | 1280 × 640 |
| `concept-1.svg` / `concept-1.png` | Concept 1 — **Signal B** | 512 × 512 |
| `concept-2.svg` / `concept-2.png` | Concept 2 — **Node B** | 512 × 512 |
| `concept-3.svg` / `concept-3.png` | Concept 3 — **Vibe Wave B** | 512 × 512 |

## The mark

The mark is a rounded-square ("squircle") tile containing an **upright**
Bitcoin-style **₿** in white, wrapped in concentric rings. It deliberately
reads as *Bitcoin-family* (orange + the B with its two vertical strokes) while
staying distinct from the well-known Bitcoin logo:

- **Container:** rounded-square tile, not a flat circle.
- **Orientation:** upright, not tilted ~14° like the Bitcoin mark.
- **Rings:** concentric "signal" arcs suggest a *node* broadcasting / a *vibe*
  radiating outward — the "Vibe Node" idea.

## The three concepts

1. **Signal B** — white ₿ on an orange tile with three accent rings. Calm,
   badge-like, closest to a drop-in app icon. *(Chosen direction.)*
2. **Node B** — the same ₿ on an orange tile over a faint teal node graph
   (four corner nodes linked to a centre hub). Reads "network / peer node".
3. **Vibe Wave B** — white ₿ lifted slightly with a teal equaliser waveform
   along the bottom. Reads "audio / energy / vibe"; the busiest of the three.

### Chosen direction

**Concept 1 — "Signal B"** (`logo-icon.svg`, `logo.svg`). It is the most
legible at small sizes (the tile + white ₿ survive down to 16 px, where the
node graph and waveform details in concepts 2 and 3 disappear), and it carries
the "vibe/node" idea through the background rings without adding clutter to the
foreground mark.

## Palette

| Role | Hex | Notes |
| --- | --- | --- |
| Primary orange | `#F7931A` | Base colour (Bitcoin-family) |
| Orange light (gradient top) | `#F9A93C` | Tile gradient |
| Orange dark (gradient bottom) | `#EE7D0B` | Tile gradient |
| **Accent — "Vibe Teal"** | `#14B8A6` | The one accent colour (rings, node graph, waveform) |
| Wordmark accent | `#0E8F86` | Darkened teal for the "NODE" subtitle text |
| Ink | `#14161B` | Wordmark text (neutral, not an accent) |
| Paper | `#FFFFFF` | Mark foreground / preview background |

Palette = **`#F7931A` + one accent (`#14B8A6`)**, plus neutral ink/white.

## Font note

The wordmark is drawn as SVG `<text>` using a **generic sans-serif stack**:
`'Helvetica Neue', Arial, 'Liberation Sans', sans-serif`. No font is embedded
or licensed here. Because the rendering host resolves the stack locally, glyph
shapes may differ across machines; for production, convert the text to outlines
or ship a licensed webfont. The subtitle "NODE" uses wide letter-spacing.

## Usage note

This mark is a *derivative* intended to signal "Bitcoin-family": it uses the
widely-used Bitcoin orange `#F7931A` and a B-based glyph. It is **not** the
Bitcoin logo and must not be presented as such. Bitcoin Vibe Node is an
independent downstream fork of Bitcoin Knots.

## Where these are used

| Surface | Asset | How to set it |
| --- | --- | --- |
| `BitcoinVibe` org avatar | `avatar-512.png` | **Web only** — the GitHub API has no avatar field. <https://github.com/organizations/BitcoinVibe/settings/profile> → *Profile picture* → upload. GitHub crops it to a circle. |
| `BitcoinVibe/bitcoin` social preview | `social-preview-1280x640.png` | **Web only** — no API. Repo **Settings → General → Social preview → Edit → Upload an image**. |
| Org profile page (logo + blurb) | `logo-icon.svg` | **API (done)** — committed to `BitcoinVibe/.github` at `profile/logo.svg`, referenced from `profile/README.md`. |
| App / installer (Qt, Windows NSIS) | `logo-icon.svg`, `logo-icon-mono.svg` | **Wired (SVG sources)** — `knots/src/qt/res/src/vibe-logo.svg` (same coordinate box as the Knots logo it replaces) is referenced by `bitcoin.svg`, `bitcoin-mac.svg`, and `nsis-header.svg`; the splash uses the rendered `vibe-logo.png`. Remaining: the OCR-Bitcoin font and the prebuilt `share/pixmaps/*` binaries. |

Recommended sizes: avatar ≥ 200×200 (square), social preview 1280×640 (min 640×320).

## Reproduce

```sh
rsvg-convert -b white -o preview.png        logo.svg
rsvg-convert -b white -o preview-512.png     logo-icon.svg
rsvg-convert -b white -o preview-mono-512.png logo-icon-mono.svg
rsvg-convert -b white -o concept-1.png       concept-1.svg
rsvg-convert -b white -o concept-2.png       concept-2.svg
rsvg-convert -b white -o concept-3.png       concept-3.svg
rsvg-convert      -o avatar-512.png              avatar.svg
rsvg-convert      -o social-preview-1280x640.png social-preview.svg
```

## Image-model status

The only available image backend (`opencode/grok-imagine-image-2.0`) was **not
usable**: a plain text-to-image diagnostic (zero source images, saved to
`diag-1.png`) failed with `Invalid credential`, and a single retry
(`diag-2.png`, also zero source images) failed identically. No `diag-*.png`
files were produced. Consequently the concepts were authored as SVG and
rasterised locally instead. See the task report for the verbatim errors.

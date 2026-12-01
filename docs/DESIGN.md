# Design – felipefahl.dev

Direction: **engineering notebook**. Warm paper, near-black ink, one oxide accent. Reads like a well-kept notebook, not a SaaS landing page.

## Palette

| Token | Hex | Use |
| --- | --- | --- |
| `--paper` | `#F4F1EA` | Page background |
| `--ink` | `#1C1B19` | Body text, headings |
| `--graphite` | `#6B675F` | Secondary text, dates, captions |
| `--rule` | `#D9D3C7` | Hairlines, dividers |
| `--oxide` | `#A33A24` | Links and at most one highlight per screen |

Dark mode (optional, `prefers-color-scheme`): paper `#1A1917`, ink `#ECE7DD`, graphite `#A39E94`, rule `#34312C`, oxide `#D9694F`.
Check WCAG AA contrast for every pair before shipping.

## Type

- Headings: Newsreader (serif)
- Body: Source Sans 3
- Numbers, dates, code: JetBrains Mono (e.g. `8% → 1%`, `2022–2023`)
- Self-host the font files (no Google Fonts request at runtime) when the build step exists.

## Layout

- Single column, left-aligned, max ~68ch for text. Generous whitespace.
- Experience as a timeline: dates in mono on the left, role and outcome on the right.
- Section labels (small, above a heading) in mono, graphite, sentence case, no uppercase or wide tracking. Skip the label when it would repeat the heading.
- Mono only for dates, numbers and the stack line, never for words inside a sentence.
- Hairline rules span the full content width; only the text inside keeps the ~68ch measure.
- Hairline rules instead of cards; no drop shadows, no rounded "pill" buttons, no gradients.
- Icons only where a label alone is unclear; text links preferred ("LinkedIn", "GitHub").

## Images

- One real photo of Felipe (new portrait from the identity kit, pending). Placeholder until then.
- Shown as a plain rectangle, not a full-bleed background. WebP, < 150 KB, with `width`/`height` set.
- No stock photos, no generic illustrations, no tech-logo walls.

## Avoid (looks AI-generated)

Blue/purple gradients, Inter/Roboto, centered hero with big CTA pill, card grid with hover shadow, "passionate", "innovative", emoji bullets, Font Awesome icon rows.

## Content rule

Employers: company name, role, dates and a description at the level already public on LinkedIn. No internal names, code, data, metrics or clients unless authorized in writing.

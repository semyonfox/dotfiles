---
name: better-typography
description: Web typography from choosing fonts to spacing, wrapping and accessibility. Use when picking or pairing typefaces, setting up a type scale, styling text in components, or reviewing frontend code for typography. Triggers on typography, fonts, woff2, variable fonts, font-weight, letter-spacing, line-height, type scale, headings, tabular numbers, text-wrap, truncation, underlines, iOS input zoom, font smoothing, text contrast, line length.

metadata:
  harnesses: [claude, codex, opencode, cursor, gemini, hermes]
---

# Typography

Good typography is mostly restraint. Labels, table cells, headlines and article text each need their own settings.

## Source of truth

If `~/brain/ux/wiki` exists, read the relevant page first. It wins over this file.

- `encyclopedia/typography.md`: sizes, line length, line height, weight, tracking, figures, CSS fixes, contrast
- `encyclopedia/fonts-and-type-choice.md`: picking, pairing, loading, licensing, fonts that read as AI-made
- `checklist.md`: the pre-ship pass

Without the wiki, the rules below stand alone.

## Rules

- **Use the project's styling system** (Tailwind, CSS Modules, plain CSS). Never add a second one for a type fix. Keep the existing typeface unless asked to change it.
- **Fonts:** as few as the design needs, each with a role. On the web, at most five font files. Pair clearly similar or clearly contrasting faces. Two almost-alike faces look like a mistake. Inter suits dense UI but reads as AI-made as the brand face.
- **Loading:** `.woff2`. Load the weights and styles you use, so the browser never fakes bold or italic. Never hide text while fonts load: `font-display: swap` (or `optional` for body text) with fallback metrics matched via `size-adjust`.
- **Properties over raw tags:** `font-weight: 650`, not `font-variation-settings: "wght" 650`. `font-variant-numeric: tabular-nums`, not `"tnum"`.
- **Type scale:** a small set of sizes named by use. Headings descend with level. Pick heading elements by structure, never by default size.
- **Sizes:** body about 16 px, UI 14 px, captions 13 px, rarely below 12 px. Inputs 16 px on mobile or iOS zooms. Never `maximum-scale=1`.
- **Weight:** 400 or more below 18 px. Weights under 300 are display only. Small text may want medium. In dark mode drop slightly in weight.
- **Line height:** unitless. Headings about 1.1, body 1.5 to 1.6, at least 1.4 on anything that wraps to three lines.
- **Line length:** about 60 to 75 characters (`65ch`).
- **Tracking:** slightly negative on large headings, positive on small all-caps, none on body text. Use `em`.
- **Wrapping:** `text-wrap: balance` on headings, `pretty` on short descriptions, neither on long text. `overflow-wrap: break-word` where URLs or IDs can overflow. Left-align, never justify in UI.
- **Numbers:** `tabular-nums` on anything that changes or sits in a column.
- **Truncation:** ellipsis or `line-clamp`, with the full text reachable.
- **Copy:** natural case in the source, `text-transform` for display. Curly quotes, `…`, en dash for ranges, `&nbsp;` in `16 px`. No em dashes in Semyon's own copy.
- **Underlines:** `text-underline-offset` and `from-font` thickness so they clear descenders.
- **Contrast:** 4.5:1 for body text, 3:1 for large text and control edges. Off-black like `#222` over pure black. Report problems, don't recolour unless asked.
- **Text spacing (WCAG 1.4.12):** nothing clips at line height 1.5×, paragraph spacing 2×, letter spacing 0.12em, word spacing 0.16em. No fixed-height text boxes.
- **Font smoothing:** leave it alone. Scope `antialiased` to light-on-dark text, never the root as a blanket fix.
- **Direction:** set `lang` and `dir`, wrap mixed-direction values in `<bdi>`.
- **Selection:** keep text selectable. `user-select: none` only where it fights a drag or gesture.

## Reviewing

Read the page, don't just scan the code. Squint for hierarchy, read one full paragraph, and resize to catch bad wraps and truncation.

Report findings in a table: **Severity** (HIGH unreadable or broken, MEDIUM hurts hierarchy or scanning, LOW polish), **Location** (`file:line`), **Before**, **After**, **Why**. Merge repeats into one row. Then list the checks you ran and give a verdict: Block if any HIGH, Needs changes, or Approve.

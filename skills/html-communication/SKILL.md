---
name: html-communication
description: Create a standalone HTML document when the user wants a plan, report, comparison, or mockup to read outside the terminal, not product HTML.

metadata:
  harnesses: [claude, codex, opencode, cursor, gemini, hermes]
---

# HTML communication

Create a self-contained, responsive document for a human to read. Do not use this skill for HTML that ships with an application.

- **Markdown first for Seol reading docs:** When the document is a standard report, study guide, spec, code walkthrough, table, or Mermaid diagram intended for Seol, prefer writing plain Markdown (`.md`) and publishing with `seol publish notes.md` (or `seol render notes.md -o out.html` for local preview). Seol compiles Markdown to 100% passive, zero-JS dark-mode HTML with syntax highlighting and inline Mermaid SVGs automatically.
- **Handcrafted HTML when layout matters:** Write standalone HTML directly when you need custom layouts, A/B/C UI variant comparisons, bespoke SVG illustrations, or custom interactive controls.
- Keep it under 512 KB unless the user asks otherwise. Use semantic HTML and inline CSS.
- Write it like a report or spec: dense, scannable, evidence-led, and free of marketing treatment. Default to black, white text, and dark-gray secondary surfaces.
- Make it usable on a phone. Do not use fixed-width layouts.
- Do not put secrets, private URLs, or local filesystem paths in the page.
- For UI variants, render real alternatives, label them `A`, `B`, and `C`, and lay them out for comparison.
- For a page intended for Seol, keep it passive: no scripts, forms, frames, embeds, or network-dependent content. Use relative asset paths.

Return the local artifact path. If the user asks to share or publish it, use the `seol` skill. Keep the same absolute source path across revisions so Seol can update the existing review URL.

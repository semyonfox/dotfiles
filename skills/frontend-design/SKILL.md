---
name: frontend-design
description: Use this skill when the user asks to build web components, pages, or applications. Generates creative, polished code that avoids generic AI aesthetics.

metadata:
  harnesses: [claude, codex, opencode, cursor, gemini, hermes]
---

# Frontend design

Build working, production-grade interfaces with a clear point of view, not generic AI output.

## Source of truth

If `~/brain/ux/wiki` exists, read the pages that fit the task. They win over this file.

- `encyclopedia/ai-slop.md`: what reads as AI-made, and how to remove it
- `encyclopedia/fonts-and-type-choice.md` and the `better-typography` skill: type
- `encyclopedia/colour.md`, `motion.md`, `layout-and-touch.md`, `states-and-feedback.md`
- `checklist.md`: run it before calling the work done

## Before coding

Decide who it's for, what it does, and one direction (minimal, editorial, brutalist, playful, and so on). Commit to it. Intent matters more than intensity.

## Rules

- **Type:** a distinctive display face with a calm body face. Inter or system fonts are fine for dense UI. For brand and headings avoid Inter, Roboto, Arial, Geist, Space Grotesk, Instrument Serif, Fraunces, Playfair Display and Bricolage Grotesque.
- **Colour:** CSS variables, one dominant colour and sharp accents. No purple gradients, purple and cyan, or glowing dark hero gradients. Light and dark themes both work.
- **Detail:** textures and effects only when they serve the idea. No default glows or gradient backgrounds.
- **Motion:** animate to explain a change or confirm an action. The more often something is used, the less it moves. Under 300 ms for everyday UI. Respect `prefers-reduced-motion`.
- **Layout:** break the grid on purpose, not by accident. Touch targets at least 24 px, bigger for key controls.
- **States:** build loading, error, empty and success, not just the happy path. Visible focus and pressed states on every control.
- **Variety:** don't converge on the same fonts, palette or layout across builds.

Match the code to the direction: maximalist designs need elaborate effects, minimal ones need precise spacing and type.

---
name: ui-design
description: Design and review user interfaces. Use when a step builds or changes screens, components, layout, colour, type, forms or interaction.
---

# UI design

Distilled from Anthropic's frontend-design skill, Refactoring UI (Wathan and Schoger), Vercel's Web Interface Guidelines and WCAG 2.2 AA. Written in our own words.

## Process

1. Ground the design in the product: who uses it, what the one main job of each screen is, what the interface should feel like. Read the project's existing styles, tokens and components first and extend them. Never start a second design system.
2. Plan before code. Write the plan down: four to six named colours, the type roles, a layout sketch in text, and the two or three principles that make this design specific. Check the plan against the request and change anything generic.
3. Build in the order structure, then greyscale hierarchy, then colour, then detail.
4. Review the result against the checklists below before calling it done.

## Hierarchy

- Most interface problems are hierarchy problems. Decide what the user should see first, second, third, and give everything else less weight.
- Make hierarchy with size, weight, colour contrast and space together. Do not lean on font size alone. Use two or three weights and three text tones: primary, secondary, tertiary.
- Rank actions: one filled primary per view, outlined or muted secondary, plain text for tertiary. Destructive actions are not primary unless they are the point of the screen.
- Space groups apart and keep related things close. Add space before adding borders; use shadow, background shade or space to separate, and borders only when they carry meaning.

## Scales, not arbitrary values

- Spacing from one scale built on a base unit (4 or 8 px steps). Type from one scale with fixed sizes and weights. Radius, shadow and elevation from short fixed lists.
- Palette up front: a neutral ramp of eight to ten greys, one brand colour with several shades, and semantic colours for success, warning and error. Do not use pure black on pure white. Do not put grey text on a coloured background; pick a shade of that background's hue.
- One or two type families, chosen on purpose. Body line length under about 75 characters, generous line height, tabular numbers for figures.

## Avoid the generic look

- Uniform rounded cards with soft shadows and a gradient accent on everything, a big number with a small label as the hero, eyebrow labels in tracked caps, decorative emoji or icons that carry no meaning.
- Motion is sparse. One deliberate entrance beats fade-ins everywhere. Animate only transform and opacity, never `transition: all`, honour `prefers-reduced-motion`, keep animations interruptible.
- Spend boldness in one place. Remove one accessory before finishing.

## Every screen has all its states

Empty, loading, partial, error, success, disabled, long text, very long text, no permission. Empty states say what to do next. Errors say what went wrong and how to fix it, without apologising. Buttons name the exact action ("Save changes", not "Submit").

## Accessibility floor (WCAG 2.2 AA)

- Text contrast at least 4.5:1, large text 3:1. Borders, icons and focus rings at least 3:1.
- Everything operable by keyboard in a sensible order. A visible focus indicator on every interactive element, drawn with `:focus-visible`, never removed without a replacement. Focus must not be hidden behind sticky bars.
- Targets at least 24 by 24 CSS px, bigger on touch (aim for 44). No action that needs dragging or a gesture without a click or key alternative.
- Real elements: `button` for actions, `a` for navigation, `label` tied to each input, headings in order, landmarks. Icon-only buttons get an accessible name. Images get `alt`; decoration is hidden from assistive tech.
- Never colour alone to carry meaning. Do not disable zoom. Announce async updates (toasts, validation) with `aria-live="polite"`.

## Forms and interaction

- Correct input `type`, `autocomplete` and `name`. Never block paste. Labels are clickable. Errors appear inline next to the field and focus moves to the first one. Keep the submit button enabled until the request starts, then show progress. Warn before leaving with unsaved changes.
- Hover is never the only way to reach something. Destructive actions are confirmed or undoable.

## Layout and performance

- Responsive from a narrow phone upward; design the narrow layout first. Respect safe areas. Do not cause layout shift: set image width and height, reserve space for late content. Lazy-load below the fold, virtualise long lists, use video instead of animated GIFs.
- Dark mode and theming come from tokens, not copies of the stylesheet.
- Use real typographic characters (…, curly quotes), non-breaking space in "10 MB", `Intl` for dates and numbers.

## Review output

When reviewing, list findings as `file:line: problem. fix.`, most serious first, and say which checklist item each breaks. Say so plainly when the design is sound.

Sources: github.com/anthropics/skills (frontend-design), Refactoring UI, github.com/vercel-labs/web-interface-guidelines, w3.org/TR/WCAG22.

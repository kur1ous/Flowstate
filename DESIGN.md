---
version: alpha
name: Flow
description: Calm Android-first focus timer UI organized around a water-filled vessel metaphor, soft tonal surfaces, and restrained Material 3 styling.
colors:
  brand-blue: "#185FA5"
  brand-blue-mid: "#378ADD"
  brand-blue-light: "#B5D4F4"
  brand-blue-pale: "#E6F1FB"
  light-surface: "#F7FAFD"
  light-card: "#FFFFFF"
  light-line: "#D6E4F2"
  light-text-muted: "#5D6D80"
  light-onboarding-top: "#F9FCFF"
  dark-surface: "#111827"
  dark-surface-soft: "#1F2937"
  dark-surface-raised: "#243244"
  dark-line: "#304156"
  dark-text-muted: "#9FB2C8"
  white: "#FFFFFF"
  black: "#000000"
  danger-swipe: "#E57373"
typography:
  display-timer:
    fontFamily: system-ui
    fontSize: 58px
    fontWeight: 700
    lineHeight: 1
    letterSpacing: 1.1px
    fontFeature: '"tnum"'
  headline-page:
    fontFamily: system-ui
    fontSize: 24px
    fontWeight: 700
    lineHeight: 32px
    letterSpacing: 0px
  title-section:
    fontFamily: system-ui
    fontSize: 16px
    fontWeight: 700
    lineHeight: 24px
    letterSpacing: 0px
  body-lg:
    fontFamily: system-ui
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: system-ui
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  label-strong:
    fontFamily: system-ui
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0px
  button-md:
    fontFamily: system-ui
    fontSize: 16px
    fontWeight: 700
    lineHeight: 24px
    letterSpacing: 0px
rounded:
  sm: 8px
  md: 14px
  lg: 16px
  xl: 18px
  full: 999px
spacing:
  xs: 4px
  sm: 6px
  md: 8px
  lg: 12px
  xl: 14px
  xxl: 16px
  section-gap: 20px
  card-padding: 16px
  card-padding-lg: 24px
  screen-margin: 16px
  onboarding-margin: 20px
elevation:
  base: "0"
  emphasis: "Hierarchy comes from tonal separation and borders instead of drop elevation."
motion:
  duration-fast: "220ms"
  duration-medium: "250ms"
  duration-slow: "700ms"
  easing-standard: "easeOut"
  easing-emphasis: "easeOutCubic"
shadows:
  vessel-light: "0 0 6px #1A3D6129"
  vessel-dark: "0 0 6px #00000057"
components:
  app-card-light:
    backgroundColor: "{colors.light-card}"
    borderColor: "{colors.light-line}"
    rounded: "{rounded.xl}"
    padding: "{spacing.card-padding}"
  app-card-dark:
    backgroundColor: "{colors.dark-surface-soft}"
    borderColor: "{colors.dark-line}"
    rounded: "{rounded.xl}"
    padding: "{spacing.card-padding}"
  section-card:
    rounded: "{rounded.lg}"
    padding: "{spacing.card-padding}"
  timer-panel-light:
    backgroundColor: "{colors.brand-blue-pale}"
    rounded: "{rounded.md}"
    padding: "{spacing.xl}"
  timer-panel-dark:
    backgroundColor: "{colors.dark-surface-raised}"
    rounded: "{rounded.md}"
    padding: "{spacing.xl}"
  button-primary:
    backgroundColor: "{colors.brand-blue}"
    textColor: "{colors.white}"
    typography: "{typography.button-md}"
    rounded: "{rounded.md}"
    height: 54px
    padding: 18px
  button-secondary:
    backgroundColor: transparent
    textColor: "{colors.brand-blue}"
    borderColor: "{colors.light-line}"
    typography: "{typography.button-md}"
    rounded: "{rounded.md}"
    height: 54px
  input-field-light:
    backgroundColor: "{colors.white}"
    textColor: "{colors.black}"
    borderColor: "{colors.light-line}"
    typography: "{typography.body-md}"
    rounded: "{rounded.md}"
    padding: 14px
  input-field-dark:
    backgroundColor: "{colors.dark-surface-soft}"
    textColor: "{colors.white}"
    borderColor: "{colors.dark-line}"
    typography: "{typography.body-md}"
    rounded: "{rounded.md}"
    padding: 14px
  bottom-nav-light:
    backgroundColor: "{colors.white}"
    indicatorColor: "{colors.brand-blue-pale}"
    activeColor: "{colors.brand-blue}"
    inactiveColor: "{colors.light-text-muted}"
  bottom-nav-dark:
    backgroundColor: "{colors.dark-surface-soft}"
    indicatorColor: "{colors.dark-surface-raised}"
    activeColor: "{colors.brand-blue-light}"
    inactiveColor: "{colors.dark-text-muted}"
  progress-dot-complete:
    backgroundColor: "{colors.brand-blue}"
    borderColor: "{colors.brand-blue}"
    size: 12px
  progress-dot-pending-light:
    backgroundColor: "{colors.brand-blue-pale}"
    borderColor: "{colors.light-line}"
    size: 12px
  progress-dot-pending-dark:
    backgroundColor: "{colors.dark-surface-raised}"
    borderColor: "{colors.dark-line}"
    size: 12px
  onboarding-indicator-active:
    backgroundColor: "{colors.brand-blue}"
    rounded: "{rounded.full}"
    height: 8px
    width: 24px
  onboarding-indicator-idle:
    backgroundColor: "{colors.light-line}"
    rounded: "{rounded.full}"
    height: 8px
    width: 8px
  vessel-outline-light:
    strokeColor: "{colors.brand-blue}"
    strokeWidth: 2.6px
    shadow: "{shadows.vessel-light}"
  vessel-outline-dark:
    strokeColor: "{colors.brand-blue-light}"
    strokeWidth: 2.6px
    shadow: "{shadows.vessel-dark}"
  vessel-water-light:
    topColor: "{colors.brand-blue-mid}"
    bottomColor: "{colors.brand-blue}"
  vessel-water-dark:
    topColor: "{colors.brand-blue-mid}"
    bottomColor: "{colors.brand-blue-light}"
---

## Overview

Flow is a quiet productivity UI built around one central visual metaphor: every completed session adds water to a vessel. The product should feel calm, clean, and dependable rather than energetic or gamified. It reads like a premium personal utility, not a marketing surface.

The interface is mobile-first and vertically stacked. Most screens are a single scrolling column with soft cards, modest borders, and generous breathing room around the main timer and vessel. The visual personality comes from cool blue accents, pale backgrounds, and a glass-like vessel illustration that carries more emotional weight than the rest of the interface.

Dark mode keeps the same structure and hierarchy, but shifts to blue-tinted charcoal surfaces instead of pure black. Both themes should feel airy and legible.

## Colors

The palette is intentionally narrow. Blue is the only branded accent family, and it is used with restraint.

- **Brand blue (`#185FA5`)** is the core action color. Use it for primary actions, filled progress, selected navigation, and the deepest water state.
- **Mid blue (`#378ADD`)** bridges the palette for gradients and softer emphasis.
- **Light blue (`#B5D4F4`)** is a dark-theme accent and a highlight color for selected states.
- **Pale blue (`#E6F1FB`)** is the default light-theme support tint. It is used for active navigation indicators, onboarding gradients, and soft progress backgrounds.
- **Light neutrals** are bright and clinical without feeling sterile: off-white page backgrounds, white cards, and pale blue-gray borders.
- **Dark neutrals** are cool charcoal layers with enough separation to keep cards, navigation, and controls readable without relying on shadow.

Color hierarchy should stay simple: one accent family, one neutral family per theme, and red only for destructive affordances such as swipe-to-delete.

## Typography

Typography is understated. The app uses the platform sans-serif rather than a brand font, which keeps the UI conventional and low-friction.

- **Timer numerals** are the primary type moment. They are large, bold, centered, and use tabular figures for clock stability.
- **Page and card headings** use heavier weight rather than larger size jumps to create hierarchy.
- **Body copy** is plain, readable, and conversational. It should never feel editorial.
- **Labels and control text** lean semibold to keep small controls legible on both light and dark surfaces.

Avoid decorative type treatments. The vessel art is the expressive element; typography should stay disciplined.

## Layout

The layout is a compact mobile column built on 16px outer margins and 16px card padding. Spacing follows a small, practical rhythm with frequent use of 8px, 12px, 16px, 20px, and 24px gaps.

- The main session screen should present information in this order: context, vessel, timer, label input, progress, mode, actions.
- Related content is grouped in bordered cards or card-like containers rather than floating sections.
- The bottom navigation stays persistent and visually stable.
- Controls should be full-width or evenly split when paired, keeping tap targets obvious and balanced.

The product should feel efficient and scan-friendly. Keep layouts centered on the task, not on decoration.

## Elevation & Depth

Flow is mostly flat. Hierarchy comes from tonal layering, borders, and a few deliberate illustrated effects instead of Material elevation.

- Cards and containers generally sit at zero elevation.
- In light mode, separation comes from white surfaces against a pale page background plus fine blue-gray borders.
- In dark mode, separation comes from stacked charcoal surfaces and slightly lighter selected states.
- The vessel is the one place where depth becomes more expressive: a blurred shadow under the bowl, translucent glass tinting, white rim highlights, and a stronger outline gradient.

Avoid heavy drop shadows or dramatic z-axis motion. The product should feel settled and stable.

## Shapes

The shape language is soft, but not playful.

- Inputs and buttons use a **14px radius**.
- Utility containers and section cards use a **16px radius**.
- Theme cards use an **18px radius**.
- Pills, progress indicators, and onboarding dots use fully rounded ends.

Corners should feel consistent across the product. Do not mix sharp rectangles with highly rounded marketing-style capsules in the same screen.

## Components

### Vessel

The vessel is a bowl-like glass form drawn with a custom outline rather than a stock icon. It should feel polished and slightly translucent.

- Use a tinted glass body, not a flat solid fill.
- Water fill should animate smoothly between states over roughly `700ms`.
- The fill line should have a subtle meniscus highlight rather than a mechanical straight edge.
- Supporting copy below the vessel should report both percent full and completed sessions.

### Cards and Containers

Use soft bordered containers for most content blocks. These are not heavy dashboard cards; they are light organizational frames. Padding should be comfortable enough for stacked controls without making the screen feel sparse.

### Timer Panel

The timer sits inside a dedicated tonal panel, centered and visually quieter than the vessel. The panel should support the large numerals without competing with them.

### Buttons

- Primary actions are filled blue with white text.
- Secondary destructive or escape actions are outlined and quieter.
- Paired action rows should use equal widths and 54px minimum height.

### Inputs

Inputs are filled surfaces with visible borders. They should feel integrated with cards rather than detached form fields. Keep labels direct and avoid dense helper copy.

### Navigation

The bottom navigation uses Material 3 structure but a simplified visual treatment: flat bar, tonal active indicator, blue active state, muted inactive state.

### Progress Indicators

There are two kinds of progress:

- **Linear session progress** for the current countdown.
- **Dot-based day progress** for completed sessions toward the vessel goal.

Both should use the blue accent and stay visually lightweight.

## Do's and Don'ts

- Do keep the experience calm, practical, and utility-first.
- Do let the vessel remain the visual centerpiece on the main screen.
- Do use blue as the only recurring accent family.
- Do preserve clear contrast in dark mode without drifting to pure black.
- Don't introduce decorative gradients outside onboarding and vessel rendering.
- Don't rely on shadows for hierarchy when borders and tonal layers are enough.
- Don't make controls pillowy or oversized in a way that feels like a wellness landing page.
- Don't add extra accent colors unless they encode a true semantic state.

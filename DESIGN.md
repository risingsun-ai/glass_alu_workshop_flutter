---
name: Obsidian Neon
colors:
  surface: '#131315'
  surface-dim: '#131315'
  surface-bright: '#39393b'
  surface-container-lowest: '#0e0e10'
  surface-container-low: '#1c1b1d'
  surface-container: '#201f21'
  surface-container-high: '#2a2a2c'
  surface-container-highest: '#353437'
  on-surface: '#e5e1e4'
  on-surface-variant: '#b9cacb'
  inverse-surface: '#e5e1e4'
  inverse-on-surface: '#303032'
  outline: '#849495'
  outline-variant: '#3b494b'
  surface-tint: '#00dbe9'
  primary: '#dbfcff'
  on-primary: '#00363a'
  primary-container: '#00f0ff'
  on-primary-container: '#006970'
  inverse-primary: '#006970'
  secondary: '#ddb7ff'
  on-secondary: '#490080'
  secondary-container: '#6f00be'
  on-secondary-container: '#d6a9ff'
  tertiary: '#f8f4ff'
  on-tertiary: '#302f38'
  tertiary-container: '#dbd8e3'
  on-tertiary-container: '#5f5e67'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#7df4ff'
  primary-fixed-dim: '#00dbe9'
  on-primary-fixed: '#002022'
  on-primary-fixed-variant: '#004f54'
  secondary-fixed: '#f0dbff'
  secondary-fixed-dim: '#ddb7ff'
  on-secondary-fixed: '#2c0051'
  on-secondary-fixed-variant: '#6900b3'
  tertiary-fixed: '#e4e1ec'
  tertiary-fixed-dim: '#c8c5cf'
  on-tertiary-fixed: '#1b1b22'
  on-tertiary-fixed-variant: '#47464e'
  background: '#131315'
  on-background: '#e5e1e4'
  surface-variant: '#353437'
  obsidian-base: '#0a0a0c'
  status-available: '#39ff14'
  status-occupied: '#ff3131'
  status-warning: '#ffac1c'
  status-reserved: '#0096ff'
  glass-stroke: rgba(255, 255, 255, 0.12)
  glass-fill: rgba(18, 18, 26, 0.75)
typography:
  display-lg:
    fontFamily: Geist
    fontSize: 48px
    fontWeight: '700'
    lineHeight: 52px
    letterSpacing: -0.04em
  display-lg-mobile:
    fontFamily: Geist
    fontSize: 36px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: -0.03em
  display-md:
    fontFamily: Geist
    fontSize: 40px
    fontWeight: '700'
    lineHeight: 44px
    letterSpacing: -0.03em
  display-md-mobile:
    fontFamily: Geist
    fontSize: 30px
    fontWeight: '700'
    lineHeight: 34px
    letterSpacing: -0.025em
  display-sm:
    fontFamily: Geist
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 36px
    letterSpacing: -0.025em
  display-sm-mobile:
    fontFamily: Geist
    fontSize: 26px
    fontWeight: '600'
    lineHeight: 30px
    letterSpacing: -0.02em
  heading-lg:
    fontFamily: Geist
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 34px
    letterSpacing: -0.02em
  heading-md:
    fontFamily: Geist
    fontSize: 22px
    fontWeight: '600'
    lineHeight: 28px
    letterSpacing: -0.015em
  heading-sm:
    fontFamily: Geist
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
    letterSpacing: -0.01em
  body-lg:
    fontFamily: Geist
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
    letterSpacing: 0em
  body-md:
    fontFamily: Geist
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
    letterSpacing: 0em
  body-sm:
    fontFamily: Geist
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
    letterSpacing: 0.01em
  label-lg:
    fontFamily: JetBrains Mono
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 18px
    letterSpacing: 0.04em
  label-md:
    fontFamily: JetBrains Mono
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.06em
  label-sm:
    fontFamily: JetBrains Mono
    fontSize: 11px
    fontWeight: '600'
    lineHeight: 14px
    letterSpacing: 0.08em
rounded:
  sm: 0.125rem
  DEFAULT: 0.25rem
  md: 0.375rem
  lg: 0.5rem
  xl: 0.75rem
  full: 9999px
spacing:
  gutter: 1.5rem
  gutter-dense: 0.75rem
  margin: 2.5rem
  margin-mobile: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2rem
---

## Brand & Style

The design system marries a refined "Neon-Noir" visual identity with high-performance minimalist industrial ergonomics. It is engineered for dark, fast-paced operational theaters—ranging from precision manufacturing and CNC telemetry dashboards to high-end, rapid-turnover hospitality environments. The interface projects an aura of architectural rigor, absolute clarity, and technical mastery.

Drawing from **Minimalism**, **Glassmorphism**, and **High-Contrast Dark UI** movements, the system eliminates visual clutter using near-black obsidian foundations (`#0A0A0C` to `#131315`). Layered glass containers with translucent fills and razor-thin borders provide context without obstructing peripheral data. High-saturation cyan (`#00f0ff`) and violet (`#a855f7`) accents pierce the low-light environment strictly to signify primary workflows, telemetry anomalies, and critical statuses. The emotional response is focused, calm, and effortlessly authoritative under high cognitive load.

## Colors

The palette operates in strict dark mode, preventing ocular fatigue during prolonged shifts in dimly illuminated control rooms or floor environments while ensuring razor-sharp visual contrast.

- **Primary Cyan (`#00f0ff`):** Designates immediate actionable states, successful operations, telemetry baselines, and active triggers.
- **Secondary Violet (`#a855f7`):** Marks secondary operational paths, auxiliary tooling, modal accentuation, and brand focal points.
- **Neutral & Surface Hierarchy:** Pure black (`#0A0A0C`) establishes the canvas base, while charcoal increments (`#131315` through `#353437`) establish elevation, containment, and structural panels.
- **Semantic Telemetry Signals:** Highly saturated neon pigments (`#39ff14` for nominal/available, `#ff3131` for fault/occupied, `#ffac1c` for threshold warnings, `#0096ff` for reserved/holding) cut through layered glass to command instant reaction.

## Typography

The typographical framework enforces a deliberate dual-engine pairing:
1. **Geist Sans:** Governs UI scaffolding, structural navigation, contextual headers, and analytical narratives. Its optical balance and tight negative tracking in larger scales communicate modern precision.
2. **JetBrains Mono (or Geist Mono):** Governs all telemetry, status badges, order tickets, coordinate axes, dimensions, and tabular figures.

### Hierarchy & Operational Application

- **Display (sm / md / lg):** Reserved for high-visibility real-time metrics, live spindle speeds (RPM), main unit counters, and heroic station indicators. Desktop variants support massive readout scale; mobile variants scale proportionally to preserve line wrapping integrity.
- **Heading (sm / md / lg):** Drives module panes, section manifests, inspection zones, and order ticket modal titles.
- **Body (sm / md / lg):** Carries instructions, equipment parameters, descriptive log entries, and human-readable operational notes.
- **Label (sm / md / lg):** Monospaced by default with uppercase casing (`text-transform: uppercase`). Employs positive letter spacing (`0.04em` to `0.08em`) to guarantee immediate scan legibility across telemetry data, CNC coordinates (`X/Y/Z`), axis offsets, hardware state badges, and kitchen ticket elapsed timers.

### Industrial Layout Rules
- **Tabular Figures:** Always apply `font-variant-numeric: tabular-nums` to mono roles to prevent layout jitter during sub-second telemetry updates.
- **Dense Grids:** In tight industrial desktop panels, use `label-sm` or `label-md` paired with `body-sm` to maintain dense information ratios without sacrificing glance value.

## Layout & Spacing

The layout model is governed by a **Fluid Grid** anchored on an uncompromising 4px sub-grid unit:

- **Desktop (>= 1200px):** 12-column layout with standard `1.5rem` (24px) gutters. For hyper-dense operational dashboards (telemetry matrices, CNC coordinate banks), a dense gutter mode of `0.75rem` (12px) may be engaged. Section margins standardise at `2.5rem` (40px).
- **Tablet (768px - 1199px):** 6-column fluid structure with 16px gutters and 24px canvas margins. Side-by-side inspect panels reflow into collapsed multi-tab split screens.
- **Mobile (< 768px):** Single-column vertical stream with `1rem` (16px) margins. Critical interactive touch targets preserve a minimum 48px target box (`touch-target-min`) despite compact informational typography.

Component gaps follow the exponential `space-*` scale to maintain strict rhythm between telemetry data keys and their live numerical readouts.

## Elevation & Depth

Depth is established through translucent surface tiers and luminescent boundary diffraction rather than diffuse top-down shadows:

- **Base Floor:** Solid obsidian (`#0A0A0C`), grounding the application with zero light bleed.
- **Tonal Glass Layers:** Surfaces (`#131315` to `#201f21`) apply `background: rgba(18, 18, 26, 0.75)` combined with `backdrop-filter: blur(12px)`. Structural boundaries are defined by a crisp `1px` translucent border (`glass-stroke`: `rgba(255, 255, 255, 0.12)`).
- **Luminescent Border Bloom:** Active cards, engaged CNC axes, or selected order tickets transition their border stroke from `glass-stroke` to neon cyan (`#00f0ff`) or violet (`#a855f7`), backed by a calibrated box-shadow bloom: `0 0 12px rgba(0, 240, 255, 0.35), inset 0 0 6px rgba(0, 240, 255, 0.15)`.
- **Modals & Critical Overlays:** Utilize deep obscuration with `backdrop-filter: blur(28px)` and an ambient inner rim stroke to direct hyper-focus on the foreground task.

## Shapes

The interface embraces a disciplined **Soft** (`1`) geometry that reflects high-precision instrumentation rather than organic consumer curves:

- **Structural Cards & Telemetry Pods:** 0.25rem (`rounded-sm` / `rounded-DEFAULT`) maintain architectural crispness.
- **Flyouts & Modals:** Scaled to 0.5rem (`rounded-lg`) for structural containment.
- **Pill Exceptions:** Status badges, telemetry indicator tags, and active mode toggles leverage full pills (`9999px`) to immediately isolate discrete state metadata from rectangular data panels.
- **Input Fields:** Engineered with crisp 90-degree bottom profiles and subtle top rounding to reflect terminal-style entry ports.

## Components

- **Buttons:** Built with a minimum touch envelope of 48px. Primary buttons utilize a semi-translucent glass bed (`glass-fill`), high-contrast cyan typography, and a radiant `1px` neon cyan border with active outer bloom. Secondary variants utilize subdued violet borders.
- **Telemetry Pods & CNC Panels:** Encased in standard glassmorphic containers. Headers display `label-md` mono identifiers with trailing status dots. Live measurements (e.g. feed rate, RPM, mm offsets) sit in `display-sm` or `heading-lg` with tabular monospace alignment.
- **Order Tickets & Job Cards:** Structured in `#1c1b1d` with `1px` `glass-stroke` dividers. Dynamic urgency triggers an illuminated left edge accent (cyan, warning amber, or urgent red) accompanied by elapsed timers rendered in `label-caps` / `label-lg`.
- **Status Badges & Chips:** Rendered as full pills with background tints at 15% opacity of their respective semantic color (`#39ff14`, `#ff3131`, `#ffac1c`, `#0096ff`), surrounded by a `1px` border of the pure color and `label-sm` monospace text.
- **Inputs & Terminal Feeds:** Ghosted fields with subtle dark fills, framed by an illuminated bottom border that blooms into cyan upon focus. Prepend keys (e.g., `X:`, `G-CODE:`, `TABLE:`) use `label-md` JetBrains Mono in muted `#849495`.
- **Lists & Data Tables:** Border-collapsed rows separated by 1px `glass-stroke` rules. Numeric readouts align right using monospaced typography with tabular numerals enabled.
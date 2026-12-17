> ARCHIVED on 2026-12-05 – replaced by docs/DESIGN_IMPLEMENTATION.md. Kept for history; do not use for development.

---

name: Clinical Vitality
colors:
surface: "#f7f9ff"
surface-dim: "#d0dbe9"
surface-bright: "#f7f9ff"
surface-container-lowest: "#ffffff"
surface-container-low: "#edf4ff"
surface-container: "#e4effd"
surface-container-high: "#dee9f8"
surface-container-highest: "#d8e4f2"
on-surface: "#121d27"
on-surface-variant: "#434750"
inverse-surface: "#27313c"
inverse-on-surface: "#e7f2ff"
outline: "#737781"
outline-variant: "#c3c6d1"
surface-tint: "#435e8f"
primary: "#002654"
on-primary: "#ffffff"
primary-container: "#1f3d6b"
on-primary-container: "#8da8de"
inverse-primary: "#abc7fe"
secondary: "#006b5f"
on-secondary: "#ffffff"
secondary-container: "#9cefdf"
on-secondary-container: "#0b6f63"
tertiary: "#002e1c"
on-tertiary: "#ffffff"
tertiary-container: "#1b4531"
on-tertiary-container: "#86b299"
error: "#ba1a1a"
on-error: "#ffffff"
error-container: "#ffdad6"
on-error-container: "#93000a"
primary-fixed: "#d7e3ff"
primary-fixed-dim: "#abc7fe"
on-primary-fixed: "#001b3f"
on-primary-fixed-variant: "#2a4776"
secondary-fixed: "#9ff2e2"
secondary-fixed-dim: "#83d5c6"
on-secondary-fixed: "#00201c"
on-secondary-fixed-variant: "#005047"
tertiary-fixed: "#bfedd1"
tertiary-fixed-dim: "#a4d1b6"
on-tertiary-fixed: "#002113"
on-tertiary-fixed-variant: "#254f3a"
background: "#f7f9ff"
on-background: "#121d27"
surface-variant: "#d8e4f2"
typography:
display-lg:
fontFamily: Plus Jakarta Sans
fontSize: 48px
fontWeight: "800"
lineHeight: 56px
letterSpacing: -0.03em
display-lg-mobile:
fontFamily: Plus Jakarta Sans
fontSize: 34px
fontWeight: "800"
lineHeight: 42px
letterSpacing: -0.02em
headline-lg:
fontFamily: Plus Jakarta Sans
fontSize: 32px
fontWeight: "700"
lineHeight: 40px
letterSpacing: -0.02em
headline-lg-mobile:
fontFamily: Plus Jakarta Sans
fontSize: 24px
fontWeight: "700"
lineHeight: 32px
letterSpacing: -0.015em
headline-md:
fontFamily: Plus Jakarta Sans
fontSize: 22px
fontWeight: "600"
lineHeight: 30px
letterSpacing: -0.01em
headline-sm:
fontFamily: Plus Jakarta Sans
fontSize: 18px
fontWeight: "600"
lineHeight: 26px
title-md:
fontFamily: Plus Jakarta Sans
fontSize: 16px
fontWeight: "600"
lineHeight: 24px
body-lg:
fontFamily: Plus Jakarta Sans
fontSize: 16px
fontWeight: "400"
lineHeight: 24px
body-md:
fontFamily: Plus Jakarta Sans
fontSize: 14px
fontWeight: "400"
lineHeight: 20px
label-lg:
fontFamily: Plus Jakarta Sans
fontSize: 14px
fontWeight: "600"
lineHeight: 20px
letterSpacing: 0.01em
label-md:
fontFamily: Plus Jakarta Sans
fontSize: 12px
fontWeight: "600"
lineHeight: 16px
letterSpacing: 0.04em
label-sm:
fontFamily: Plus Jakarta Sans
fontSize: 11px
fontWeight: "700"
lineHeight: 14px
letterSpacing: 0.08em
rounded:
sm: 0.25rem
DEFAULT: 0.5rem
md: 0.75rem
lg: 1rem
xl: 1.5rem
full: 9999px
---

## Brand & Style

The design system bridges precision clinical health infrastructure with human-centered vitality and optimistic renewal. Designed for clinicians, patients, and health systems, it eliminates clinical coldness while preserving diagnostic authority and visual restraint.

The aesthetic is Modern Clinical Minimalist with subtle luminous glass and gradient accents drawn directly from the dual-ribbon emblem. The interface communicates instantaneous stability, absolute privacy, and seamless connection across patient lifecycles. High-density clinical telemetry is counterbalanced by spacious negative space, deliberate typography, and vibrant chromatic signifiers that make data immediately legible and reassuring.

## Colors

The color system derives directly from the intertwined ribbons and inner leaf motif of the brand insignia:

- **Primary (`#0B3C78` / `#002654` - Deep Oceanic Royal Blue)**: Anchor for authority, clinical confidence, and primary interactive hierarchy.
- **Secondary (`#00A896` / `#00B4D8` / `#0ED2B0` - Radiant Cyan & Electric Aqua)**: Symbolizes digital connectivity, live telemetry, and active data visualization.
- **Tertiary (`#00875A` / `#10B981` - Leaf Emerald)**: Embodies physiological regeneration, cleared states, and verified diagnostic outcomes.
- **Neutral (`#0F1A24` - Deep Oceanic Slate)**: A tinted charcoal ensuring crisp contrast without the harsh sterility of pure black.

### Dual-Mode Semantic Architecture

- **Light Theme**: Rests on an ultra-clean oceanic canvas (`#FAFBFD`) with pure white (`#FFFFFF`) card planes, delimited by fine slate borders (`#E2E8F0` or `rgba(11, 60, 120, 0.08)`).
- **Dark Theme**: Employs deep slate oceanic layers (`#0B131E` base, `#111C2A` container, `#162436` elevated modules) combined with high-contrast readable type (`#F1F5F9`, `#CBD5E1`) and cyan/emerald backlights for glowing telemetry tracks.

## Typography

Plus Jakarta Sans provides high clarity, clear digit distinctions, and ergonomic scanability across all form factors:

- **Display & Large Headlines**: Set with bold weights (700 and 800) and tightened tracking to mirror the geometric confidence of the brand emblem.
- **Clinical Data & Body**: Regular (400) and Medium (500) weights maintain high legibility during extended review sessions, with generous line heights to prevent visual crowding in dense lab panels.
- **Vital Metrics & Micro-Labels**: Formatted using `label-md` and `label-sm` with deliberate positive tracking (`0.04em`–`0.08em`) to guarantee quick recognition for unit designations (e.g., `mmHg`, `bpm`, `mg/dL`).

## Layout & Spacing

The layout operates on an 8px rhythmic grid configured for fluid responsive scaling:

- **Desktop (≥ 1024px)**: 12-column layout with 24px (`1.5rem`) gutters and 32px (`2rem`) outer margins. Supports persistent clinical navigation sidebars (260px–280px) alongside flex-grow telemetry panes.
- **Tablet (768px – 1023px)**: 8-column layout with 20px gutters and 24px margins. Sidebar transitions into collapsible drawers.
- **Mobile (< 768px)**: 4-column layout with 16px (`1rem`) gutters and margins. Clinical statistics stack vertically into cohesive summary cards.
- **Spacing Scale**: Interior paddings strictly adhere to `space-xs` (4px), `space-sm` (8px), `space-md` (16px), `space-lg` (24px), and `space-xl` (40px) to maintain structured optical balance.

## Elevation & Depth

Visual hierarchy is maintained through subtle tonal boundaries, low-contrast structural outlines, and ambient oceanic shadows rather than heavy drop-shadows:

- **Level 0 (Base Canvas)**:
  - Light Mode: `#FAFBFD`
  - Dark Mode: `#0B131E`
- **Level 1 (Card & Section Containers)**:
  - Light Mode: `#FFFFFF` surface with `1px solid rgba(11, 60, 120, 0.08)` and ambient shadow `0 2px 8px -2px rgba(11, 60, 120, 0.05)`.
  - Dark Mode: `#111C2A` surface with `1px solid #1E3046` and subtle ambient dark blue shadow `0 4px 12px rgba(0, 0, 0, 0.3)`.
- **Level 2 (Hover States, Popovers & Floating Controls)**:
  - Light Mode: `0 8px 24px -4px rgba(11, 60, 120, 0.12), 0 2px 6px -1px rgba(0, 168, 150, 0.08)`.
  - Dark Mode: Elevated surface `#162436`, border `1px solid rgba(0, 168, 150, 0.25)`, shadow `0 8px 24px -4px rgba(0, 0, 0, 0.5)`.
- **Level 3 (Modals & Clinical Overlays)**:
  - Light Mode: Center card `#FFFFFF` over backdrop `rgba(15, 26, 36, 0.45)` with `12px` frosted glass blur.
  - Dark Mode: Center card `#162436` over backdrop `rgba(5, 10, 16, 0.75)` with `16px` frosted glass blur and a subtle secondary glow border (`rgba(0, 180, 216, 0.2)`).

## Shapes

The geometry mirrors the rounded curves and organic terminal ribbons of the logo:

- **Controls & Form Elements**: `0.5rem` (8px) for buttons, inputs, and interactive selectors.
- **Card Modules & Vitals Tiles (`rounded-lg`)**: `1rem` (16px) for patient summary cards, graphs, and diagnostic groups.
- **Overlays & Major Hero Panels (`rounded-xl`)**: `1.5rem` (24px) for full-width health highlights and modal surfaces.
- **Status Indicators & Chips (`rounded-full`)**: Full pill radii (`9999px`) for contextual badges, diagnostic tags, and category filters.

## Components

### Buttons

- **Primary**: Solid oceanic blue fill (`#0B3C78` in light mode; gradient `linear-gradient(135deg, #0B3C78 0%, #00A896 100%)` in dark mode). Text `#FFFFFF`, font weight 600. Hover adds a radiant aqua glow (`0 4px 16px rgba(0, 168, 150, 0.35)`).
- **Secondary**: Light mode uses a `#FFFFFF` base with `1.5px solid #00A896` and `#00A896` text. Dark mode uses a `#111C2A` base with `1.5px solid #00B4D8` and `#00B4D8` text.
- **Tertiary / Ghost**: Transparent base with primary blue text (light mode) or cyan text (dark mode); subtle 8% tint fill on hover.

### Badges & Status Chips

- Pill-shaped (`rounded-full`), padded `4px 12px`, typography `label-md`.
- **Normal / Cleared**:
  - Light Mode: Background `rgba(0, 135, 90, 0.1)`, text `#00875A`.
  - Dark Mode: Background `rgba(16, 185, 129, 0.16)`, text `#10B981`, border `1px solid rgba(16, 185, 129, 0.3)`.
- **Review / Active Tracking**:
  - Light Mode: Background `rgba(0, 168, 150, 0.12)`, text `#008375`.
  - Dark Mode: Background `rgba(14, 210, 176, 0.15)`, text `#0ED2B0`, border `1px solid rgba(14, 210, 176, 0.25)`.
- **Critical / Urgent**:
  - Light Mode: Background `rgba(186, 26, 26, 0.1)`, text `#BA1A1A`.
  - Dark Mode: Background `rgba(255, 90, 95, 0.18)`, text `#FF6B6B`, border `1px solid rgba(255, 107, 107, 0.3)`.

### Input Fields

- Standard height of 44px with a radius of `0.5rem` (8px).
- **Light Mode**: `#FFFFFF` background with `1px solid #CBD5E1`. Focus introduces a 2px outer outline in `#00A896` with `0 0 0 3px rgba(0, 168, 150, 0.15)`.
- **Dark Mode**: `#111C2A` background with `1px solid #1E3046`. Focus introduces a 2px outline in `#00B4D8` with `0 0 0 3px rgba(0, 180, 216, 0.2)`.

### Checkboxes & Radio Buttons

- 20px × 20px bounding box.
- Checked state fills with `#0B3C78` (light) or `#00A896` (dark), centered with a pure white checkmark or dot.
- Unchecked state features a 1.5px border (`#94A3B8` in light; `#334155` in dark).

### Patient Summary & Record Cards

- Surface: `#FFFFFF` (light) or `#111C2A` (dark) with `1rem` (16px) radius.
- Includes a 4px left-hand vertical accent bar indicating telemetry state:
  - Cleared / Stable: `#00875A` (light) / `#10B981` (dark).
  - Monitoring / In Progress: `#00A896` (light) / `#00B4D8` (dark).
  - Attention Required: `#0B3C78` (light) / `#60A5FA` (dark).

### Health Vitals & Progress Trackers

- Track background uses `rgba(11, 60, 120, 0.08)` (light) or `rgba(255, 255, 255, 0.08)` (dark).
- Completed progress indicators leverage the brand gradient: `linear-gradient(90deg, #0B3C78 0%, #00A896 50%, #00875A 100%)`.
- Dark mode telemetry incorporates subtle outer glow halos (`box-shadow: 0 0 10px rgba(14, 210, 176, 0.35)`) on pulse-rate and oxygen-saturation meters.

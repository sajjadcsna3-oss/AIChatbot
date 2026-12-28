---
name: Lumina AI
colors:
  surface: '#f9f9ff'
  surface-dim: '#d3daef'
  surface-bright: '#f9f9ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f1f3ff'
  surface-container: '#e9edff'
  surface-container-high: '#e1e8fd'
  surface-container-highest: '#dce2f7'
  on-surface: '#141b2b'
  on-surface-variant: '#474556'
  inverse-surface: '#293040'
  inverse-on-surface: '#edf0ff'
  outline: '#787587'
  outline-variant: '#c8c4d9'
  surface-tint: '#563bee'
  primary: '#421ddb'
  on-primary: '#ffffff'
  primary-container: '#5b42f3'
  on-primary-container: '#e2ddff'
  inverse-primary: '#c6bfff'
  secondary: '#4648d4'
  on-secondary: '#ffffff'
  secondary-container: '#6063ee'
  on-secondary-container: '#fffbff'
  tertiary: '#5a20c3'
  on-tertiary: '#ffffff'
  tertiary-container: '#7341dc'
  on-tertiary-container: '#e8dbff'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#e4dfff'
  primary-fixed-dim: '#c6bfff'
  on-primary-fixed: '#160066'
  on-primary-fixed-variant: '#3c10d7'
  secondary-fixed: '#e1e0ff'
  secondary-fixed-dim: '#c0c1ff'
  on-secondary-fixed: '#07006c'
  on-secondary-fixed-variant: '#2f2ebe'
  tertiary-fixed: '#e9ddff'
  tertiary-fixed-dim: '#d0bcff'
  on-tertiary-fixed: '#23005c'
  on-tertiary-fixed-variant: '#5516be'
  background: '#f9f9ff'
  on-background: '#141b2b'
  surface-variant: '#dce2f7'
typography:
  headline-xl:
    fontFamily: Plus Jakarta Sans
    fontSize: 34px
    fontWeight: '700'
    lineHeight: 41px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 28px
    fontWeight: '700'
    lineHeight: 34px
    letterSpacing: -0.015em
  headline-lg-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '700'
    lineHeight: 30px
    letterSpacing: -0.01em
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 25px
    letterSpacing: -0.01em
  headline-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 17px
    fontWeight: '600'
    lineHeight: 22px
    letterSpacing: -0.005em
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 17px
    fontWeight: '400'
    lineHeight: 24px
    letterSpacing: -0.004em
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 15px
    fontWeight: '400'
    lineHeight: 21px
    letterSpacing: -0.002em
  body-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 13px
    fontWeight: '400'
    lineHeight: 18px
    letterSpacing: 0em
  label-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 18px
    letterSpacing: 0.01em
  label-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.02em
  label-sm:
    fontFamily: Plus Jakarta Sans
    fontSize: 11px
    fontWeight: '500'
    lineHeight: 13px
    letterSpacing: 0.03em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 1rem
  margin: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 0.75rem
  space-lg: 1rem
  space-xl: 1.5rem
---

## Brand & Style

This design system defines an ethereal, intelligent, and native iOS interface tailored for conversational AI and multi-modal scanning on iPhone devices. Bridging the gap between strict Apple Human Interface Guidelines (HIG) and luminous tactile modernism, the design language exudes effortless fluidity, approachable power, and calm focus. 

Targeted at modern mobile professionals, students, and digital creators, the emotional tone is reassuringly smooth and prompt, turning complex artificial intelligence interactions into intuitive, tactile experiences.

### Visual Style Movement
The aesthetic synthesizes **Modern iOS Human Interface Guidelines** with **Subtle Glassmorphism and Tactile Depth**:
- **Layered Luminosity:** Utilizing tinted backgrounds (`#F6F6FC`) paired with elevated pure white cards (`#FFFFFF`) to produce clear visual hierarchy.
- **Micro-Textures & Soft Specular Lighting:** Ambient purple glow accents, soft multi-stop inner shadows, and translucent frosted borders (`rgba(0, 0, 0, 0.04)` to `rgba(255, 255, 255, 0.8)`).
- **Physical Responsiveness:** Tactile iOS touch feedback, pill-shaped interactions, inset grouped table layouts, and dedicated consideration for iOS safe areas and the Dynamic Island.

## Colors

The color system is anchored in electric violet and indigo, evoking technological precision softened by delicate atmospheric hues.

### Primary & Accent Roles
- **Electric Violet (`#5B42F3`):** Primary interactive touchpoints, hero action buttons, key icon highlights, and prominent callouts.
- **Soft Indigo (`#6366F1`):** Secondary gradient stops, active segmented switch backgrounds, and subtle communicative states.
- **Luminous Lavender (`#8B5CF6`):** Tertiary accent for badges, tool indicators, and AI prompt suggestion icons.

### Surface & Canvas Architecture
- **App Canvas Background (`#F6F6FC`):** Ultra-soft lavender mist that prevents harsh contrast while maintaining an airy, luminous canvas.
- **Card & Container Surface (`#FFFFFF`):** High-clarity elevated white surfaces for inset grouped cards, chat input docks, and modal sheets.
- **Secondary Surface (`#EEF0FB`):** Inactive states, chip base tones, and segmented control wells.

### Typography & Content Shades
- **Text Primary (`#111827`):** High-legibility deep slate charcoal for primary labels, conversation prompts, and large titles.
- **Text Secondary (`#6B7280`):** Neutral gray for timestamps, secondary descriptions, and placeholder labels.
- **Text Tertiary (`#9CA3AF`):** Muted metadata, inactive icons, and chevron accessories.
- **Border Subtle (`rgba(17, 24, 39, 0.06)`): Ultra-fine dividers and structural boundaries.

## Typography

The typographic scale uses **Plus Jakarta Sans** as an optimal, modern pairing for Apple’s SF Pro display metrics, offering clean geometric legibility, wide apertures, and humanist warmth.

### Type Scale Rules
- **Large Navigation Titles (`headline-xl` / `headline-lg-mobile`):** Follows iOS navigation bar behavior; scrolls seamlessly from expanded bold header down into a compact inline title.
- **Message Content (`body-lg` / `body-md`):** Formatted with 140% line-height to guarantee high readability across extensive chat responses and bulleted outputs.
- **Section Headers & Labels (`label-md` / `label-sm`):** Uppercase presentation with slight letter spacing (`0.02em` - `0.03em`) for table headers, metadata badges, and token counters.
- **Dynamic Type Support:** All measurements correspond to standard default scales and must support dynamic accessibility scaling up to Apple accessibility tiers without truncation.

## Layout & Spacing

The layout is built for native iOS environments, explicitly modeled around standard viewport constraints: **393pt width (iPhone 15/16)** with responsive adaptations for wider devices and iPadOS split-views.

### Core Metrics & Native Boundaries
- **Top Safe Area:** 59pt default padding accommodating the Dynamic Island and Status Bar. Content flows cleanly beneath blurred navigation bars.
- **Bottom Safe Area:** 34pt inset handling the Home Indicator bar. Sticky docks (such as chat text entry or primary CTAs) must float 8pt above the indicator or anchor flush with blurred safe area backing.
- **Screen Margins (`margin`):** 16pt (1rem) lateral margin for all cards, inset grouped table layouts, and banner containers.
- **Component Gap Rhythm:**
  - `space-xs` (4pt): Tight alignment between icon and micro-label.
  - `space-sm` (8pt): Spacing between grouped elements, prompt pills, and avatar pairings.
  - `space-md` (12pt): Inset vertical item padding and cell internal separation.
  - `space-lg` (16pt): Standard card internal padding and section gaps.
  - `space-xl` (24pt): Inter-section spacing separating distinct structural groups.
- **Minimum Tap Targets:** Every interactive touchpoint strictly maintains a 44×44pt minimum hit target regardless of visible glyph dimensions.

## Elevation & Depth

Visual hierarchy uses a refined combination of soft ambient shadows, tinted specular gradients, and low-contrast borders.

### Elevation Levels

- **Level 0 (Base Canvas):** Flat `#F6F6FC` background with optional organic radial blurs in brand tints (`#5B42F3` at 4% opacity).
- **Level 1 (Inset Cards & Neutral Cells):** Pure `#FFFFFF` surfaces with a 1px border of `rgba(17, 24, 39, 0.05)` and subtle dual drop-shadow:
  - Ambient: `0 4px 20px -2px rgba(91, 66, 243, 0.04)`
  - Direct: `0 1px 3px 0 rgba(0, 0, 0, 0.02)`
- **Level 2 (Floating Action Buttons, Chat Bar, Menus):** Pure `#FFFFFF` or vibrant gradient with elevated depth:
  - Shadow: `0 12px 28px -6px rgba(91, 66, 243, 0.15), 0 4px 10px -2px rgba(0, 0, 0, 0.04)`
  - Border: `1px solid rgba(255, 255, 255, 0.8)` (specular top edge).
- **Level 3 (Modal Sheets & Dynamic Island Expansion):** Blur backing using iOS System Ultra Thin Material (`backdrop-filter: blur(24px)`) combined with deep dispersion:
  - Shadow: `0 24px 48px -12px rgba(17, 24, 39, 0.12)`

### Gradient Banners
Primary highlight containers (e.g., the Pro banner or Assistant prompt card) utilize a horizontal linear gradient spanning from `#3B28B5` through `#5B42F3` to `#7C3AED`, overlaid with an ultra-thin white specular stroke (`rgba(255, 255, 255, 0.15)`) to replicate polished glass.

## Shapes

The design system implements smooth continuous corner curves (squircle matching iOS `continuous` corner curve styling).

### Corner Radii Hierarchy
- **Pill / Circular (`rounded-full` / 9999px):**
  - Action buttons (`Send`, `New Chat`, `Go Pro`).
  - Suggested prompt chips and filter badges.
  - Switch thumbs, status indicators, and notification badges.
- **Extra Large (`rounded-2xl` / 1.5rem / 24px):**
  - Hero assistant banners.
  - Inset grouped list containers.
  - Subscription tier cards and feature cards.
- **Large (`rounded-lg` / 1rem / 16px):**
  - Text input containers.
  - Modal sheets and metric cards (e.g., "Tokens Used", "Chats").
- **Small (`rounded-md` / 0.5rem / 8px):**
  - Embedded utility icons, code blocks, and miniature nested tags.

## Components

### Buttons
- **Primary Fluid Action Button:**
  - Height: 50pt with `rounded-full`.
  - Fill: Linear gradient (`135deg, #5B42F3 0%, #6366F1 100%`).
  - Text: White `label-lg`, center-aligned, with right-aligned icon trailing.
  - State: 0.96 scale transform with 10% brightness reduction on active tap.
- **Secondary / Ghost Button:**
  - Height: 44pt with `rounded-full` or `rounded-xl`.
  - Fill: `#FFFFFF` or `rgba(91, 66, 243, 0.08)`.
  - Text: `#5B42F3` `label-lg`.
  - Border: 1px `rgba(91, 66, 243, 0.15)`.

### Suggested Prompts & Chips
- **Pill Badge:**
  - Height: 36pt, minimum width dynamic to content.
  - Fill: Pure `#FFFFFF` background with `rounded-full`.
  - Border: 1px solid `rgba(17, 24, 39, 0.05)`.
  - Structure: Left accent icon (16×16pt inside a soft tinted circular frame), followed by text in `body-sm` (`#111827`).
  - Behavior: Horizontal scroll row with right edge fade mask.

### Inset Grouped Lists (iOS Native Style)
- **Container:** Pure `#FFFFFF` card with `margin: 16px`, `rounded-2xl`, with hairline separator between cells.
- **Cell Structure:**
  - Height: 54pt min.
  - Leading: 32×32pt rounded squircle icon container with tinted brand background (`#EEF0FB`) and primary icon.
  - Center: Vertical stack of title (`body-lg`) and optional subtitle (`body-sm`, `#6B7280`).
  - Trailing: Navigation chevron (`#9CA3AF`), toggle switch, or action badge.
  - Inset Dividers: 0.5pt `rgba(17, 24, 39, 0.08)` indented 56pt from the left edge (aligning with label start).

### Chat Input Dock
- **Container:** Floating white pill bar anchored above keyboard or bottom safe area.
- **Internal Elements:**
  - Leading: Paperclip / attachment icon button (44×44pt tap area, `#6B7280`).
  - Text Field: Borderless auto-growing input with `body-md` text and `#9CA3AF` placeholder.
  - Trailing: Send action button (36×36pt circle, `#5B42F3` fill, white directional paper plane icon).

### Segmented Controls
- **Track:** 36pt height, `rounded-full`, fill: `#EEF0FB`, internal padding: 3pt.
- **Active Segment:** Elevated white pill with subtle shadow (`0 2px 6px rgba(0,0,0,0.06)`), animated translation transition.
- **Label:** `label-md`, transitioning from `#6B7280` to `#111827` when selected.

### Toggles & Switches
- **Form:** Standard iOS switch proportions (51×31pt) with `rounded-full`.
- **States:** Inactive track `#E5E7EB`, Active track `#5B42F3`, Thumb `#FFFFFF` with standard iOS dual-light drop shadow.

### Metric & Statistic Cards
- **Form:** Elevated white grid item (`rounded-2xl`, 16pt padding).
- **Layout:** Top row with micro-icon badge and category tag (`label-sm`, `#6B7280`), middle hero counter (`headline-lg`), bottom sparkline or trending delta tag (`label-sm`, `#10B981`).
# Design Tokens Reference

This document describes the Design Tokens defined in `css/tokens.css`. All components consume these tokens rather than hard-coded values, which keeps the system consistent and easy to adjust from a single source.

## Color

| Token | Purpose |
|---|---|
| `--color-neutral-0` to `--color-neutral-900` | An 11-step Neutral scale used for surfaces, text, and borders. |
| `--color-accent-500` / `--color-accent-600` | Accent color for links, focus states, and primary interactive emphasis. |
| `--color-surface` / `--color-surface-alt` | Semantic surface colors mapped to the Neutral scale. |
| `--color-text-primary` / `--color-text-secondary` | Semantic text colors for hierarchy. |
| `--color-border` | Default border color for cards, inputs, and dividers. |
| `--color-focus-ring` | Color used for the visible keyboard focus outline. |

## Typography

- `--font-family-base`: System font stack, chosen for performance and native rendering on every platform.
- `--font-size-xs` through `--font-size-3xl`: An eight-step type scale covering captions through hero headings.
- `--font-weight-regular`, `--font-weight-medium`, `--font-weight-semibold`, `--font-weight-bold`: Weight tokens used consistently across headings and UI text.
- `--line-height-tight`, `--line-height-base`, `--line-height-loose`: Line-height tokens for headings, body copy, and relaxed reading contexts.

## Spacing

A single scale (`--space-1` through `--space-9`) drives padding, gaps, and vertical rhythm across every component. Using one scale, rather than arbitrary values, keeps layout density predictable as new components are added.

## Radius, Shadow, and Motion

- `--radius-sm` through `--radius-full`: Radius steps used consistently on buttons, cards, and inputs.
- `--shadow-sm`, `--shadow-md`, `--shadow-lg`: Elevation levels used sparingly to indicate hierarchy or interactive state.
- `--transition-fast`, `--transition-base`: Shared transition timings for hover and focus states. Motion is disabled automatically for users with `prefers-reduced-motion: reduce` set, handled in `css/base.css`.

## Extending the System

To add a new component:

1. Reuse existing tokens before introducing new values.
2. If a new token is genuinely required, add it to `css/tokens.css` with a clear, purpose-based name rather than a value-based name.
3. Keep new components in `css/components.css`, following the existing naming pattern (`.block__element`, `.block--modifier`).

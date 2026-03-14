---
name: motion
description: >
  Motion (formerly Framer Motion) performance optimization and best practices for React animations.
  ALWAYS use this skill when writing, reviewing, or refactoring any React animation code — even
  for seemingly simple tasks like adding a fade-in, hover effect, scroll animation, or gesture.
  Triggers on: motion components, useAnimate, useScroll, useSpring, useMotionValue, useTransform,
  AnimatePresence, layout animations, layoutId, drag gestures, SVG path animations, variants,
  LazyMotion, bundle size concerns, and any mention of "framer-motion" or "motion/react".
  Contains 43 rules across 9 priority categories — consult them before writing animation code.
---

# Motion (formerly Framer Motion) — Best Practices

Comprehensive performance optimization guide for Motion animations in React. 43 rules across 9 categories, prioritized by impact. Use this skill whenever writing or reviewing animation code — even "simple" animations benefit from these patterns.

## Package Import Note

Motion was rebranded from "Framer Motion" to "Motion for React". Both packages work:

```tsx
// Legacy (still supported, most examples use this)
import { motion, AnimatePresence } from "framer-motion"

// New package (preferred for new projects)
import { motion, AnimatePresence } from "motion/react"
```

The npm package names are `framer-motion` and `motion` respectively. All patterns in this skill apply to both.

---

## Rule Categories by Priority

| Priority | Category | Impact | Rule Prefix |
|----------|----------|--------|-------------|
| 1 | Bundle Optimization | CRITICAL | `bundle-` |
| 2 | Re-render Prevention | CRITICAL | `rerender-` |
| 3 | Animation Properties | HIGH | `anim-` |
| 4 | Layout Animations | HIGH | `layout-` |
| 5 | Scroll Animations | MEDIUM-HIGH | `scroll-` |
| 6 | Gesture Optimization | MEDIUM | `gesture-` |
| 7 | Spring & Physics | MEDIUM | `spring-` |
| 8 | SVG & Path Animations | LOW-MEDIUM | `svg-` |
| 9 | Exit Animations | LOW | `exit-` |
| 10 | Global Config | MEDIUM | `config-` |
| 11 | Reorder / Sortable | MEDIUM | `reorder-` |
| 12 | Accessibility | HIGH | `accessibility-` |
| 13 | Performance / Tab Visibility | MEDIUM | `perf-` |

Each rule has a dedicated reference file in project knowledge. Search by rule ID (e.g. `bundle-lazy-motion`) to retrieve detailed explanation and correct/incorrect code examples.

---

## Quick Reference

### 1. Bundle Optimization (CRITICAL)

Apply these first — wrong bundle strategy silently costs 34kb+ on every page load.

| Rule ID | What it prevents |
|---------|-----------------|
| `bundle-lazy-motion` | Using `motion` directly instead of `LazyMotion` + `m` component |
| `bundle-dynamic-features` | Static imports of feature bundles blocking hydration |
| `bundle-dom-animation` | Loading `domMax` when only basic animations are needed |
| `bundle-use-animate-mini` | Pulling in 17kb hybrid bundle for simple imperative animations |
| `bundle-strict-mode` | Silently re-adding full bundle via accidental `motion` imports |

**Decision guide:**
- Basic animations only → `LazyMotion` + `domAnimation` + `m` component
- Need layout/drag/pan → `LazyMotion` + `domMax` + `m` component
- Need strict DX guardrails → add `strict` prop to `LazyMotion`
- Simple imperative-only animations → `useAnimate` from `framer-motion/mini`

### 2. Re-render Prevention (CRITICAL)

Motion values bypass React's render cycle entirely. These rules prevent the most common performance killers.

| Rule ID | What it prevents |
|---------|-----------------|
| `rerender-motion-value` | Using `useState` for animated values (60+ re-renders/sec during drag) |
| `rerender-use-transform` | Using `useEffect` + `setState` to derive animated values |
| `rerender-stable-callbacks` | Inline callbacks breaking memoization on every render |
| `rerender-variants-object` | Inline variant objects creating new references on every render |
| `rerender-animate-prop` | Dynamic objects in `animate` prop restarting animations on re-render |
| `rerender-motion-value-event` | Raw `.on()` / `useEffect` + `setState` to watch motion value changes — use `useMotionValueEvent` |
| `rerender-use-motion-template` | Multi-value subscriptions to build CSS strings — use `useMotionTemplate` |
| `rerender-use-velocity` | Manual timestamp-based velocity calculation — use `useVelocity` |

**Core principle:** If a value updates during animation, it should be a `MotionValue`, not React state.

### 3. Animation Properties (HIGH)

GPU-composited properties run at 60fps even when JS is busy. Paint-triggering properties jank.

| Rule ID | What it prevents |
|---------|-----------------|
| `anim-transform-properties` | Animating `top/left/width/height` instead of `x/y/scale` |
| `anim-opacity-filter` | Animating `backgroundColor/boxShadow` instead of `opacity/filter` |
| `anim-hardware-acceleration` | Main-thread blocking during compositor animations |
| `anim-will-change` | Excessive `willChange` creating unnecessary GPU layers |
| `anim-independent-transforms` | Single `transform` string preventing per-property timing |
| `anim-keyframes-array` | Chained `useAnimation` calls when keyframe arrays suffice |

**GPU-accelerated (always prefer):** `x`, `y`, `scale`, `rotate`, `opacity`, `filter`  
**Paint-triggering (avoid animating):** `backgroundColor`, `boxShadow`, `border`, `width`, `height`

### 4. Layout Animations (HIGH)

Layout animations use FLIP (First-Last-Invert-Play) to animate layout changes via transforms.

| Rule ID | What it prevents |
|---------|-----------------|
| `layout-dependency` | Measuring DOM on every render instead of on specific changes |
| `layout-position-size` | `layout={true}` when only position or only size changes |
| `layout-group` | Independent layout animations causing cascading layout shift |
| `layout-id-shared` | Manual opacity/scale hacks instead of proper shared element transitions |
| `layout-scroll` | Layout animation position errors inside scrollable containers |

**Key rule:** Always wrap shared-element `layoutId` pairs in `AnimatePresence`.

### 5. Scroll Animations (MEDIUM-HIGH)

| Rule ID | What it prevents |
|---------|-----------------|
| `scroll-use-scroll` | Manual scroll listeners and `useState` for scroll-linked animations |
| `scroll-while-in-view` | Using `useScroll` when `whileInView` / `useInView` is all that's needed |
| `scroll-use-spring-smooth` | Jerky scroll-linked motion without spring smoothing |
| `scroll-element-tracking` | Verbose `IntersectionObserver` when `useScroll` target option works |
| `scroll-offset-configuration` | Default offsets producing wrong animation start/end points |
| `scroll-container-ref` | Page-level scroll tracking when container scroll is needed |

**Note:** For simple viewport entry animations (no continuous progress), `whileInView` is lighter than `useScroll`. Use `useScroll` when you need a continuous 0–1 progress value.

### 6. Gesture Optimization (MEDIUM)

| Rule ID | What it prevents |
|---------|-----------------|
| `gesture-while-props` | `onMouseEnter/Leave` + `useState` causing re-renders on gesture |
| `gesture-variants-flow` | Duplicating gesture props on parent and every child |
| `gesture-drag-constraints` | Hardcoded pixel boundaries that break on resize |
| `gesture-drag-elastic` | Hard-boundary drag feeling unnatural |
| `gesture-tap-cancel` | Stuck UI state when user drags off element mid-tap |

### 7. Spring & Physics (MEDIUM)

| Rule ID | What it prevents |
|---------|-----------------|
| `spring-physics-based` | Non-interruptible duration-based animations |
| `spring-damping-ratio` | Infinite oscillation or overdamped sluggishness |
| `spring-mass-inertia` | All elements feeling identical weight |
| `spring-use-spring-hook` | `useEffect` + `MotionValue.set()` for reactive animated values |

**Quick config reference:**
- Snappy UI: `{ stiffness: 400, damping: 30 }`
- Gentle/floaty: `{ stiffness: 100, damping: 15 }`
- Heavy/weighted: `{ mass: 2, stiffness: 200, damping: 25 }`

### 8. SVG & Path Animations (LOW-MEDIUM)

| Rule ID | What it prevents |
|---------|-----------------|
| `svg-path-length` | Manual `strokeDasharray` calculation per path |
| `svg-motion-components` | CSS transforms on SVG with broken transform-origin across browsers |
| `svg-viewbox-animation` | CSS `scale` blurring SVG content on zoom |
| `svg-morph-matching-points` | Glitchy morphing from mismatched point counts |

### 9. Exit Animations (LOW)

| Rule ID | What it prevents |
|---------|-----------------|
| `exit-animate-presence` | Exit animations never running because element unmounts immediately |
| `exit-unique-keys` | Wrong element animating out due to index-based keys |
| `exit-mode-wait` | Entering and exiting elements overlapping during page transitions |

### 10. Global Config (MEDIUM)

| Rule ID | What it prevents |
|---------|-----------------|
| `config-motion-config` | Repeating `transition` props on every component; no central reduced motion policy |

**Key use:** Wrap your app root in `<MotionConfig transition={...} reducedMotion="user">` once. All child motion components inherit it.

### 11. Reorder / Sortable Lists (MEDIUM)

| Rule ID | What it prevents |
|---------|-----------------|
| `reorder-drag-list` | Rebuilding drag + layout + array reorder logic that `Reorder` handles automatically |

**Key pitfall:** `Reorder.Item` z-index only works when `position` is not `static` — always set `position: relative`.

### 12. Accessibility (HIGH)

| Rule ID | What it prevents |
|---------|-----------------|
| `accessibility-reduced-motion` | Ignoring OS reduced motion preferences; motion sickness risk; WCAG non-compliance |

**Quick win:** Add `<MotionConfig reducedMotion="user">` at your app root — one line, blanket coverage.

### 13. Performance / Tab Visibility (MEDIUM)

| Rule ID | What it prevents |
|---------|-----------------|
| `perf-animation-frame` | Raw `requestAnimationFrame` without cleanup; loops burning CPU on hidden tabs |
| `perf-page-in-view` | Video/canvas/animation loops running when the user has switched away |

**Key pattern:** Always pair `useAnimationFrame` with `usePageInView` — pass `undefined` as the callback when `isPageInView` is false to pause the loop.

---

## How to Use This Skill

1. **Identify the animation type** from the table above
2. **Check the relevant category** for applicable rules
3. **Search project knowledge** using the rule ID (e.g. `scroll-while-in-view`) to get the full explanation with correct and incorrect code examples
4. **Apply the highest-priority rules first** — bundle and re-render issues compound across the whole app

> 52 rules total. Reference files are named by rule ID and live in project knowledge. Search by rule ID to retrieve them.

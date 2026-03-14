---
title: Respect Reduced Motion Preferences
impact: HIGH
impactDescription: Prevents motion sickness; required for WCAG 2.1 compliance
tags: accessibility, reduced-motion, useReducedMotion, MotionConfig, a11y
---

## Respect Reduced Motion Preferences

Some users configure their OS to prefer reduced motion — either due to motion sickness, vestibular disorders, or personal preference. Ignoring this setting can cause real harm. Motion provides two complementary APIs to handle this: a site-wide `MotionConfig` option and a per-component `useReducedMotion` hook.

**Incorrect (no reduced motion handling):**

```tsx
import { motion } from "motion/react"

// Large-scale transforms and parallax with no reduced motion check
function HeroSection() {
  const { scrollY } = useScroll()
  const y = useTransform(scrollY, [0, 500], [0, -150])

  return (
    <motion.section
      style={{ y }}
      initial={{ x: -200, opacity: 0 }}
      animate={{ x: 0, opacity: 1 }}
      transition={{ duration: 0.8 }}
    >
      <h1>Welcome</h1>
    </motion.section>
  )
}
```

**Correct — Option 1: Site-wide via MotionConfig (simplest):**

```tsx
import { MotionConfig } from "motion/react"

// Wrap your app root once. Motion automatically disables
// transform and layout animations for users with Reduced Motion on.
// Opacity and backgroundColor animations are preserved.
export function App({ children }: { children: React.ReactNode }) {
  return (
    <MotionConfig reducedMotion="user">
      {children}
    </MotionConfig>
  )
}
```

`reducedMotion` options:
- `"user"` — respects the OS setting (recommended default)
- `"always"` — always reduce motion (useful for testing)
- `"never"` — ignore the setting entirely (default if not set)

**Correct — Option 2: Per-component with `useReducedMotion` (more control):**

```tsx
import { motion, useReducedMotion } from "motion/react"

function HeroSection() {
  const shouldReduceMotion = useReducedMotion()
  const { scrollY } = useScroll()

  // Replace large transforms with opacity for sensitive users
  const y = useTransform(scrollY, [0, 500], [0, -150])

  return (
    <motion.section
      // Swap large x-axis slide for a gentle fade
      initial={{ opacity: 0, x: shouldReduceMotion ? 0 : -200 }}
      animate={{ opacity: 1, x: 0 }}
      transition={{ duration: 0.6 }}
      style={{ y: shouldReduceMotion ? 0 : y }}  // Disable parallax
    >
      <h1>Welcome</h1>
    </motion.section>
  )
}
```

**Correct — disabling autoplay video:**

```tsx
function BackgroundVideo() {
  const shouldReduceMotion = useReducedMotion()

  return (
    <video
      autoPlay={!shouldReduceMotion}
      loop
      muted
      playsInline
      src="/hero.mp4"
    />
  )
}
```

**When to use which approach:**

| Scenario | Approach |
|----------|----------|
| Blanket site-wide policy | `MotionConfig reducedMotion="user"` at the app root |
| Individual component needs bespoke logic | `useReducedMotion()` hook |
| Disable parallax / video autoplay | `useReducedMotion()` hook (not CSS-only) |
| User-controlled setting in your app | Pass `"always"` or `"never"` to `MotionConfig` dynamically |

**What `reducedMotion="user"` disables automatically:**
- All `transform` animations (`x`, `y`, `scale`, `rotate`)
- `layout` animations

**What it preserves:**
- `opacity` transitions
- `backgroundColor`, `color` transitions
- Everything else non-spatial

Reference: [Motion — Accessibility](https://motion.dev/docs/react-accessibility)
Reference: [Motion — MotionConfig](https://motion.dev/docs/react-motion-config)

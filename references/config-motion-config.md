---
title: Use MotionConfig for Global Animation Defaults
impact: MEDIUM
impactDescription: Eliminates repetitive transition props; single place to tune feel of entire app
tags: config, MotionConfig, transition, defaults, reducedMotion, global
---

## Use MotionConfig for Global Animation Defaults

Repeating the same `transition` prop across every `motion` component is noisy and makes tuning your app's animation feel require touching dozens of files. `MotionConfig` lets you set a fallback transition (and other settings) once for all child motion components. Individual components can still override it locally.

**Incorrect (transition repeated on every component):**

```tsx
import { motion } from "motion/react"

// Every component hardcodes the same spring config
function Navbar() {
  return (
    <motion.nav
      initial={{ y: -20, opacity: 0 }}
      animate={{ y: 0, opacity: 1 }}
      transition={{ type: "spring", stiffness: 300, damping: 30 }}  // Repeated
    />
  )
}

function Modal({ isOpen }: { isOpen: boolean }) {
  return (
    <motion.div
      animate={{ scale: isOpen ? 1 : 0.95, opacity: isOpen ? 1 : 0 }}
      transition={{ type: "spring", stiffness: 300, damping: 30 }}  // Repeated again
    />
  )
}

function Tooltip() {
  return (
    <motion.div
      initial={{ opacity: 0, y: 4 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ type: "spring", stiffness: 300, damping: 30 }}  // And again
    />
  )
}
```

**Correct (global default set once via MotionConfig):**

```tsx
import { MotionConfig } from "motion/react"

// Set once at your app root or layout component
export function App({ children }: { children: React.ReactNode }) {
  return (
    <MotionConfig
      transition={{ type: "spring", stiffness: 300, damping: 30 }}
      reducedMotion="user"   // Accessibility: honour OS reduced motion setting
    >
      {children}
    </MotionConfig>
  )
}

// Components are now clean — they inherit the default
function Navbar() {
  return (
    <motion.nav
      initial={{ y: -20, opacity: 0 }}
      animate={{ y: 0, opacity: 1 }}
      // No transition needed — inherits from MotionConfig
    />
  )
}

// Components can still override locally when needed
function Tooltip() {
  return (
    <motion.div
      initial={{ opacity: 0, y: 4 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.15, ease: "easeOut" }}  // Local override
    />
  )
}
```

**Nesting MotionConfig for section-level defaults:**

```tsx
// App-wide spring default
<MotionConfig transition={{ type: "spring", stiffness: 300, damping: 30 }}>
  <Header />
  <main>
    {/* Override just for the data-heavy dashboard section */}
    <MotionConfig transition={{ duration: 0.2, ease: "easeOut" }}>
      <Dashboard />
    </MotionConfig>
  </main>
</MotionConfig>
```

**All MotionConfig props:**

| Prop | Type | Description |
|------|------|-------------|
| `transition` | `Transition` | Fallback transition for all child motion components |
| `reducedMotion` | `"user" \| "always" \| "never"` | Site-wide reduced motion policy |
| `nonce` | `string` | CSP nonce for Motion's generated `<style>` blocks |

**Important:** `MotionConfig` sets a *fallback* — it only applies when a component has no local `transition` prop. Local props always win.

Reference: [Motion — MotionConfig](https://motion.dev/docs/react-motion-config)
Reference: [Motion — Accessibility](https://motion.dev/docs/react-accessibility)

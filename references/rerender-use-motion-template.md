---
title: Use useMotionTemplate to Build CSS Strings from Motion Values
impact: LOW-MEDIUM
impactDescription: Prevents manual multi-value subscriptions for CSS string construction
tags: rerender, useMotionTemplate, motionValue, CSS, filter, transform, template
---

## Use useMotionTemplate to Build CSS Strings from Motion Values

When a CSS value requires combining multiple motion values into a single string (like `filter`, `drop-shadow`, or `clip-path`), manually subscribing to each value and concatenating them in state causes unnecessary re-renders. `useMotionTemplate` creates a derived motion value from a template string — it updates the DOM directly without touching React's render cycle.

**Incorrect (manual subscription to build CSS string):**

```tsx
import { motion, useMotionValue, useSpring } from "motion/react"
import { useState, useEffect } from "react"

function FloatingCard() {
  const mouseX = useMotionValue(0)
  const mouseY = useMotionValue(0)
  const [shadow, setShadow] = useState("0px 0px 20px rgba(0,0,0,0.3)")

  useEffect(() => {
    // Subscribing to two values, causing re-renders to build the string
    const unsubX = mouseX.on("change", (x) => {
      const y = mouseY.get()
      setShadow(`${x}px ${y}px 40px rgba(0,0,0,0.4)`)  // Re-render every frame
    })
    const unsubY = mouseY.on("change", (y) => {
      const x = mouseX.get()
      setShadow(`${x}px ${y}px 40px rgba(0,0,0,0.4)`)  // Re-render every frame
    })
    return () => { unsubX(); unsubY() }
  }, [])

  return (
    <motion.div
      style={{ boxShadow: shadow }}  // React state, triggers re-renders
      onMouseMove={(e) => {
        mouseX.set(e.clientX * 0.02)
        mouseY.set(e.clientY * 0.02)
      }}
    />
  )
}
```

**Correct (useMotionTemplate builds string without re-renders):**

```tsx
import { motion, useMotionValue, useMotionTemplate, useSpring } from "motion/react"

function FloatingCard() {
  const mouseX = useMotionValue(0)
  const mouseY = useMotionValue(0)

  // Template updates the DOM directly — zero React re-renders
  const shadow = useMotionTemplate`${mouseX}px ${mouseY}px 40px rgba(0,0,0,0.4)`

  return (
    <motion.div
      style={{ boxShadow: shadow }}
      onMouseMove={(e) => {
        mouseX.set(e.clientX * 0.02)
        mouseY.set(e.clientY * 0.02)
      }}
    />
  )
}
```

**Common use-cases:**

```tsx
// Dynamic drop-shadow filter
const shadowX = useSpring(0)
const shadowY = useMotionValue(0)
const blur = useMotionValue(20)
const filter = useMotionTemplate`drop-shadow(${shadowX}px ${shadowY}px ${blur}px rgba(0,0,0,0.3))`

return <motion.div style={{ filter }} />
```

```tsx
// Animated gradient position
const gradientX = useMotionValue(50)
const gradientY = useMotionValue(50)
const background = useMotionTemplate`radial-gradient(circle at ${gradientX}% ${gradientY}%, #6366f1, #0f172a)`

return <motion.div style={{ background }} />
```

```tsx
// Animated clip-path reveal
const progress = useMotionValue(0)
const clipPath = useMotionTemplate`inset(0 ${progress}% 0 0)`

return <motion.div style={{ clipPath }} />
```

**Syntax note:** `useMotionTemplate` is a tagged template literal — called without parentheses:

```tsx
// ✅ Correct — tagged template syntax
const filter = useMotionTemplate`blur(${blurValue}px)`

// ❌ Wrong — not a normal function call
const filter = useMotionTemplate(`blur(${blurValue}px)`)
```

Reference: [Motion — useMotionTemplate](https://motion.dev/docs/react-use-motion-template)

---
title: Use whileInView and useInView for Viewport-Triggered Animations
impact: MEDIUM-HIGH
impactDescription: Prevents heavy useScroll overhead for simple enter animations
tags: scroll, whileInView, useInView, viewport, intersection, performance
---

## Use whileInView and useInView for Viewport-Triggered Animations

`useScroll` is powerful but heavyweight — it subscribes to scroll events and computes continuous 0–1 progress values on every frame. When you only need to know *whether* an element is visible (not *how much*), `whileInView` or `useInView` are the right tools. They use `IntersectionObserver` internally, which is free until the element crosses the threshold.

**Incorrect (useScroll overkill for a simple reveal):**

```tsx
import { motion, useScroll, useTransform } from "motion/react"
import { useRef } from "react"

// useScroll fires on every scroll frame even after the card is fully visible
function FeatureCard({ title, description }: CardProps) {
  const ref = useRef<HTMLDivElement>(null)
  const { scrollYProgress } = useScroll({
    target: ref,
    offset: ["0 1", "1 1"]
  })
  const opacity = useTransform(scrollYProgress, [0, 0.3], [0, 1])
  const y = useTransform(scrollYProgress, [0, 0.3], [40, 0])

  return (
    <motion.div ref={ref} style={{ opacity, y }} className="card">
      <h3>{title}</h3>
      <p>{description}</p>
    </motion.div>
  )
}
```

**Correct — Option 1: `whileInView` prop (simplest, declarative):**

```tsx
import { motion } from "motion/react"

function FeatureCard({ title, description }: CardProps) {
  return (
    // Animates in when element enters viewport, back out when it leaves
    <motion.div
      initial={{ opacity: 0, y: 40 }}
      whileInView={{ opacity: 1, y: 0 }}
      viewport={{ once: true }}      // Only animate in once, then stop observing
      transition={{ duration: 0.5 }}
      className="card"
    >
      <h3>{title}</h3>
      <p>{description}</p>
    </motion.div>
  )
}
```

**Correct — Option 2: `useInView` hook (when you need the boolean in logic):**

```tsx
import { motion, useInView } from "motion/react"
import { useRef } from "react"

function AnimatedCounter({ target }: { target: number }) {
  const ref = useRef<HTMLDivElement>(null)
  const isInView = useInView(ref, { once: true })

  // Only start the counter when the element is visible
  useEffect(() => {
    if (isInView) startCounting(target)
  }, [isInView, target])

  return (
    <div ref={ref}>
      <motion.span
        initial={{ opacity: 0 }}
        animate={isInView ? { opacity: 1 } : { opacity: 0 }}
      >
        {count}
      </motion.span>
    </div>
  )
}
```

**`viewport` options for `whileInView`:**

```tsx
<motion.div
  whileInView={{ opacity: 1 }}
  viewport={{
    once: true,           // Stop observing after first entry (most common)
    amount: 0.5,          // Trigger when 50% of element is visible (default: "some")
    margin: "0px 0px -100px 0px",  // Shrink viewport bottom by 100px (early trigger)
    root: containerRef,   // Use a scrollable container instead of window
  }}
/>
```

**`useInView` options:**

```tsx
const isInView = useInView(ref, {
  once: true,             // Return true permanently after first intersection
  amount: "all",          // "some" | "all" | 0–1 threshold
  margin: "-50px",        // Inset the detection zone
  root: scrollableRef,    // Scoped to a container
})
```

**Decision guide — whileInView vs useScroll:**

| Need | Use |
|------|-----|
| Animate in when element enters viewport | `whileInView` |
| Run code when element enters viewport | `useInView` |
| Continuous scroll-linked value (parallax, progress bars) | `useScroll` + `useTransform` |
| Smooth scroll-linked value | `useScroll` + `useSpring` |

Reference: [Motion — whileInView](https://motion.dev/docs/react-gestures#whileinview)
Reference: [Motion — useInView](https://motion.dev/docs/react-use-in-view)

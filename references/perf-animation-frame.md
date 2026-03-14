---
title: Use useAnimationFrame for Per-Frame Loops, Gated by usePageInView
impact: MEDIUM
impactDescription: Prevents burning CPU/battery on hidden tabs; avoids rAF misuse patterns
tags: performance, useAnimationFrame, usePageInView, rAF, loop, animation
---

## Use useAnimationFrame for Per-Frame Loops, Gated by usePageInView

When you need a continuous per-frame update loop — for canvas animations, 3D rotation, custom physics, or time-based effects — the raw `requestAnimationFrame` API requires manual setup, cleanup, and ref management. `useAnimationFrame` handles all of that. The critical pairing: always gate the loop with `usePageInView` so it stops burning CPU and battery when the user switches tabs.

**Incorrect (raw rAF with manual cleanup and no tab visibility check):**

```tsx
import { useEffect, useRef } from "react"

function RotatingCube() {
  const ref = useRef<HTMLDivElement>(null)
  const frameRef = useRef<number>()

  useEffect(() => {
    const loop = (time: number) => {
      if (ref.current) {
        // Keeps running even when user is on a different tab
        ref.current.style.transform = `rotateY(${time * 0.05}deg)`
      }
      frameRef.current = requestAnimationFrame(loop)
    }

    frameRef.current = requestAnimationFrame(loop)

    // Easy to forget cleanup, causing loops to stack up
    return () => {
      if (frameRef.current) cancelAnimationFrame(frameRef.current)
    }
  }, [])

  return <div ref={ref} className="cube" />
}
```

**Correct (useAnimationFrame with usePageInView gate):**

```tsx
import { useAnimationFrame, usePageInView } from "motion/react"
import { useRef } from "react"

function RotatingCube() {
  const ref = useRef<HTMLDivElement>(null)
  const isPageInView = usePageInView()

  // Pass undefined when page is hidden to pause the loop automatically
  useAnimationFrame(isPageInView ? (time) => {
    if (ref.current) {
      ref.current.style.transform = `rotateY(${time * 0.05}deg)`
    }
  } : undefined)

  return <div ref={ref} className="cube" />
}
```

**With motion values (bypasses React entirely):**

```tsx
import { motion, useMotionValue, useAnimationFrame, usePageInView } from "motion/react"

function OrbitingDot() {
  const x = useMotionValue(0)
  const y = useMotionValue(0)
  const isPageInView = usePageInView()

  useAnimationFrame(isPageInView ? (time) => {
    // Update motion values directly — no state, no re-renders
    x.set(Math.cos(time * 0.001) * 80)
    y.set(Math.sin(time * 0.001) * 80)
  } : undefined)

  return <motion.div className="dot" style={{ x, y }} />
}
```

**Callback arguments:**

```tsx
useAnimationFrame((time, delta) => {
  // time  — total ms elapsed since the callback was first registered
  // delta — ms since the last frame (typically ~16ms at 60fps)
  
  // Use delta for frame-rate independent movement
  position += speed * (delta / 1000)  // speed in units/second
})
```

**Why `delta` matters for frame-rate independence:**

```tsx
// ❌ Frame-rate dependent — moves faster on 120fps screens
useAnimationFrame((time) => {
  x.set(x.get() + 2)  // +2px every frame regardless of frame rate
})

// ✅ Frame-rate independent — consistent speed on any display
useAnimationFrame((time, delta) => {
  x.set(x.get() + 120 * (delta / 1000))  // 120px/second on any frame rate
})
```

**Cleanup is automatic:** Unlike raw `requestAnimationFrame`, `useAnimationFrame` cancels the loop when the component unmounts — no manual cleanup needed.

Reference: [Motion — useAnimationFrame](https://motion.dev/docs/react-use-animation-frame)
Reference: [Motion — usePageInView](https://motion.dev/docs/react-use-page-in-view)

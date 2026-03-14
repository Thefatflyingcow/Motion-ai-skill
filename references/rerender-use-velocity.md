---
title: Use useVelocity to Derive Velocity from Motion Values
impact: MEDIUM
impactDescription: Prevents manual velocity calculation with useEffect + timestamps
tags: rerender, useVelocity, motionValue, velocity, drag, physics
---

## Use useVelocity to Derive Velocity from Motion Values

When you need to know how fast a motion value is changing — for example to stretch a dragged element, tilt it based on swipe speed, or trigger effects at a threshold — the instinct is to calculate velocity manually with `useEffect` and timestamps. That approach requires `useState`, runs in the render cycle, and is easy to get wrong. `useVelocity` creates a derived motion value that tracks velocity automatically and updates outside React's render cycle.

**Incorrect (manual velocity calculation with state):**

```tsx
import { motion, useMotionValue } from "motion/react"
import { useState, useEffect, useRef } from "react"

function DraggableCard() {
  const x = useMotionValue(0)
  const [velocity, setVelocity] = useState(0)
  const lastX = useRef(0)
  const lastTime = useRef(Date.now())

  useEffect(() => {
    return x.on("change", (latest) => {
      const now = Date.now()
      const dt = now - lastTime.current
      // Manual calculation — imprecise, causes re-renders, easy to get wrong
      setVelocity((latest - lastX.current) / dt)
      lastX.current = latest
      lastTime.current = now
    })
  }, [x])

  // Scale derived from state — re-renders every frame during drag
  const scale = 1 + Math.abs(velocity) * 0.001

  return (
    <motion.div drag="x" style={{ x, scale }}>
      Drag me
    </motion.div>
  )
}
```

**Correct (useVelocity + useTransform — no re-renders):**

```tsx
import { motion, useMotionValue, useVelocity, useTransform } from "motion/react"

function DraggableCard() {
  const x = useMotionValue(0)
  const xVelocity = useVelocity(x)

  // Map velocity to scale: faster drag = more stretch
  // useTransform clamps by default, { clamp: false } allows values beyond the range
  const scale = useTransform(
    xVelocity,
    [-3000, 0, 3000],
    [1.3, 1, 1.3],
    { clamp: false }
  )

  return (
    <motion.div drag="x" style={{ x, scale }}>
      Drag me
    </motion.div>
  )
}
```

**Tilt card based on drag velocity:**

```tsx
import { motion, useMotionValue, useVelocity, useTransform } from "motion/react"

function TiltCard() {
  const x = useMotionValue(0)
  const xVelocity = useVelocity(x)

  // Negative velocity (moving left) = tilt left, positive = tilt right
  const rotate = useTransform(xVelocity, [-2000, 0, 2000], [-15, 0, 15], {
    clamp: false,
  })

  return (
    <motion.div
      drag="x"
      dragSnapToOrigin
      style={{ x, rotate }}
      className="card"
    >
      Swipe me
    </motion.div>
  )
}
```

**Reading velocity for event-driven logic (useMotionValueEvent):**

```tsx
import { motion, useMotionValue, useVelocity, useMotionValueEvent } from "motion/react"

function SwipeCard({ onFastSwipe }: { onFastSwipe: () => void }) {
  const x = useMotionValue(0)
  const xVelocity = useVelocity(x)

  // Trigger a callback when swipe exceeds a speed threshold
  useMotionValueEvent(xVelocity, "change", (latest) => {
    if (Math.abs(latest) > 1500) {
      onFastSwipe()
    }
  })

  return <motion.div drag="x" style={{ x }} />
}
```

**Chaining useVelocity for acceleration:**

```tsx
const x = useMotionValue(0)
const xVelocity = useVelocity(x)
const xAcceleration = useVelocity(xVelocity)  // Rate of change of velocity
```

**Velocity units:** Values are in pixels per second. A typical drag velocity is in the range of `-3000` to `3000` px/s.

Reference: [Motion — useVelocity](https://motion.dev/docs/react-use-velocity)

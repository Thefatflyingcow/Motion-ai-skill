---
title: Use useMotionValueEvent Instead of useEffect for Motion Value Side Effects
impact: CRITICAL
impactDescription: Prevents re-renders on every animation frame; handles cleanup automatically
tags: rerender, motionValue, useMotionValueEvent, useEffect, events, performance
---

## Use useMotionValueEvent Instead of useEffect for Motion Value Side Effects

Motion values fire events (`change`, `animationStart`, `animationComplete`) outside React's render cycle. When you need to react to these in a component, use `useMotionValueEvent` — it automatically handles subscription and cleanup tied to the component lifecycle. Using `useEffect` + `setState` to watch motion value changes causes re-renders on every animation frame (60+ per second), and raw `.on()` calls inside components risk memory leaks if cleanup is missed.

**Incorrect (useEffect + setState — re-renders every frame):**

```tsx
import { motion, useMotionValue } from "motion/react"
import { useState, useEffect } from "react"

function DragIndicator() {
  const x = useMotionValue(0)
  const [isDraggingRight, setIsDraggingRight] = useState(false)

  useEffect(() => {
    // setState inside a motion value listener = re-render on every frame
    const unsubscribe = x.on("change", (latest) => {
      setIsDraggingRight(latest > 0)  // 60+ re-renders per second while dragging
    })
    return unsubscribe
  }, [x])

  return (
    <motion.div drag="x" style={{ x }}>
      {isDraggingRight ? "Moving right" : "Moving left"}
    </motion.div>
  )
}
```

**Incorrect (raw .on() without useEffect — memory leak):**

```tsx
function DragIndicator() {
  const x = useMotionValue(0)

  // No cleanup — subscription leaks when component unmounts
  x.on("change", (latest) => {
    console.log(latest)
  })
  // ...
}
```

**Correct (useMotionValueEvent — lifecycle-safe, no re-renders):**

```tsx
import { motion, useMotionValue, useMotionValueEvent } from "motion/react"

function DragIndicator() {
  const x = useMotionValue(0)
  const indicatorRef = useRef<HTMLSpanElement>(null)

  // Automatically subscribed on mount, cleaned up on unmount
  useMotionValueEvent(x, "change", (latest) => {
    // Update the DOM directly — no state, no re-renders
    if (indicatorRef.current) {
      indicatorRef.current.textContent = latest > 0 ? "Moving right" : "Moving left"
    }
  })

  return (
    <motion.div drag="x" style={{ x }}>
      <span ref={indicatorRef}>Moving left</span>
    </motion.div>
  )
}
```

**All available events:**

```tsx
// Fires on every value change (60fps during animation)
useMotionValueEvent(x, "change", (latest) => {
  console.log("x is now", latest)
})

// Fires when an animation starts on this value
useMotionValueEvent(x, "animationStart", () => {
  console.log("animation started")
})

// Fires when an animation completes
useMotionValueEvent(x, "animationComplete", () => {
  console.log("animation done")
})
```

**When you DO need setState (intentional re-render):**

Sometimes you genuinely need React to re-render based on a motion value — for example, to switch between two rendered states at a threshold. That's fine, just be aware of the performance cost and throttle if needed:

```tsx
function SwipeToDelete() {
  const x = useMotionValue(0)
  const [showConfirm, setShowConfirm] = useState(false)

  useMotionValueEvent(x, "change", (latest) => {
    // Intentional re-render only at the threshold boundary
    const pastThreshold = latest < -100
    if (pastThreshold !== showConfirm) {
      setShowConfirm(pastThreshold)  // Only fires when crossing threshold, not every frame
    }
  })

  return (
    <motion.div drag="x" style={{ x }}>
      {showConfirm && <DeleteConfirmButton />}
    </motion.div>
  )
}
```

Reference: [Motion — useMotionValueEvent](https://motion.dev/docs/react-use-motion-value-event)
Reference: [Motion — Motion Values](https://motion.dev/docs/react-motion-value)

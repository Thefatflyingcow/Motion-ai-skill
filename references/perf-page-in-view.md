---
title: Pause Animations and Media When the Page is Hidden with usePageInView
impact: MEDIUM
impactDescription: Saves CPU cycles and battery; prevents audio/video playing in background
tags: performance, usePageInView, visibility, tab, battery, autoplay, useAnimationFrame
---

## Pause Animations and Media When the Page is Hidden with usePageInView

When a user switches tabs or minimises the browser, animations, video autoplay, and `useAnimationFrame` loops keep running in the background — burning CPU and draining battery for no user benefit. `usePageInView` returns a boolean that tracks whether the page is the user's active tab, making it trivial to pause anything that doesn't need to run when nobody's watching.

**Incorrect (animations/media run regardless of tab visibility):**

```tsx
import { useAnimationFrame } from "motion/react"
import { useRef, useEffect } from "react"

// Spinning cube burns CPU even when user is on another tab
function BackgroundAnimation() {
  const ref = useRef<HTMLDivElement>(null)

  useAnimationFrame((time) => {
    if (ref.current) {
      ref.current.style.transform = `rotateY(${time * 0.05}deg)`
    }
  })

  return <div ref={ref} className="decorative-cube" />
}

// Video autoplays and keeps running in hidden tabs
function HeroVideo() {
  return <video autoPlay loop muted playsInline src="/hero.mp4" />
}
```

**Correct (everything pauses when tab is hidden):**

```tsx
import { useAnimationFrame, usePageInView } from "motion/react"
import { useRef, useEffect } from "react"

function BackgroundAnimation() {
  const ref = useRef<HTMLDivElement>(null)
  const isPageInView = usePageInView()

  // Passing undefined stops the loop — resumes when user returns to tab
  useAnimationFrame(isPageInView ? (time) => {
    if (ref.current) {
      ref.current.style.transform = `rotateY(${time * 0.05}deg)`
    }
  } : undefined)

  return <div ref={ref} className="decorative-cube" />
}

function HeroVideo() {
  const videoRef = useRef<HTMLVideoElement>(null)
  const isPageInView = usePageInView()

  useEffect(() => {
    const video = videoRef.current
    if (!video) return
    // Play/pause in sync with tab visibility
    isPageInView ? video.play() : video.pause()
  }, [isPageInView])

  return <video ref={videoRef} loop muted playsInline src="/hero.mp4" />
}
```

**Pausing a canvas animation loop:**

```tsx
import { usePageInView } from "motion/react"
import { useEffect, useRef } from "react"

function ParticleCanvas() {
  const canvasRef = useRef<HTMLCanvasElement>(null)
  const frameRef = useRef<number>()
  const isPageInView = usePageInView()

  useEffect(() => {
    if (!isPageInView) {
      // Cancel the rAF loop when tab is hidden
      if (frameRef.current) cancelAnimationFrame(frameRef.current)
      return
    }

    const loop = () => {
      drawParticles(canvasRef.current)
      frameRef.current = requestAnimationFrame(loop)
    }
    frameRef.current = requestAnimationFrame(loop)

    return () => {
      if (frameRef.current) cancelAnimationFrame(frameRef.current)
    }
  }, [isPageInView])

  return <canvas ref={canvasRef} />
}
```

**SSR / initial render behaviour:**

`usePageInView` returns `true` on the server and on initial client render (before a measurement is possible). This means animations start immediately on load as expected — only subsequent tab switches trigger a `false`.

```tsx
const isPageInView = usePageInView()
// Server:         true  ✅ (safe default, no hydration mismatch)
// Initial render: true  ✅ (animations start normally)
// Tab hidden:     false ✅ (pause)
// Tab visible:    true  ✅ (resume)
```

**What to gate with `usePageInView`:**

| Use case | Gate with usePageInView? |
|----------|--------------------------|
| `useAnimationFrame` loops | ✅ Always |
| Video/audio autoplay | ✅ Always |
| Canvas draw loops | ✅ Always |
| Polling / intervals | ✅ Yes |
| CSS animations | ⚠️ Usually not needed — browser pauses them automatically |
| Motion `animate` / `whileHover` | ❌ Not needed — one-shot or gesture-driven |

Reference: [Motion — usePageInView](https://motion.dev/docs/react-use-page-in-view)

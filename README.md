# Motion for React — Claude Skill

A Claude skill containing **52 best-practice rules** for [Motion for React](https://motion.dev) (formerly Framer Motion). When installed, Claude automatically applies these rules whenever you write, review, or refactor React animation code.

## What it does

Instead of Claude guessing at animation patterns, this skill gives it a structured reference covering:

- ⚡ **Bundle optimization** — shave 30kb+ with LazyMotion
- 🔁 **Re-render prevention** — motion values, useTransform, stable callbacks
- 🎨 **GPU-accelerated properties** — what to animate and what to avoid
- 📐 **Layout animations** — FLIP, layoutId, shared element transitions
- 📜 **Scroll animations** — useScroll, whileInView, useInView
- 👆 **Gestures** — whileHover, drag constraints, variants flow
- 🌊 **Spring physics** — damping, mass, interruptible animations
- ✏️ **SVG animations** — pathLength, morphing, viewBox zoom
- 👋 **Exit animations** — AnimatePresence, keys, mode="wait"
- ⚙️ **Global config** — MotionConfig defaults and reducedMotion
- 🔀 **Reorder lists** — drag-to-sort with Reorder.Group/Item
- ♿ **Accessibility** — useReducedMotion, WCAG compliance
- 🔋 **Performance** — useAnimationFrame, usePageInView tab gating

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/Thefatflyingcow/Motion-ai-skill/main/install.sh | bash
```

Or clone and install manually:

```bash
git clone https://github.com/Thefatflyingcow/Motion-ai-skill/.git
cd Motion-ai-skill
bash install.sh
```

The install script places the skill in `~/.claude/skills/motion/` and prints next steps.

## Usage

Once installed, Claude will automatically consult the skill when you:

- Ask it to add animations to a React component
- Review or refactor existing animation code
- Ask about Framer Motion / Motion for React patterns
- Mention `motion`, `useScroll`, `AnimatePresence`, `layoutId`, etc.

No special commands needed — it triggers automatically.

## Rule index

### 1. Bundle Optimization
| Rule | Description |
|------|-------------|
| `bundle-lazy-motion` | Use LazyMotion + m component instead of motion |
| `bundle-dynamic-features` | Dynamically import feature bundles to defer loading |
| `bundle-dom-animation` | Use domAnimation for basic animations (saves 17kb vs domMax) |
| `bundle-use-animate-mini` | Use mini useAnimate for simple imperative cases |
| `bundle-strict-mode` | Enable strict mode to catch accidental motion imports |

### 2. Re-render Prevention
| Rule | Description |
|------|-------------|
| `rerender-motion-value` | Use useMotionValue instead of useState for animated values |
| `rerender-use-transform` | Derive values with useTransform instead of useEffect |
| `rerender-stable-callbacks` | Keep animation callbacks stable with useCallback |
| `rerender-variants-object` | Define variants outside component to avoid new references |
| `rerender-animate-prop` | Use stable animate values (strings) to prevent restarts |
| `rerender-motion-value-event` | Use useMotionValueEvent instead of useEffect + .on() |
| `rerender-use-motion-template` | Use useMotionTemplate to build CSS strings from motion values |
| `rerender-use-velocity` | Use useVelocity instead of manual timestamp velocity calculation |

### 3. Animation Properties
| Rule | Description |
|------|-------------|
| `anim-transform-properties` | Animate x/y/scale instead of top/left/width/height |
| `anim-opacity-filter` | Use opacity/filter instead of backgroundColor/boxShadow |
| `anim-hardware-acceleration` | Keep animations on the compositor thread |
| `anim-will-change` | Use willChange judiciously — Motion promotes layers automatically |
| `anim-independent-transforms` | Animate transforms independently for per-property timing |
| `anim-keyframes-array` | Use keyframe arrays instead of chained useAnimation calls |

### 4. Layout Animations
| Rule | Description |
|------|-------------|
| `layout-dependency` | Use layoutDependency to limit DOM measurements |
| `layout-position-size` | Use layout="position" or "size" when only one dimension changes |
| `layout-group` | Group related layout animations with LayoutGroup |
| `layout-id-shared` | Use layoutId for shared element transitions |
| `layout-scroll` | Add layoutScroll to scrollable ancestors |

### 5. Scroll Animations
| Rule | Description |
|------|-------------|
| `scroll-use-scroll` | Use useScroll for continuous scroll-linked animations |
| `scroll-while-in-view` | Use whileInView/useInView for simple viewport entry triggers |
| `scroll-use-spring-smooth` | Smooth scroll animations with useSpring |
| `scroll-element-tracking` | Track specific elements entering the viewport |
| `scroll-offset-configuration` | Configure scroll offsets for precise animation triggers |
| `scroll-container-ref` | Track scroll within specific containers |

### 6. Gesture Optimization
| Rule | Description |
|------|-------------|
| `gesture-while-props` | Use whileHover/whileTap instead of event handler + state |
| `gesture-variants-flow` | Let gesture variants propagate to children automatically |
| `gesture-drag-constraints` | Use dragConstraints ref for automatic boundaries |
| `gesture-drag-elastic` | Configure dragElastic for natural drag feel |
| `gesture-tap-cancel` | Use onTapCancel for interrupted gesture cleanup |

### 7. Spring & Physics
| Rule | Description |
|------|-------------|
| `spring-physics-based` | Use physics springs for interruptible animations |
| `spring-damping-ratio` | Configure damping to control oscillation |
| `spring-mass-inertia` | Adjust mass for heavier/lighter animation feel |
| `spring-use-spring-hook` | Use useSpring for reactive animated values |

### 8. SVG & Path Animations
| Rule | Description |
|------|-------------|
| `svg-path-length` | Use pathLength for line drawing (no manual calculation) |
| `svg-motion-components` | Use motion.path/circle for correct SVG transform origin |
| `svg-viewbox-animation` | Animate viewBox for crisp vector zoom |
| `svg-morph-matching-points` | Match point counts for smooth path morphing |

### 9. Exit Animations
| Rule | Description |
|------|-------------|
| `exit-animate-presence` | Wrap conditional renders with AnimatePresence |
| `exit-unique-keys` | Provide stable unique keys for AnimatePresence children |
| `exit-mode-wait` | Use mode="wait" for sequential page transitions |

### 10. Global Config
| Rule | Description |
|------|-------------|
| `config-motion-config` | Use MotionConfig for global transition defaults |

### 11. Reorder / Sortable Lists
| Rule | Description |
|------|-------------|
| `reorder-drag-list` | Use Reorder.Group/Item for drag-to-reorder lists |

### 12. Accessibility
| Rule | Description |
|------|-------------|
| `accessibility-reduced-motion` | Respect OS reduced motion with MotionConfig + useReducedMotion |

### 13. Performance / Tab Visibility
| Rule | Description |
|------|-------------|
| `perf-animation-frame` | Use useAnimationFrame with delta for frame-rate independence |
| `perf-page-in-view` | Gate loops and media with usePageInView when tab is hidden |

## Project structure

```
motion/
├── README.md
├── install.sh
├── SKILL.md                          # Main skill file — Claude reads this
└── references/                       # Individual rule files
    ├── accessibility-reduced-motion.md
    ├── anim-hardware-acceleration.md
    ├── anim-independent-transforms.md
    ├── anim-keyframes-array.md
    ├── anim-opacity-filter.md
    ├── anim-transform-properties.md
    ├── anim-will-change.md
    ├── bundle-dom-animation.md
    ├── bundle-dynamic-features.md
    ├── bundle-lazy-motion.md
    ├── bundle-strict-mode.md
    ├── bundle-use-animate-mini.md
    ├── config-motion-config.md
    ├── exit-animate-presence.md
    ├── exit-mode-wait.md
    ├── exit-unique-keys.md
    ├── gesture-drag-constraints.md
    ├── gesture-drag-elastic.md
    ├── gesture-tap-cancel.md
    ├── gesture-variants-flow.md
    ├── gesture-while-props.md
    ├── layout-dependency.md
    ├── layout-group.md
    ├── layout-id-shared.md
    ├── layout-position-size.md
    ├── layout-scroll.md
    ├── perf-animation-frame.md
    ├── perf-page-in-view.md
    ├── reorder-drag-list.md
    ├── rerender-animate-prop.md
    ├── rerender-motion-value-event.md
    ├── rerender-motion-value.md
    ├── rerender-stable-callbacks.md
    ├── rerender-use-motion-template.md
    ├── rerender-use-transform.md
    ├── rerender-use-velocity.md
    ├── rerender-variants-object.md
    ├── scroll-container-ref.md
    ├── scroll-element-tracking.md
    ├── scroll-offset-configuration.md
    ├── scroll-use-scroll.md
    ├── scroll-use-spring-smooth.md
    ├── scroll-while-in-view.md
    ├── spring-damping-ratio.md
    ├── spring-mass-inertia.md
    ├── spring-physics-based.md
    ├── spring-use-spring-hook.md
    ├── svg-morph-matching-points.md
    ├── svg-motion-components.md
    ├── svg-path-length.md
    └── svg-viewbox-animation.md
```

## Contributing

Found a missing pattern or a rule that needs updating? PRs welcome.

Each reference file follows this format:

```markdown
---
title: Short title
impact: HIGH | MEDIUM | LOW
impactDescription: One line on why this matters
tags: comma, separated, tags
---

## Title

Explanation of the problem and solution.

**Incorrect:**
\`\`\`tsx
// bad code
\`\`\`

**Correct:**
\`\`\`tsx
// good code
\`\`\`

Reference: [Motion Docs](https://motion.dev/docs/...)
```

## License

MIT

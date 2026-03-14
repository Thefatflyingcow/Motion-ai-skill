---
title: Use Reorder Components for Drag-to-Reorder Lists
impact: MEDIUM
impactDescription: Avoids rebuilding layout animations + drag logic that Reorder handles automatically
tags: reorder, drag, list, sortable, useDragControls, layout
---

## Use Reorder Components for Drag-to-Reorder Lists

Building drag-to-reorder from scratch with `drag` + `layout` + manual array reordering is complex and error-prone. Motion's `Reorder` components handle layout animations, z-index management, and auto-scroll out of the box. Use them for simple vertical/horizontal reorderable lists.

**Incorrect (manual drag + layout reorder — verbose and fragile):**

```tsx
import { motion } from "motion/react"
import { useState } from "react"

function TodoList({ todos }: { todos: Todo[] }) {
  const [items, setItems] = useState(todos)

  // Manual drag handling, position tracking, and array mutation — lots of code
  return (
    <ul>
      {items.map((item) => (
        <motion.li
          key={item.id}
          layout
          drag="y"
          dragConstraints={{ top: 0, bottom: 0 }}
          onDragEnd={(_, info) => {
            // Manual reorder calculation — easy to get wrong
            const newIndex = Math.round(info.offset.y / ITEM_HEIGHT)
            reorderArray(items, item.id, newIndex)
          }}
        >
          {item.text}
        </motion.li>
      ))}
    </ul>
  )
}
```

**Correct (Reorder components):**

```tsx
import { Reorder } from "motion/react"
import { useState } from "react"

function TodoList({ initialTodos }: { initialTodos: Todo[] }) {
  const [items, setItems] = useState(initialTodos)

  return (
    // Reorder.Group renders as <ul> by default; use `as` prop to change
    <Reorder.Group
      axis="y"
      values={items}
      onReorder={setItems}        // Called with the new order on every drag update
      className="todo-list"
    >
      {items.map((item) => (
        // Each item must receive its value — used for identity tracking
        <Reorder.Item
          key={item.id}
          value={item}
          className="todo-item"
        >
          {item.text}
        </Reorder.Item>
      ))}
    </Reorder.Group>
  )
}
```

**With exit animations (wrap in AnimatePresence):**

```tsx
import { Reorder, AnimatePresence } from "motion/react"

<Reorder.Group axis="y" values={items} onReorder={setItems}>
  <AnimatePresence>
    {items.map((item) => (
      <Reorder.Item
        key={item.id}
        value={item}
        initial={{ opacity: 0, height: 0 }}
        animate={{ opacity: 1, height: "auto" }}
        exit={{ opacity: 0, height: 0 }}
      >
        {item.text}
      </Reorder.Item>
    ))}
  </AnimatePresence>
</Reorder.Group>
```

**Custom drag handle (not the whole item):**

```tsx
import { Reorder, useDragControls } from "motion/react"

function SortableItem({ item }: { item: Todo }) {
  const controls = useDragControls()

  return (
    // dragListener={false} disables default full-item dragging
    <Reorder.Item
      value={item}
      dragListener={false}
      dragControls={controls}
    >
      {/* Only this handle triggers dragging */}
      <div
        className="drag-handle"
        onPointerDown={(e) => controls.start(e)}
      >
        ⠿
      </div>
      <span>{item.text}</span>
    </Reorder.Item>
  )
}
```

**Critical pitfall — z-index on dragged item:**

Reorder automatically sets `z-index` on the currently dragged item so it appears above siblings. This only works when `position` is **not** `static`.

```tsx
// ❌ z-index has no effect with default static positioning
<Reorder.Item value={item} style={{ position: "static" }}>

// ✅ Set position: relative (or absolute) on each item
<Reorder.Item value={item} style={{ position: "relative" }}>
// or via CSS class
<Reorder.Item value={item} className="relative">
```

**When NOT to use Reorder:**

- Multirow grids (use [DnD Kit](https://dndkit.com/))
- Drag between multiple columns (use DnD Kit)
- Drag within a scrollable container with complex nesting (use DnD Kit)

Reference: [Motion — Reorder](https://motion.dev/docs/react-reorder)

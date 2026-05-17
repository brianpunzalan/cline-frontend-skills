# A11y Audit: src/features/Orders

Standard: WCAG 2.1 AA
Date: 2026-05-17

## Summary
- Critical: 2
- High: 4
- Medium: 3
- Low: 1

## Findings

### #1 [CRITICAL] Icon-only filter buttons missing accessible name
File: `src/features/Orders/OrdersToolbar.tsx:34`
WCAG: 4.1.2 (Name, Role, Value)

```tsx
<button onClick={() => setView('list')}><IconList /></button>
<button onClick={() => setView('grid')}><IconGrid /></button>
```

Screen readers announce these as "button" with no name. A user with vision impairment can't determine the purpose.

**Fix:**

```tsx
<IconButton aria-label="List view" icon={<IconList />} onClick={() => setView('list')} />
<IconButton aria-label="Grid view" icon={<IconGrid />} onClick={() => setView('grid')} />
```

### #2 [CRITICAL] Status filter dropdown is a `<div>` with `onClick`
File: `src/features/Orders/StatusFilter.tsx:18`
WCAG: 2.1.1 (Keyboard), 4.1.2 (Name, Role, Value)

```tsx
<div className={styles.dropdown} onClick={toggleOpen}>
  <span>{currentStatus}</span>
  <IconChevron />
</div>
```

Keyboard users cannot operate the dropdown. The component lacks role and state.

**Fix:** Use the DS `<Menu>` primitive (which implements ARIA menubutton pattern):

```tsx
<Menu>
  <Menu.Trigger>
    {currentStatus}
    <IconChevron aria-hidden />
  </Menu.Trigger>
  <Menu.Content>
    {statuses.map((s) => (
      <Menu.Item key={s} onSelect={() => setStatus(s)}>{s}</Menu.Item>
    ))}
  </Menu.Content>
</Menu>
```

### #3 [HIGH] Form errors not associated with inputs
File: `src/features/Orders/OrderAddressForm.tsx:88`
WCAG: 3.3.1 (Error Identification), 4.1.3 (Status Messages)

```tsx
<Field.Input id="zip" {...register('zip')} />
{errors.zip && <div className={styles.error}>{errors.zip.message}</div>}
```

The error renders visually but isn't linked to the input via `aria-describedby`, so screen readers don't announce it as the input is focused.

**Fix:**

```tsx
<Field.Input
  id="zip"
  aria-invalid={!!errors.zip}
  aria-describedby={errors.zip ? 'zip-error' : undefined}
  {...register('zip')}
/>
{errors.zip && <Field.Error id="zip-error">{errors.zip.message}</Field.Error>}
```

### #4 [HIGH] Focus visible suppressed on action buttons
File: `src/features/Orders/OrderActions.tsx:CSS`
WCAG: 2.4.7 (Focus Visible)

```css
.action:focus { outline: none; }
```

No `:focus-visible` replacement. Keyboard users cannot see what's focused.

**Fix:**

```css
.action:focus { outline: none; }
.action:focus-visible {
  outline: 2px solid var(--color-border-focus);
  outline-offset: var(--space-1);
}
```

### #5 [HIGH] Status badge relies on color alone
File: `src/features/Orders/OrderRow.tsx:55`
WCAG: 1.4.1 (Use of Color), 1.3.3 (Sensory Characteristics)

```tsx
<span className={clsx(styles.dot, styles[`dot--${order.status}`])} />
```

A green vs red dot is the only signal of status; users with color vision deficiency cannot distinguish them.

**Fix:** Use the DS `<Badge>` which pairs color with text:

```tsx
<Badge variant={statusToVariant(order.status)}>{statusLabel(order.status)}</Badge>
```

### #6 [HIGH] Bare `<img>` without alt
File: `src/features/Orders/OrderRow.tsx:71`
WCAG: 1.1.1 (Non-text Content)

```tsx
<img src={product.thumbnail} className={styles.thumb} />
```

**Fix:** If the image conveys information, describe it. If decorative (the product name is already adjacent), `alt=""`:

```tsx
<img src={product.thumbnail} alt="" className={styles.thumb} />
```

### #7 [MEDIUM] Heading order skipped
File: `src/features/Orders/OrderDetailPage.tsx:42`
WCAG: 1.3.1 (Info and Relationships)

```tsx
<h1>Order #1234</h1>
<h3>Items</h3>      {/* skipped <h2> */}
<h3>Activity</h3>
```

**Fix:** Use `<h2>` for top-level sections.

### #8 [MEDIUM] Tooltip uses `title` attribute
File: `src/features/Orders/OrderRow.tsx:88`
WCAG: 1.4.13 (Content on Hover or Focus)

```tsx
<span title="Shipped on 2024-03-12">{daysAgo}</span>
```

`title` is inaccessible on touch and inconsistent across browsers.

**Fix:** Use the DS `<Tooltip>`:

```tsx
<Tooltip content={`Shipped on ${formatDate(shippedAt)}`}>
  <span>{daysAgo}</span>
</Tooltip>
```

### #9 [MEDIUM] Modal does not return focus
File: `src/features/Orders/CancelDialog.tsx:55`
WCAG: 2.4.3 (Focus Order)

When the cancel dialog closes, focus is lost (drops to `<body>`).

**Fix:** Use the DS `<Dialog>`, which handles focus return. If not possible, store the trigger ref and call `.focus()` on close.

### #10 [LOW] `autocomplete` missing on form fields
File: `src/features/Orders/OrderAddressForm.tsx`
WCAG: 1.3.5 (Identify Input Purpose)

Add `autoComplete` attributes:
- street: `autoComplete="address-line1"`
- city: `autoComplete="address-level2"`
- state: `autoComplete="address-level1"`
- postal code: `autoComplete="postal-code"`

## Fix recommendation order

1. Resolve the two CRITICAL findings — both block keyboard / screen-reader users.
2. Resolve form-error association and focus visible — affect every interaction.
3. Replace color-only status badge.
4. Add image alt.
5. Address heading order and tooltip.
6. Polish: dialog focus return, autocomplete.

## Estimated effort

- Quick wins (#1, #3, #4, #6, #10): ~1 hour.
- Medium fixes (#2, #5, #8, #9): ~3 hours (each requires reaching for the right DS primitive).
- Test updates: ~2 hours.

Total: half a day to clear blocking + high; another half-day for medium/low.

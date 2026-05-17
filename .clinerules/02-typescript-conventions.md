# TypeScript Conventions

## Compiler settings

`tsconfig.json` for app and package code must include:

```jsonc
{
  "compilerOptions": {
    "strict": true,
    "noUncheckedIndexedAccess": true,
    "noImplicitOverride": true,
    "noFallthroughCasesInSwitch": true,
    "exactOptionalPropertyTypes": true,
    "isolatedModules": true,
    "skipLibCheck": true,
    "moduleResolution": "bundler"
  }
}
```

If a project deviates, document why in the repo README.

## Prop API patterns

### Base prop type

```ts
type ButtonProps = {
  variant?: 'primary' | 'secondary' | 'ghost' | 'danger';
  size?: 'sm' | 'md' | 'lg';
  isLoading?: boolean;
  iconStart?: React.ReactNode;
  iconEnd?: React.ReactNode;
  children: React.ReactNode;
} & Omit<React.ButtonHTMLAttributes<HTMLButtonElement>, 'children'>;
```

- Always intersect with the underlying element's HTML attributes (minus the props you redefine).
- Use **discriminated unions** when prop combinations are mutually exclusive.

```ts
// link vs button — mutually exclusive
type ButtonAsButton = { as?: 'button'; href?: never } & React.ButtonHTMLAttributes<HTMLButtonElement>;
type ButtonAsLink = { as: 'a'; href: string } & React.AnchorHTMLAttributes<HTMLAnchorElement>;
type ButtonProps = ButtonAsButton | ButtonAsLink;
```

### Polymorphic `as`

For components that change their root element (`<Box>`, `<Text>`, `<Heading>`), use the polymorphic pattern:

```ts
type PolymorphicProps<E extends React.ElementType> = {
  as?: E;
  children?: React.ReactNode;
} & Omit<React.ComponentPropsWithoutRef<E>, 'as' | 'children'>;

function Text<E extends React.ElementType = 'span'>({
  as,
  ...rest
}: PolymorphicProps<E>) {
  const Component = as ?? 'span';
  return <Component {...rest} />;
}
```

### Children typing

| Intent | Type |
| --- | --- |
| Any renderable content | `React.ReactNode` |
| Exactly one element | `React.ReactElement` |
| Render prop / function-as-child | `(args: T) => React.ReactNode` |
| Element of specific type | `React.ReactElement<ButtonProps>` |

## Naming

- Types: `PascalCase` (`ButtonProps`, `UserId`)
- Type for hook return: `Use<Name>Result` (`UseDisclosureResult`)
- Branded primitives: `type UserId = string & { __brand: 'UserId' }`
- Booleans: `is<Adjective>`, `has<Noun>`, `can<Verb>`, `should<Verb>` — not `<noun>Status`.
- Handlers: `on<Event>` on the prop, `handle<Event>` on the implementation.

## Generics

- Single-letter generics only when there is one and it's obviously the type of the thing (`T` for one thing, `K`+`V` for map-like).
- Otherwise use descriptive PascalCase (`type Listbox<Option, Value>`).
- Always supply meaningful defaults: `<T = unknown>` beats `<T>` when callers don't always need to specify.

## Forbidden

- `any` in production code. Use `unknown` and narrow, or define the type.
- `as` casts without a narrowing comment explaining why the compiler can't prove it.
- `@ts-ignore` — use `@ts-expect-error` with a comment so it surfaces when the underlying issue is fixed.
- `Function` and `Object` as types — use specific signatures or `Record<string, unknown>`.
- Enums — use string literal unions instead (`type Variant = 'primary' | 'secondary'`). Enums break tree-shaking and add runtime weight.

## Narrowing utilities

Keep a `src/types/` folder with shared utilities:

```ts
export type Prettify<T> = { [K in keyof T]: T[K] } & {};
export type RequireAtLeastOne<T, Keys extends keyof T = keyof T> =
  Pick<T, Exclude<keyof T, Keys>> & { [K in Keys]-?: Required<Pick<T, K>> & Partial<Pick<T, Exclude<Keys, K>>> }[Keys];
export type NonEmptyArray<T> = [T, ...T[]];
```

## When to declare types separately

Inline a type when:
- It's only used once.
- It's small (≤ 5 fields).

Extract a named type when:
- It's reused.
- It's exported from a public API.
- It's a discriminated union.
- It needs JSDoc for consumers.

## JSDoc for public APIs

Every exported component/hook gets a JSDoc block with:

```ts
/**
 * <One-line summary.>
 *
 * @example
 * <Button variant="primary" onClick={handleSave}>Save</Button>
 *
 * @see {@link https://design.yourco.com/?path=/docs/button--docs Storybook}
 */
```

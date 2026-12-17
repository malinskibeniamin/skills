# UI Prototype

Generate **several radically different UI variations** on a single route, switchable from a floating bottom bar. The user flips between variants in the browser, picks one (or steals bits from each), then throws the rest away.

If the question is about logic/state rather than what something looks like -- wrong branch. Use [LOGIC.md](LOGIC.md).

For a question about existing products, load [/ui-research](../ui-research/SKILL.md)
instead of building variants. When research already settled part of the design,
hold it constant and vary the unresolved interaction. For example, keep the same
recent commands and first-use fallback while testing how keyboard selection works.

## When this is the right shape

- "What should this page look like?"
- "I want to see a few options for this dashboard before committing."
- "Try a different layout for the settings screen."
- Any time the user would otherwise spend a day picking between three vague mockups in their head.

## Shareable review prototype

For a clickable PR preview, prefer a lightweight standalone website over requiring the full
app/Electron build or a reviewer to arrange dev state. Import the real app UI components,
fonts, styles, design tokens and theme providers directly, with representative surrounding
app chrome/density. Do not approximate them with lookalike markup. Reuse existing build
support; isolate native IPC, backend/auth and mutations behind labeled synthetic fixtures.
If the components cannot run faithfully on the web without production refactoring, report
the constraint and use real-app captures rather than expanding the shipping diff.

Provide direct links to relevant states and, for unresolved design questions, several
structurally different approaches. Reuse the variant switcher below; it must stay available
in an isolated deployed prototype even with a production-mode web build. Keep prototype
routes/switchers out of production app builds, not out of the review website.

Follow [clickable review prototypes](../pr/SKILL.md#clickable-review-prototypes) for approved
SSO-gated Quick Site deployment, reviewer access, revision freshness and PR placement.
One run/build command, safe fixture data and labeled simulations; no production mutations,
secrets or customer data. Compare relevant themes/states and exercise variant links/reloads.
Website evidence proves only the simulated UI, not Electron/native/backend integration.
Retain the runnable source under the [retention policy](SKILL.md#retention), linked from the
PR/decision context; prototype-only scaffolding stays out of the shippable diff.

## In-app exploration: two sub-shapes -- prefer A

For in-app exploration rather than a shareable review website, a UI prototype is easier to judge when it's **butting up against the rest of the app** -- real header, real sidebar, real data, real density. A throwaway route on its own is a vacuum: every variant looks fine in isolation. Default to sub-shape A whenever there's a plausible existing page to host the variants. Only reach for sub-shape B if the prototype genuinely has no nearby home.

### Sub-shape A -- adjustment to an existing page (preferred)

The route already exists. Variants are rendered **on the same route**, gated by a `?variant=` URL search param. The existing data fetching, params, and auth all stay -- only the rendering swaps. This is the default; pick it unless there's a specific reason not to.

If the prototype is for something that doesn't yet have a page but *would naturally live inside one* (a new section of the dashboard, a new card on the settings screen, a new step in an existing flow) -- that's still sub-shape A. Mount the variants inside the host page.

### Sub-shape B -- a new page (last resort)

Only use this when the thing being prototyped genuinely has no existing page to live inside -- e.g. an entirely new top-level surface, or a flow that can't be embedded anywhere sensible.

Create a **throwaway route** following whatever routing convention the project already uses -- don't invent a new top-level structure. Name it so it's obviously a prototype (e.g. include the word `prototype` in the path or filename). Same `?variant=` pattern.

Before committing to sub-shape B, sanity-check: is there really no existing page this could be embedded in? An empty route hides design problems that a populated one would expose.

In both sub-shapes the floating bottom bar is identical.

## Process

Apply this process within the chosen standalone review website or in-app host.

### 1. State the question and pick N

Default to **3 variants**. More than 5 stops being radically different and starts being noise -- cap there.

Write down the plan in one line, in the prototype's location or a top-of-file comment:

> "Three variants of the settings page, switchable via `?variant=`, on the existing `/settings` route."

This works whether the user is here to push back or not.

### 2. Generate radically different variants

Draft each variant. Hold each one to:

- The page's purpose and the data it has access to.
- The project's component library / styling system (TailwindCSS, shadcn, MUI, plain CSS, whatever).
- A clear exported component name, e.g. `VariantA`, `VariantB`, `VariantC`.
- A named exclusion list when the request gives no design direction. "Avoid a generic look" only swaps one model default for another; name the patterns instead, starting with: cream or off-white background, italic accent words in headings, numbered `01 / 02 / 03` section labels, monospace labels, and pill-shaped buttons. After rendering, add any replacement default you also reject to the list and regenerate.

Variants must be **structurally different** -- different layout, different information hierarchy, different primary affordance, not just different colours. Three slightly-tweaked card grids isn't a UI prototype, it's wallpaper. If two drafts come out too similar, redo one with explicit "do not use a card grid" guidance.

Load only guidance needed by the prototype question: [animate](../animate/SKILL.md)
for motion variants, [gestures](../gestures/SKILL.md) for drag/swipe/sheet variants
with track/release and cancellation behavior, [break-ui](../break-ui/SKILL.md) for realistic
data/layout stress, and [mobile-native](../mobile-native/SKILL.md) for phone-specific
web behavior. Reuse project primitives and tokens; do not add motion or a new library
just to make variants different. Keep the retention policy in [SKILL.md](SKILL.md).

### 3. Wire them together

Create a single switcher component on the route:

```tsx
// pseudo-code -- adapt to the project's framework
const requested = searchParams.get('variant');
const variant = ['A', 'B', 'C'].find((key) => key === requested) ?? 'A';
return (
  <>
    {variant === 'A' && <VariantA {...data} />}
    {variant === 'B' && <VariantB {...data} />}
    {variant === 'C' && <VariantC {...data} />}
    <PrototypeSwitcher variants={['A','B','C']} current={variant} />
  </>
);
```

For sub-shape A (existing page): keep all the existing data fetching above the switcher; only the rendered subtree changes per variant.

For sub-shape B (new page): the throwaway route under `/prototype/<name>` mounts the same switcher.

Missing or unknown variant keys fall back to the first variant, not an empty page.

### 4. Build the floating switcher

A small fixed-position bar at the bottom-centre of the screen with three pieces:

- **Left arrow** -- cycles to the previous variant (wraps around).
- **Variant label** -- shows the current variant key and, if the variant exports a name, that name too. e.g. `B -- Sidebar layout`.
- **Right arrow** -- cycles forward (wraps around).

Behaviour:

- Clicking an arrow updates the URL search param (use the framework's router -- `router.replace` on Next, `navigate` on React Router, etc) so the variant is shareable and reload-stable.
- Keyboard: `<-` and `->` arrow keys also cycle. Don't intercept arrow keys when an `<input>`, `<textarea>`, or `[contenteditable]` is focused.
- Visually distinct from the page (e.g. high-contrast pill, subtle shadow) so it's obviously not part of the design being evaluated.
- Keep out of production app builds using the project's existing environment/build boundary. In an isolated review website, keep the switcher visible even for optimized production builds. App code follows the project's env accessor, not direct `process.env` reads.

Put the switcher in a single shared component so both sub-shapes can reuse it. Locate it wherever shared UI lives in the project.

### 5. Hand it over

Surface the URL (and the `?variant=` keys). The user will flip through whenever they get to it. The interesting feedback is usually **"I want the header from B with the sidebar from C"** -- that's the actual design they want.

### 6. Capture the answer and prototype

Once a variant has won, capture the answer -- which variant and why -- then preserve the full variant set using the retention policy in [SKILL.md](SKILL.md). Fold the winner into production code and remove prototype-only code from the shippable diff:

- **Sub-shape A** -- fold the winner into the existing page; keep losing variants and the switcher only in the retained primary source.
- **Sub-shape B** -- promote the winner to a real route; keep the throwaway route and switcher only in the retained primary source.

Leave a context pointer to the retained artifact on the implementation issue. Variant components and the switcher must not remain in the shippable diff, where they rot and confuse the next reader.

## Anti-patterns

- **Variants that differ only in colour or copy.** That's a tweak, not a prototype. Real variants disagree about structure.
- **Sharing too much code between variants.** A shared `<Header>` is fine; a shared `<Layout>` defeats the point. Each variant should be free to throw out the layout.
- **Wiring variants to real mutations.** Read-only prototypes are fine. If a variant needs to mutate, point it at a stub -- the question is "what should this look like", not "does the backend work".
- **Promoting the prototype directly to production.** The variant code was written under prototype constraints (no tests, minimal error handling). Rewrite it properly when you fold it in.

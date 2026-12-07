# HIBIR Liquid Glass foundation

## Design intent

HIBIR uses Apple's Liquid Glass language for **interface chrome**, not as a blanket card treatment. Glass should feel like a translucent, light-reactive material that samples and refracts the content behind it. It must not be simulated with decorative gradients.

The app already initializes and wraps the UI with `liquid_glass_widgets`. Keep that renderer as the single source of liquid-glass rendering. Do not add a second glass package or replace package components with hand-built gradient/blur imitations.

## Material hierarchy

| Layer | Treatment | Examples |
| --- | --- | --- |
| Floating chrome | Liquid Glass renderer | Bottom navigation, floating actions, app-bar controls, menus, popovers |
| Modal chrome | Liquid Glass renderer | Feature sheets, date pickers, dialogs and contextual overlays |
| Clinical content | Solid, high-contrast surfaces | Calculator inputs/results, patient observations, drug details, protocol text, tables and long-form reference content |
| Status | Semantic solid colors | Critical alerts, contraindications, validation errors and safety warnings |

Do not put interactive refractive glass controls inside another refractive glass container. Avoid glass-on-glass nesting and avoid applying strong blur to dense scrolling lists.

## Shared theme contract

`HibirGlassTheme` is registered as a Flutter `ThemeExtension` in both `AppTheme.lightTheme` and `AppTheme.darkTheme`. Retrieve it with:

```dart
final glass = Theme.of(context).extension<HibirGlassTheme>()!;
```

It centralizes neutral surface tint, edge/inner highlights, shadow, blur strengths, chrome/control radii, minimum touch size and motion duration. Future shared components should consume these tokens rather than hard-code their own material values.

## Interaction and accessibility

- Preserve at least 44 logical pixels of interactive target size; HIBIR's baseline is 48.
- Keep labels and icons legible over both light and dark backdrops.
- Respect system Reduce Motion, Reduce Transparency and increased-contrast preferences through the Liquid Glass package and provide a solid fallback where transparency is reduced.
- Use spring-like, restrained motion for selection and presentation; avoid perpetual shimmer or decorative animation.
- Glass is not a substitute for semantic state. Warnings and selected states must remain understandable without color or translucency.

## Performance and platform behavior

- Keep shader initialization before the first app frame and keep the existing adaptive-quality wrapper.
- Prefer package-provided glass components and shared backdrop scopes for floating chrome.
- Use solid surfaces for dense content to limit overdraw and preserve readability.
- Verify iOS on a physical device or simulator with Impeller; also inspect Android and web/desktop fallbacks. Flutter cannot guarantee pixel-identical native SwiftUI rendering on every platform.

## Implementation sequence

This foundation is the shared token and policy layer. Subsequent phases will migrate navigation, sheets, reusable controls and screen-level patterns to the package's native glass components, then verify the full screen inventory. Do not mass-replace every `Card` with a glass surface.


## Reusable Flutter components

The first shared components live in `lib/widgets/hibir_glass_components.dart`:

- `HibirGlassSurface`: standalone `GlassContainer` for non-interactive floating chrome. It creates its own rendering layer, so it can be used outside an existing glass group.
- `HibirGlassActionButton`: standalone `GlassButton.custom` with a semantic label, enabled state and a minimum 48pt hit target. The package owns the optical surface and touch physics.

Example:

```dart
HibirGlassActionButton(
  label: 'Open tools',
  tooltip: 'Open tools menu',
  icon: const Icon(Icons.grid_view_rounded),
  onPressed: openTools,
)
```

Do not put `HibirGlassActionButton` inside `HibirGlassSurface`. Use the action button on its own; use the surface only to group ordinary, non-glass content. The package's own component surface must remain free to refract the backdrop.


## Renderer configuration

`HibirApp` now installs the package's `GlassTheme` in `MaterialApp.builder`. It preserves the package's light/dark optical defaults (including refraction, specular lighting and chromatic behavior), while applying HIBIR's restrained neutral tint, blur, shared chrome radius and semantic interaction glow colors. The light tint is intentionally subtle (12% white); dark tint is 8% white. Blur remains restrained to avoid turning Liquid Glass into an opaque frosted panel.

The package's own brightness resolution continues to follow the active Material theme. Its automatic adaptive quality and accessibility behavior remain enabled by the existing `LiquidGlassWidgets.wrap` setup.

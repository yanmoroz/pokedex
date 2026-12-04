# Pokédex — SwiftUI portfolio app

A Pokédex client for [PokeAPI](https://pokeapi.co/docs/v2) built as a GitHub portfolio project.
The goal is not just a working app but a showcase of production-grade iOS engineering:
clean modular architecture, modern Swift concurrency, offline support, tests and CI.
Code quality and clarity matter more than feature count.

## Tech stack & constraints

- **iOS 17+**, Xcode 26+, **Swift 6** language mode with strict concurrency checking (complete).
- **SwiftUI** only. No UIKit unless there is no SwiftUI alternative.
- **Architecture: MVVM** with the Observation framework (`@Observable`). ViewModels are `@MainActor final class`.
- **Persistence: SwiftData** (team only). Network responses cached via `URLCache` + an in-memory `actor` cache.
- **Testing: Swift Testing** (`import Testing`, `@Test`, `#expect`). No XCTest for new tests.
- **No third-party dependencies** in v1. Networking, image loading and caching are written by hand — this is part of the showcase.
- Navigation: `NavigationStack` with a typed route enum; root is a `TabView` (Pokédex, Team).
- Optional iOS 18 features (e.g. zoom navigation transition) only behind `#available` checks.

## Project structure

App target stays thin; all logic lives in a local Swift package `Packages/`:

```
PokedexApp/                 # App target: @main, DI composition root, TabView
Packages/
  PokeAPI/                  # API client protocol + URLSession impl, DTOs, endpoints, mapping to domain
  Persistence/              # SwiftData models + TeamRepository
  DesignSystem/             # Type colors, TypeBadge, ArtworkView, StatBar, spacing/typography tokens
  Features/
    Pokedex/                # List screen: grid, pagination, search, type filter
    Detail/                 # Detail screen: stats, evolution chain, add to team
    Team/                   # Team screen + type coverage analysis
docs/
  design/                   # Exported mockups of the 3 screens (source of truth for UI)
```

Rules:
- Features depend on `PokeAPI` / `Persistence` **protocols**, never on concrete implementations.
- Features never import each other. Cross-feature navigation goes through routes defined in the app target.
- DTOs (`Decodable`, mirror the API) are separate from domain models (what the UI uses). Map in `PokeAPI`.
- Domain models are `Sendable` structs.

## Screens

Mockups are in `docs/design/`. Match them closely.

### 1. Pokédex (list)
- Large title "Pokédex", total count, search field, horizontal type-filter chips, 2-column grid of cards.
- Card: number (`#025`), artwork, name, type badges; card background = pale tint of the primary type.
- Infinite scroll, page size 30. States: loading, error with retry, empty search result.
- Tapping a card pushes Detail.

### 2. Detail
- Colored header (primary type tint): back, number, favourite, artwork, name, type badges.
- White sheet: height / weight / ability; **Base stats** as animated horizontal bars; **Evolution chain** (tap a stage → push its Detail); primary button **Add to Team**.
- Loads 2–3 requests in parallel with `async let`.

### 3. My Team
- Up to 6 members, persisted with SwiftData, works offline. Edit mode: delete + reorder.
- Empty slots shown dashed with "Add Pokémon" (switches to Pokédex tab).
- **Type coverage** card: types the team is weak to, with counts (e.g. "Ground ×2"), and a hint which type would cover the gap.

## PokeAPI notes (important)

Base URL: `https://pokeapi.co/api/v2`. No auth. Be a good citizen: cache aggressively, never prefetch everything.

- **List**: `GET /pokemon?limit=30&offset=N` returns only `name` + `url`.
  Extract the id from the URL (`.../pokemon/25/` → `25`). **Do NOT fetch details per card** (N+1).
- **Artwork from id, no request needed**:
  `https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/{id}.png`
- **Types on list cards**: not in the list response. Fetch details lazily for visible cells only (with cache + cancellation on disappear), or show types only after detail is cached. Document the chosen trade-off in the README.
- **Search**: no search endpoint. Load all names once (`/pokemon?limit=2000`), cache, filter locally with debounce (~300 ms). Match by name prefix/contains and by number.
- **Type filter**: `GET /type/{name}` → `pokemon[].pokemon.{name,url}`.
- **Detail**: `GET /pokemon/{id}` (stats, types, height in decimetres, weight in hectograms — convert!).
- **Species**: `GET /pokemon-species/{id}` → `flavor_text_entries` (filter by language `en`, strip `\n` and `\f`), `evolution_chain.url`.
- **Evolution**: `GET /evolution-chain/{id}` → recursive `chain { species, evolves_to[], evolution_details[] }`. Flatten into stages; show `min_level` when present. Handle branching (e.g. Eevee) gracefully.
- **Type effectiveness**: `GET /type/{name}` → `damage_relations` (`double_damage_from`, `half_damage_from`, `no_damage_from`). For dual types multiply multipliers. A member is weak to a type if the combined multiplier > 1.

## Design tokens

Use these for type colors (badge = solid with white text, card/header = pale tint). Text must keep ≥ 4.5:1 contrast.

| Type | Badge | Tint |
|---|---|---|
| Grass | `#2E7D32` | `#E4F2E6` |
| Poison | `#7E3FA0` | `#F1E6F7` |
| Fire | `#C2410C` | `#FCEADF` |
| Water | `#1D4ED8` | `#E2ECFB` |
| Electric | `#7A5C00` | `#FFF3CC` |
| Normal | `#5F6368` | `#ECEDF0` |
| Fairy | `#B0306A` | `#FBE7F0` |

Add the remaining 11 types in the same style. Background `#F4F5F7`, primary text `#15171A`, secondary `#5F6368`, accent `#1D4ED8`. Corner radius 18 for cards, 999 for chips/badges. Touch targets ≥ 44 pt. Support Dynamic Type and Dark Mode.

## Code conventions

- Prefer `async/await`; no Combine, no completion handlers.
- Cancel in-flight work when views disappear (`.task {}` / `.task(id:)`).
- Errors: typed domain errors mapped to user-friendly messages in the ViewModel.
- Dependency injection via initializers; a small `AppEnvironment` in the app target wires real implementations.
- Every ViewModel and pure logic (mapping, evolution flattening, type coverage) has unit tests with a mock API client.
- Previews for every screen using mock data (`#Preview`).
- Keep files small; one type per file for public types.
- SwiftLint config in repo root; code must pass it.

## CI

GitHub Actions on push/PR to `main`: build, run tests, SwiftLint. Add badges to README.

## How to work in this repo (for the agent)

- Plan before large changes; implement in small, reviewable steps and build after each step.
- Don't add dependencies or change minimum iOS version without asking.
- Don't hand-edit `project.pbxproj` when a change can live in the Swift package instead.
- When unsure about API response shape, check the PokeAPI docs rather than guessing.
- Keep README in sync: screenshots, architecture diagram, key decisions and trade-offs.

## Roadmap

1. Skeleton: package modules, API client + DTOs + mapping, DI, TabView shell, CI.
2. Pokédex screen: pagination, artwork loading/cache, search, type filter.
3. Detail screen: stats, species text, evolution chain.
4. Team screen: SwiftData, edit mode, type coverage.
5. Polish: zoom transition (iOS 18), widget "Pokémon of the day", README with GIFs.

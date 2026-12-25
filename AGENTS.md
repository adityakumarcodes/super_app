# AGENTS.md

Strict engineering rules for the **super_app** monorepo:

- **`aloha/`** — NestJS 11 backend (Prisma 7, Supabase Postgres & Storage, Better Auth, Resend)
- **`belle/`** — React 19 + Vite 8 web frontend (TypeScript, TanStack Router/Query, Tailwind CSS v4, Editor.js)
- **`milo/`** — Flutter mobile/web app (BLoC/Cubit, GoRouter, `material_ui`, `material_3_expressive`, Widgetbook)

---

## Global Rules (All Apps)

- **Workspace package manager:** Use `pnpm` for Node/TypeScript projects (`pnpm --filter aloha ...`, `pnpm --filter belle ...`). Do not introduce `npm` or `yarn` lockfiles.
- **Keep changes minimal & focused:** Do not refactor unrelated code, rename public APIs unnecessarily, or touch generated files by hand (`aloha/src/generated/**`, `belle/src/routeTree.gen.ts`).
- **API & Auth contract:**
  - All backend routes are served under the `/api` global prefix (`aloha/src/main.ts`).
  - Cross-origin web requests rely on `credentials: true` and Better Auth `trustedOrigins`. Whenever changing origins/ports, keep `aloha/src/main.ts` CORS and `aloha/src/auth/auth.ts` `trustedOrigins` in sync (default `FRONTEND_PORT=5173`, `BACKEND_PORT=3000`).
  - Cross-site cookies require `sameSite: 'none'`, `secure: true`, `httpOnly: true`. Do not weaken cookie security attributes.
- **Secrets & env vars:** Never commit `.env` files, API keys, database URLs, or Supabase secret keys. Use `@nestjs/config` in `aloha`, `VITE_`-prefixed vars in `belle`, and `--dart-define=API_BASE_URL=...` in `milo`.
- **Notes data format:** Both `belle` and `milo` share the Editor.js block contract owned by `aloha/src/notes/notes.format.ts`. Active rows use `status = 'A'` and deleted rows are soft-deleted with `status = 'D'`. Always preserve soft-delete semantics and keep note formatting consistent across all three apps.
- **Verification before finishing:** Run the relevant lint, analyze, build, and test commands for every app you touch.

- **Aloha** (NestJS backend)
  - NestJS with Prisma ORM.
  - Better Auth for authentication, integrated with NestJS using `@thallesp/nestjs-better-auth`.
  - Supabase PostgreSQL for database storage.
  - Notes remain in `notes_page` and `notes_block`; user-owned folders are
    stored in `notes_folder` and referenced by an optional `folderId`.
  - Deleted notes and blocks are retained with `status = 'D'`; active rows
    use `status = 'A'`.
  - Supabase Storage for file and image storage.
  - Environment variables managed through `@nestjs/config`.
    - DATABASE_URL=?
    - DIRECT_URL=?
    - SUPABASE_URL=?
    - SUPABASE_SECRET_KEY=?
    - BETTER_AUTH_SECRET=?
    - BETTER_AUTH_URL=frontend_url
    - BACKEND_PORT=3000
    - FRONTEND_PORT=5173
    - RESEND_API_KEY=?

- **Belle** (Web frontend)
  - Vite + React (TSX) app in `belle/`
  - Communicates with Aloha through its API.
  - Uses `VITE_`-prefixed environment variables.
    - VITE_FRONTEND_PORT=5173
    - VITE_BACKEND_PORT=3000

- **Milo** (Mobile application)
  - Built with Flutter.
  - Communicates with Aloha through its API.

---

## Milo (`milo/` — Flutter)

- **Architecture:**
  - Feature-first layout under `lib/features/<feature>/{cubit,data,screens,widgets}/`.
  - App chrome/routing in `lib/app/`, shared cross-feature primitives in `lib/shared/`, infrastructure/config/theme in `lib/core/`.
- **State management:** Use **BLoC/Cubit** (`flutter_bloc`). Keep business logic, API calls, and persistence in Cubits/repositories/services — never inside `build()`.
- **UI & Theming:**
  - Always import **`package:material_ui/material_ui.dart`**, **not** `package:flutter/material.dart` (deprecated in Flutter 3.47+/3.50+).
  - Reuse `AppTheme` (`lib/core/theme/app_theme.dart`) for Material 3 `ThemeData`, `defaultSeedColor`, and `accentColors`. Do not hardcode light/dark colors; use `Theme.of(context).colorScheme` and `textTheme` so both Light and Dark modes stay legible.
  - Reuse existing `material_3_expressive` and `lib/shared/widgets/` components instead of duplicating widgets.
- **Routing:** Use typed routes from `lib/app/routes.dart` with `GoRouter` (`lib/app/router.dart`). Preserve auth redirects and `_AppShell` branch back-navigation history (`home -> ... -> exit`).
- **Config:** Read API URLs from `AppConfig` (`lib/core/config/app_config.dart`). Pass `--dart-define=API_BASE_URL=http://localhost:3000/api` for local backend dev and `--web-port=5173` for Flutter Web when matching `FRONTEND_PORT`.
- **Widgetbook:**
  - Entry point lives separately at `lib/widgetbook.dart` (do not import `package:widgetbook/widgetbook.dart` from `lib/main.dart`).
  - Keep **foundations & common/shared widgets** under `UI` (`UI / Foundations`, `UI / Widgets`).
  - Keep **screen/feature-specific widgets** under `Features` (`Auth`, `Home`, `Chat`, `Notes`, `Shop`, `Settings`).
  - Reuse real production widgets and `AppTheme` with zero duplication; use realistic sample data and cover light/dark themes, variants, states, and knobs.
  - Update `lib/widgetbook/` and `test/widgetbook_test.dart` when adding or changing reusable widgets.
- **Commands:**
  ```bash
  cd milo
  dart format lib test
  flutter analyze
  flutter test test/widgetbook_test.dart
  flutter run -d chrome --web-port=5173 --dart-define=API_BASE_URL=http://localhost:3000/api
  flutter run -d chrome -t lib/widgetbook.dart
  ```

---

## Belle (`belle/` — React + Vite)

- **Architecture:**
  - File-based routing in `src/routes/` (auth-gated routes under `src/routes/_authenticated/`). Never hand-edit `src/routeTree.gen.ts` — it is generated by `@tanstack/router-plugin`.
  - Shared UI components in `src/components/`, API helpers & utilities in `src/utils/`, editor config in `src/constants/`.
- **Data & Auth:**
  - Use `@tanstack/react-query` for server state and caching; invalidate affected queries on mutations.
  - Use `src/utils/auth-client.ts` (Better Auth client) and `src/utils/redirectIfAuthenticated.ts` for auth flows.
  - Use `src/utils/notesApi.ts` and `src/utils/storageApi.ts` instead of scattering raw `fetch` calls across components.
- **Styling & Components:**
  - Use Tailwind CSS v4 (`src/index.css`) and existing primitives (`SurfaceCard`, `IconButton`, `Spinner`, `Skeleton`, `QuantityStepper`, `ErrorBoundary`).
  - Use `lucide-react` for icons and `radix-ui` primitives for accessible interactive controls.
- **Forms & Errors:** Use `react-hook-form` for complex forms and wrap route/feature boundaries with `ErrorBoundary`.
- **Commands:**
  ```bash
  pnpm --filter belle dev
  pnpm --filter belle lint
  pnpm --filter belle build
  ```

---

## Aloha (`aloha/` — NestJS + Prisma)

- **Architecture:**
  - Feature modules under `src/<module>/` (`auth`, `email`, `notes`, `prisma`, `storage`, `wotd`) with clear separation: controller (HTTP/DTO validation) → service (business logic) → Prisma/Supabase.
  - Register new modules in `src/app.module.ts`.
- **Database (Prisma 7):**
  - Schema lives in `prisma/schema.prisma`; generated client output is in `src/generated/prisma/` (never edit generated files manually).
  - Run migrations rather than mutating production tables directly.
  - Respect soft-delete rules (`status = 'A'` active, `status = 'D'` deleted) and always scope queries by authenticated user ownership.
- **Auth & Security:**
  - Better Auth integration is handled via `@thallesp/nestjs-better-auth` and `src/auth/auth.ts`.
  - `NestFactory.create(AppModule, { bodyParser: false })` is intentional for Better Auth — do not remove `bodyParser: false`.
  - Keep `rejectEmailAlias` and OTP verification logic intact in `src/auth/auth.ts` unless explicitly asked to change auth rules.
  - Keep CORS (`src/main.ts`) and `trustedOrigins` (`src/auth/auth.ts`) aligned.
- **Storage:** When deleting files/images referenced by notes or profiles, delete the corresponding object from Supabase Storage as well (`src/storage/storage.service.ts`).
- **Testing & Code Quality:**
  - Add/update Jest unit tests (`*.spec.ts`) alongside services and formatters (e.g., `notes.format.spec.ts`, `notes.service.spec.ts`).
  - Keep DTOs in `*.dto.ts` and pure transformation logic in dedicated helpers like `notes.format.ts`.
- **Commands:**
  ```bash
  pnpm --filter aloha start:dev
  pnpm --filter aloha build
  pnpm --filter aloha lint
  pnpm --filter aloha test
  pnpm --filter aloha test:e2e
  ```

# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
pnpm dev          # Start dev server at http://localhost:5173
pnpm build        # Production build
pnpm test         # Run all tests (Vitest)
pnpm test:watch   # Run tests in watch mode
pnpm typecheck    # Type-check (react-router typegen + tsc)

pnpm db:migrate   # Apply migrations from ./drizzle/
pnpm db:generate  # Generate new migration files from schema changes
pnpm db:seed      # Seed the database (scripts/seed.ts)
```

Run a single test file:
```bash
pnpm vitest run app/services/courseService.test.ts
```

Lesson navigation (resets local branch to upstream checkpoint):
```bash
pnpm reset <commit-label>    # e.g. pnpm reset 03.04.01
pnpm cherry-pick <commit>    # Apply a solution commit on top of current state
```

## Architecture

**Framework:** React Router v7 with SSR (file-based routes in `app/routes/`, registered in `app/routes.ts`). The layout shell `routes/layout.app.tsx` wraps all authenticated routes via the `layout()` helper.

**Database:** SQLite (`data.db`) accessed through Drizzle ORM. The single connection is in `app/db/index.ts` (WAL mode, foreign keys on). Schema lives in `app/db/schema.ts`. Migrations are in `./drizzle/` and managed by `drizzle-kit`.

**Service layer:** All DB queries go through `app/services/*Service.ts` files — never query the DB directly from routes. Services use positional function parameters (not object bags).

**Auth / session:** Cookie-based session via React Router's `createCookieSessionStorage` (`app/lib/session.ts`). `getCurrentUserId` returns `number | null`. No passwords — the dev UI (`components/dev-ui.tsx`) provides a user-switcher via `api/switch-user`.

**PPP (Purchasing Power Parity):** Country resolution in `app/lib/country.server.ts` (priority: dev session override → Cloudflare `CF-IPCountry` header → ip-api.com fallback). Discount tiers defined in `app/lib/ppp.ts`.

**Markdown rendering:** `app/lib/markdown.server.ts` uses `marked` + `shiki` (singleton highlighter, `github-dark` theme).

**UI components:** shadcn/ui primitives in `app/components/ui/`. Tailwind CSS v4. `sonner` for toasts.

## Testing

Tests use Vitest with `globals: true`. Services are tested with an in-memory SQLite database:

- `app/test/setup.ts` exports `createTestDb()` (runs migrations against `:memory:`) and `seedBaseData()`.
- Tests mock `~/db` via `vi.mock("~/db", () => ({ get db() { return testDb; } }))` — this must be declared before importing the service under test.
- Test files live alongside their service: `app/services/courseService.test.ts`, etc.

## Enums and Types

Core enums from `app/db/schema.ts`:
- `UserRole`: `student | instructor | admin`
- `CourseStatus`: `draft | published | archived`
- `LessonProgressStatus`: `not_started | in_progress | completed`
- `QuestionType`: `multiple_choice | true_false`
- `TeamMemberRole`: `admin | member`
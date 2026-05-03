# Project Overview

This is a SvelteKit application configured for deployment on Google Cloud Run. The project follows a strict test-driven development (TDD) approach where all features begin as Playwright end-to-end tests before implementation.

## Technology Stack

### Core Framework
- **SvelteKit**: Full-stack framework with TypeScript
- **TypeScript**: Strongly typed JavaScript
- **Node Adapter**: SvelteKit adapter for Node.js deployment on Google Cloud Run

### Styling
- **Tailwind CSS**: Utility-first CSS framework
  - Typography plugin
  - Forms plugin

### Database & ORM
- **Drizzle ORM**: TypeScript ORM for PostgreSQL
- **Neon**: Serverless PostgreSQL database
- **Neon Local Connect Extension**: VS Code extension for local development with branch-based workflows

### Authentication
- **Lucia**: Authentication library
- **Google OAuth**: Primary authentication provider

### Internationalization
- **Paraglide**: i18n library supporting:
  - English (en)
  - Vietnamese (vi)

### Testing
- **Playwright**: End-to-end testing (PRIMARY - all features start here)
- **Vitest**: Unit and component testing

### Development Tools
- **ESLint**: Code linting
- **Prettier**: Code formatting
- **Storybook**: Component development and documentation
- **devtools-json**: Development utilities
- **Rancher Desktop**: Docker Desktop alternative for running containers locally

## Development Philosophy

### Test-Driven Development (TDD)

**CRITICAL: All features MUST follow this workflow:**

1. **Start with E2E Tests (Playwright)**
   - Write Playwright tests first that describe the complete user journey
   - Tests should fail initially (red phase)
   - These tests define the feature's acceptance criteria

2. **Implement Features**
   - Write minimal code to make Playwright tests pass
   - Focus on making tests green, not perfection

3. **Add Unit Tests (As Architecture Emerges)**
   - Once patterns and architectures become clear, add Vitest unit tests
   - Test individual functions, utilities, and components in isolation
   - Refactor with confidence knowing E2E tests catch regressions

4. **Refactor**
   - Improve code quality while keeping all tests green
   - Use Storybook for component development and visual testing

### Testing Priority
1. Playwright (E2E) - ALWAYS FIRST
2. Vitest (Unit/Component) - After architecture emerges
3. Storybook - For component documentation and visual testing

## Project Structure

```
/
├── src/
│   ├── lib/
│   │   ├── components/     # Svelte components
│   │   ├── server/         # Server-only code
│   │   │   ├── db/         # Drizzle schema and queries
│   │   │   └── auth/       # Lucia authentication setup
│   │   ├── utils/          # Shared utilities
│   │   └── i18n/           # Paraglide translations
│   ├── routes/             # SvelteKit routes
│   └── app.html            # HTML template
├── tests/
│   ├── e2e/                # Playwright E2E tests (START HERE)
│   └── unit/               # Vitest unit tests (add later)
├── stories/                # Storybook stories
├── drizzle/                # Drizzle migrations
└── messages/               # Paraglide translation files
    ├── en.json
    └── vi.json
```

## Development Workflow

### Adding a New Feature

1. **Write Playwright Test First**
   ```bash
   # Create test file in tests/e2e/
   # Example: tests/e2e/user-authentication.spec.ts
   ```

2. **Run Test (Should Fail)**
   ```bash
   pnpm run test:e2e
   ```

3. **Implement Feature**
   - Create necessary routes in `src/routes/`
   - Add components in `src/lib/components/`
   - Add server logic in `src/lib/server/`
   - Add database queries/schema in `src/lib/server/db/`

4. **Run Test Again (Should Pass)**
   ```bash
   pnpm run test:e2e
   ```

5. **Add Unit Tests (If Needed)**
   - Test complex utilities, functions, or components
   ```bash
   pnpm run test:unit
   ```

6. **Create Storybook Story (For UI Components)**
   ```bash
   pnpm run storybook
   ```

## Key Commands

```bash
# Development
pnpm run dev              # Start dev server (auto-runs Docker socket setup)

# Testing (TDD Workflow)
pnpm run test:e2e        # Run Playwright E2E tests
pnpm run test:e2e:ui     # Playwright UI mode
pnpm run test:unit       # Run Vitest unit tests
pnpm run test:unit:ui    # Vitest UI mode
pnpm run test            # Run all tests

# Database
pnpm run db:generate     # Generate Drizzle migrations
pnpm run db:migrate      # Run migrations
pnpm run db:push         # Push schema changes (dev)
pnpm run db:studio       # Open Drizzle Studio

# Code Quality
pnpm run lint            # Run ESLint
pnpm run format          # Run Prettier
pnpm run check           # SvelteKit type checking

# Storybook
pnpm run storybook       # Start Storybook dev server
pnpm run build-storybook # Build Storybook

# Build & Deploy
pnpm run build           # Build for production
pnpm run preview         # Preview production build
```

## Authentication Flow

- Google OAuth via Lucia
- Sessions stored in database (Neon PostgreSQL)
- Protected routes use server-side authentication checks
- Auth state available in `$page.data.user`

## Internationalization

- Paraglide provides compile-time i18n
- Language files: `messages/en.json` and `messages/vi.json`
- Use `m.*` functions for translations in components
- Language detection and routing handled by SvelteKit

## Database Setup

### Local Development
- Uses **Neon Local Connect VS Code Extension** for branch-based development
- Connection via localhost: `postgres://neon:npg@localhost:5432/main`
- Branch switching without changing connection strings
- Visual schema explorer, SQL editor, and table data editor built into VS Code

### Rancher Desktop Requirement
- Project uses **Rancher Desktop** (not Docker Desktop due to licensing)
- Automatic Docker socket symlink setup via `predev` script
- See `dev-docs/database-setup.md` for detailed setup instructions

### Database Schema
- Defined using Drizzle ORM in `src/lib/server/db/schema.ts`
- Migrations in `drizzle/` directory
- Connection to Neon PostgreSQL (cloud in production, local proxy in development)
- Always run migrations before deploying

### Quick Start
1. Install Neon Local Connect extension in VS Code/Cursor
2. Connect to a Neon branch (existing or ephemeral)
3. Run `pnpm run dev` (automatically sets up Docker socket)
4. Connection string in `.env`: `DATABASE_URL="postgres://neon:npg@localhost:5432/main"`

For complete setup guide, see: **`dev-docs/database-setup.md`**

## Deployment (Google Cloud Run)

1. Build application: `pnpm run build`
2. Docker container with Node.js adapter
3. Environment variables:
   - `DATABASE_URL`: Neon PostgreSQL connection string
   - `GOOGLE_CLIENT_ID`: Google OAuth client ID
   - `GOOGLE_CLIENT_SECRET`: Google OAuth client secret
   - `PUBLIC_BASE_URL`: Application base URL

## Code Style

- **ESLint**: Enforces code quality rules
- **Prettier**: Enforces consistent formatting
- **TypeScript**: Strict mode enabled
- Always run `pnpm run lint` and `pnpm run format` before committing

## Important Reminders

1. **ALWAYS start with Playwright E2E tests**
2. **NEVER implement features without tests first**
3. Write unit tests as architectural patterns emerge
4. Use Storybook for component development
5. Keep i18n in mind - support both English and Vietnamese
6. Test authentication flows thoroughly
7. Run type checking with `pnpm run check` regularly
8. Database migrations must be version controlled

## TDD Mantra

**Red → Green → Refactor**

1. **Red**: Write a failing Playwright test
2. **Green**: Write minimal code to pass the test
3. **Refactor**: Improve code while keeping tests green
4. **Repeat**: Add unit tests as needed, continue cycle

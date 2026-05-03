# Database Setup with Neon Local Connect

## Overview

This project uses **Neon** as the PostgreSQL database provider. For local development, we use the **Neon Local Connect VS Code extension**, which provides a seamless development experience with branch-based workflows, visual database tools, and automatic connection management.

## Why Neon Local Connect?

The Neon Local Connect extension offers several advantages over traditional local PostgreSQL setups:

- **Branch-based development**: Create, switch, and reset database branches directly from your editor
- **Ephemeral branches**: Automatically create and cleanup temporary branches for testing
- **Static connection string**: Use `localhost:5432` for all branches—no config changes needed
- **Visual tools**: Built-in schema viewer, SQL editor, and table data editor
- **Perfect for TDD**: Isolated branches for Playwright tests without manual cleanup

## Prerequisites

### 1. Rancher Desktop (Instead of Docker Desktop)

This project uses **Rancher Desktop** due to Docker Desktop licensing requirements.

**Installation:**
```bash
brew install rancher
```

After installation, open Rancher Desktop and:
1. Ensure the container runtime is running
2. Use the default settings (dockerd/moby runtime recommended)

### 2. Docker Socket Symlink (Required for Extension)

The Neon Local Connect extension expects Docker to be available at `/var/run/docker.sock`, but Rancher Desktop uses a different path: `/Users/cslovell/.rd/docker.sock`.

**Manual setup** (one-time):
```bash
sudo ln -s /Users/cslovell/.rd/docker.sock /var/run/docker.sock
```

**Automated setup** (recommended):
```bash
# Run the setup script
bash scripts/setup-rancher-docker-socket.sh
```

**Note**: The `pnpm run dev` command automatically runs this script via the `predev` hook, so you typically don't need to run it manually.

### 3. Neon Account & API Key

1. Sign up for a Neon account at https://neon.tech
2. Create a new project (or use an existing one)
3. Generate an API key:
   - Go to Account Settings → API Keys
   - Click "Generate new API key"
   - Copy and save the key securely

## Extension Installation

The Neon Local Connect extension is available for VS Code, Cursor, Windsurf, and other VS Code-compatible editors.

### For VS Code:
1. Open the [Neon Local Connect extension page](https://marketplace.visualstudio.com/items?itemName=neon.neon-vscode) in VS Code Marketplace
2. Click **Install**

### For Cursor, Windsurf, and other editors:
1. Open the [OpenVSX Registry page](https://open-vsx.org/extension/neon/neon-vscode)
2. Click **Install** or follow your editor's extension installation process

## Initial Setup

### 1. Sign in to Neon

1. Open the **Neon Local Connect** panel in your editor's sidebar
2. Click **Sign in**
3. Authenticate with your Neon account in the browser when prompted

### 2. Connect to a Branch

You'll need to select:
- **Organization**: Your Neon organization
- **Project**: Your project (e.g., "dad-app")
- **Branch**: Choose an existing branch or create an ephemeral branch

#### Branch Types

**Existing Branch** (for ongoing development):
- Use for feature development or team collaboration
- The branch persists until you manually delete it
- Example: `main`, `development`, `feature/user-auth`

**Ephemeral Branch** (for testing):
- Automatically created when you connect
- Automatically deleted when you disconnect
- Perfect for Playwright E2E tests and CI/CD
- No manual cleanup required

### 3. Copy Connection String

After connecting, you'll see your connection string in the extension panel:

```
postgres://neon:npg@localhost:5432/<database_name>
```

**Important**: Replace `<database_name>` with your actual database name (usually `main` or `neondb`).

### 4. Update Environment Variables

Copy the connection string to your `.env` file:

```bash
# .env
DATABASE_URL=postgres://neon:npg@localhost:5432/main
NEON_API_KEY=your_neon_api_key_here
NEON_PROJECT_ID=your_neon_project_id_here
```

**You only need to set this once**. The extension handles routing to different branches automatically.

## Using the Extension

### Database Schema View

The extension provides a visual database explorer in your sidebar:

**Features**:
- Browse databases, schemas, tables, and views
- View column definitions, data types, and constraints
- See primary keys and foreign key relationships
- Right-click tables for quick actions:
  - **Query Table**: Opens pre-filled `SELECT *` in SQL Editor
  - **View Table Data**: Opens spreadsheet-like data editor
  - **Truncate Table**: Remove all rows
  - **Drop Table**: Delete the table
- Right-click databases to launch a `psql` shell

### Built-in SQL Editor

Execute SQL queries directly in your editor:

**How to open**:
- Right-click any table → **Query Table**
- Click **Open SQL Editor** in the extension panel
- Command Palette: `Ctrl+Shift+P` → "Neon: Open SQL Editor"

**Features**:
- Syntax highlighting
- Execute with `Ctrl+Enter` or Execute button
- Results displayed in tabular format
- Column sorting and filtering
- Export results to CSV/JSON
- Performance statistics (execution time, rows affected)

### Table Data Management

View and edit data with a spreadsheet-like interface:

**How to open**:
- Right-click any table in Schema View → **View Table Data**

**Capabilities**:
- **View**: Paginated display with column sorting
- **Edit**: Click the edit icon next to any row (requires primary key)
- **Insert**: Add new rows with the "Add Row" button
- **Delete**: Remove rows with confirmation (requires primary key)
- **Validation**: Real-time validation based on column types

**Note**: Row editing and deletion require tables to have a primary key for data integrity.

### Branch Management

**Create a new branch**:
1. Select your organization and project
2. Click **Create new branch...** in the branch dropdown
3. Enter a descriptive name (e.g., `feature/user-authentication`)
4. Choose the parent branch (e.g., `main`, `production`)
5. The extension creates and connects to the new branch immediately

**Switch branches**:
1. Click the current branch name in the extension panel
2. Select a different branch from the dropdown
3. Your connection string stays the same—the extension routes to the new branch

**Reset a branch**:
1. Right-click the branch in the Database Schema view
2. Select **Reset from Parent Branch**
3. Your branch instantly reverts to match its parent's current state
4. Perfect for resetting test data or starting fresh

### Launch psql Shell

For direct SQL access via command line:

1. Right-click a database in the Schema View
2. Select **Launch PSQL**
3. A `psql` shell opens in your integrated terminal

## Integration with Drizzle ORM

This project uses Drizzle ORM for type-safe database operations.

### Database Connection

```typescript
// src/lib/server/db/index.ts
import { drizzle } from 'drizzle-orm/neon-serverless';
import { neon } from '@neondatabase/serverless';

const sql = neon(process.env.DATABASE_URL!);
export const db = drizzle(sql);
```

### Schema Definition

```typescript
// src/lib/server/db/schema.ts
import { pgTable, text, timestamp } from 'drizzle-orm/pg-core';

export const users = pgTable('users', {
  id: text('id').primaryKey(),
  email: text('email').notNull().unique(),
  displayName: text('display_name'),
  createdAt: timestamp('created_at').defaultNow().notNull(),
  updatedAt: timestamp('updated_at').defaultNow().notNull()
});
```

### Running Migrations

```bash
# Generate migration from schema changes
pnpm run db:generate

# Apply migrations to current branch
pnpm run db:migrate

# Open Drizzle Studio (visual editor)
pnpm run db:studio

# Push schema changes directly (dev only)
pnpm run db:push
```

**Important**: Migrations apply to the currently connected branch in the Neon Local Connect extension.

## Development Workflow

### Daily Development

1. **Open your editor** with the project
2. **Connect to a branch** via Neon Local Connect extension
3. **Run dev server**: `pnpm run dev` (automatically ensures Docker socket is ready)
4. **Make changes** to your schema or code
5. **Run migrations**: `pnpm run db:migrate`
6. **Switch branches** as needed—connection string stays the same

### Feature Development Workflow

1. **Create a new branch** from `main` (e.g., `feature/user-profile`)
2. **Connect to the branch** in the extension
3. **Write Playwright E2E test** that uses the database
4. **Run test** (will fail—RED phase)
5. **Create/modify schema** in `src/lib/server/db/schema.ts`
6. **Generate and run migration**: `pnpm run db:generate && pnpm run db:migrate`
7. **Implement feature** code
8. **Run test again** (should pass—GREEN phase)
9. **Commit** schema, migrations, and code together

### Testing with Ephemeral Branches

For Playwright E2E tests that need isolated database state:

1. **Connect to an ephemeral branch** before running tests
2. **Run tests**: `pnpm run test:e2e`
3. **Disconnect** when done—branch is automatically deleted
4. No manual cleanup, no test pollution

**Example Playwright setup**:
```typescript
// tests/e2e/setup.ts
// Ensure you're connected to an ephemeral branch before tests
// The extension handles this automatically
```

## Extension Commands

Open Command Palette (`Ctrl+Shift+P` or `Cmd+Shift+P`) and type "Neon Local Connect":

| Command | Description |
|---------|-------------|
| **Import API Key** | Import your Neon API key for authentication |
| **Launch PSQL** | Open a psql shell in your integrated terminal |
| **Open SQL Editor** | Launch SQL Editor in your browser |
| **Open Table View** | Browse database schema in Neon Console |
| **Disconnect** | Stop the local proxy connection |
| **Clear Authentication** | Remove stored authentication tokens |

## Troubleshooting

### Extension can't connect to Docker

**Error**: "Docker is not running" or "Cannot connect to Docker"

**Solution**:
```bash
# Ensure Rancher Desktop is running
# Then create/verify the Docker socket symlink:
bash scripts/setup-rancher-docker-socket.sh

# Or manually:
sudo ln -s /Users/cslovell/.rd/docker.sock /var/run/docker.sock

# Verify Docker is accessible:
docker ps
```

### Connection string not working

**Check**:
1. Ensure you're connected to a branch in the extension
2. Verify the database name in your connection string matches your actual database
3. Most Neon projects use `main` or `neondb` as the database name
4. Check the extension panel for the exact connection string

**Test connection**:
```bash
psql "postgres://neon:npg@localhost:5432/main?sslmode=require"
```

### Migrations fail

**Common causes**:
1. **Not connected to a branch**: Connect via the extension first
2. **Wrong DATABASE_URL**: Should point to `localhost:5432`, not Neon cloud
3. **Database doesn't exist**: Create it first using the SQL Editor or psql

**Solution**:
```bash
# Verify connection
psql "postgres://neon:npg@localhost:5432/main" -c "SELECT version();"

# Run migrations again
pnpm run db:migrate
```

### Ephemeral branch not cleaning up

**Solution**:
- Click **Disconnect** in the extension panel explicitly
- If that doesn't work, manually delete the branch in the Neon Console
- Restart the Docker container: `docker restart $(docker ps -q -f ancestor=neondatabase/neon_local)`

### Cannot edit or delete table rows

**Cause**: Tables must have a primary key for row-level operations.

**Solution**:
```sql
-- Add a primary key to your table
ALTER TABLE table_name ADD PRIMARY KEY (id);
```

Or define the primary key in your Drizzle schema and run migrations.

## Best Practices

### 1. Use Ephemeral Branches for Tests
- Playwright E2E tests should run against ephemeral branches
- Each test run gets a clean database state
- No manual cleanup or reset scripts needed

### 2. Create Feature Branches for Development
- One branch per feature or user story
- Matches your Git branching workflow
- Easy to reset or discard if needed

### 3. Keep `main` Branch as Source of Truth
- Always create new branches from `main`
- Merge schema changes back to `main` after testing
- Use `main` as the parent for ephemeral test branches

### 4. Commit Migrations with Code
- Always commit migration files to Git
- Run migrations as part of deployment
- Use `pnpm run db:generate` to create migrations from schema changes

### 5. Use the Schema View
- Explore your database structure visually
- Quickly inspect tables and relationships
- Right-click for common operations instead of writing SQL

### 6. Branch Resets for Clean State
- Use "Reset from Parent Branch" to quickly get fresh data
- Faster than dropping and recreating the database
- Perfect for resetting test data during development

## Additional Resources

- [Neon Local Connect Documentation](https://neon.com/docs/local/neon-local)
- [Neon Branching Guide](https://neon.com/docs/guides/branching)
- [Drizzle ORM Documentation](https://orm.drizzle.team/)
- [Neon Serverless Driver](https://neon.com/docs/serverless/serverless-driver)

## Support

- **Extension Issues**: Open an issue in the [Neon Local Connect GitHub repo](https://github.com/neondatabase/neon-vscode)
- **Rancher Desktop**: [Rancher Desktop Documentation](https://docs.rancherdesktop.io/)
- **Project Issues**: Create a GitHub Issue in this repository

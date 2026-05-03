# Behavior-Driven Development & Test-First Workflow

## Philosophy

This project follows a **Behavior-Driven Development (BDD)** approach combined with strict **Test-Driven Development (TDD)** principles. We leverage each tool's strengths to create a comprehensive, user-focused development process.

### Core Principles

1. **Behavior First**: Start with user behavior and acceptance criteria
2. **Test First**: Write tests before implementation code
3. **Outside-In**: Begin with E2E tests, then move to unit tests
4. **Red-Green-Refactor**: Classic TDD cycle at every level
5. **Living Documentation**: Tests serve as specifications

## Tool Strengths & Roles

### Playwright (E2E Testing) - **The Behavior Validator**
**Strengths:**
- Tests real user workflows in actual browsers
- Validates complete feature behavior end-to-end
- Catches integration issues between frontend, backend, and database
- Provides confidence that features work as users expect
- Tests across different browsers and devices

**Role in Workflow:**
- **ALWAYS FIRST** - Define feature acceptance criteria
- Validate complete user journeys
- Test authentication flows
- Verify i18n switching works correctly
- Ensure responsive design across viewports

### Vitest (Unit/Component Testing) - **The Architecture Validator**
**Strengths:**
- Fast feedback loop for isolated logic
- Tests pure functions and utilities in milliseconds
- Component testing with Svelte Testing Library integration
- Coverage analysis for code paths
- Mock and stub capabilities for isolated testing

**Role in Workflow:**
- Test business logic in isolation
- Validate utility functions
- Test component behavior and state management
- Mock external dependencies (API calls, database)
- Ensure edge cases are handled

### Storybook - **The Component Workshop**
**Strengths:**
- Visual development environment for components
- Interactive documentation
- Tests component variants and states
- Accessibility testing integration
- Visual regression testing potential

**Role in Workflow:**
- Develop UI components in isolation
- Document component APIs and usage
- Test component variants (loading, error, success states)
- Facilitate design review and QA
- Serve as living component library

## Complete Feature Development Flow

### Phase 1: Behavior Definition (GitHub Issues + Playwright)

**Goal**: Define what the feature should do from the user's perspective using GitHub Issues, then translate directly to Playwright tests.

#### Step 1.1: Create GitHub Issue (User Story)
Create a GitHub Issue to track the feature. Use labels like `feature`, `user-story`, etc.

**Example: GitHub Issue #42**
```markdown
Title: User Profile Management

## User Story
As a logged-in user
I want to view and edit my profile
So that I can keep my information up to date

## Acceptance Criteria
- [ ] User can view their profile information including email and display name
- [ ] User can click "Edit Profile" button to enter edit mode
- [ ] User can change their display name and save changes
- [ ] User sees success message after saving
- [ ] User sees error message if save fails

## Technical Notes
- Profile page route: `/profile`
- Requires authentication
- Database: users table needs displayName field
```

#### Step 1.2: Write Playwright Test with GitHub Issue Tag
Map the GitHub Issue directly to your test file using `@issue` tags in test descriptions. This creates traceability without extra tooling.

```typescript
// tests/e2e/user-profile.spec.ts
import { test, expect } from '@playwright/test';

// Tag the entire feature with the GitHub issue number
test.describe('User Profile Management @issue:42', () => {
  test.beforeEach(async ({ page }) => {
    // Setup: Login as test user
    await page.goto('/login');
    await page.getByLabel('Email').fill('john@example.com');
    await page.getByRole('button', { name: 'Sign in with Google' }).click();
    // Handle OAuth flow...
  });

  // Each test maps to an acceptance criterion
  test('should display user profile information @scenario:view', async ({ page }) => {
    await page.goto('/profile');

    await expect(page.getByRole('heading', { name: 'Profile' })).toBeVisible();
    await expect(page.getByText('john@example.com')).toBeVisible();
    await expect(page.getByRole('button', { name: 'Edit Profile' })).toBeVisible();
  });

  test('should allow editing profile successfully @scenario:edit', async ({ page }) => {
    await page.goto('/profile');
    await page.getByRole('button', { name: 'Edit Profile' }).click();

    await page.getByLabel('Display Name').fill('John Smith');
    await page.getByRole('button', { name: 'Save' }).click();

    await expect(page.getByText('Profile updated successfully')).toBeVisible();
    await expect(page.getByText('John Smith')).toBeVisible();
  });

  test('should display error when save fails @scenario:error', async ({ page }) => {
    // Test error handling...
  });
});
```

**Benefits of using tags:**
- Run tests for specific issue: `pnpm run test:e2e --grep "@issue:42"`
- Run specific scenario: `pnpm run test:e2e --grep "@scenario:edit"`
- Test names appear in reports with issue numbers
- Easy to trace failing tests back to requirements

#### Step 1.3: Run Playwright Test (RED)
```bash
pnpm run test:e2e
# ❌ Test fails - routes and components don't exist yet
```

### Phase 2: Implementation (Outside-In TDD)

**Goal**: Build just enough to make Playwright tests pass.

#### Step 2.1: Create Route Structure
```typescript
// src/routes/profile/+page.server.ts
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ locals }) => {
  // TODO: Implement user profile loading
  return {
    user: locals.user
  };
};
```

#### Step 2.2: Create UI Component (With Storybook)
```typescript
// src/lib/components/ProfileView.svelte
<script lang="ts">
  export let user: { email: string; displayName?: string };
  export let onEdit: () => void;
</script>

<div>
  <h1>Profile</h1>
  <p>{user.email}</p>
  {#if user.displayName}
    <p>{user.displayName}</p>
  {/if}
  <button on:click={onEdit}>Edit Profile</button>
</div>
```

```typescript
// src/lib/components/ProfileView.stories.ts
import type { Meta, StoryObj } from '@storybook/svelte';
import ProfileView from './ProfileView.svelte';

const meta = {
  title: 'Features/Profile/ProfileView',
  component: ProfileView,
  tags: ['autodocs'],
} satisfies Meta<ProfileView>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Default: Story = {
  args: {
    user: {
      email: 'john@example.com',
      displayName: 'John Doe'
    },
    onEdit: () => console.log('Edit clicked')
  }
};

export const WithoutDisplayName: Story = {
  args: {
    user: {
      email: 'john@example.com'
    },
    onEdit: () => console.log('Edit clicked')
  }
};
```

#### Step 2.3: Develop in Storybook
```bash
pnpm run storybook
# Visually develop and test component variants
# Verify accessibility with a11y addon
# Test in both English and Vietnamese
```

#### Step 2.4: Add Database Schema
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

**Generate and apply migrations:**
```bash
pnpm run db:generate  # Generate migration from schema
pnpm run db:migrate   # Apply to currently connected Neon branch
```

**Tip**: Use the **Neon Local Connect extension** to:
- View the new table in the Database Schema view
- Inspect columns and constraints visually
- Right-click the table to run queries or view data

#### Step 2.5: Implement Server Actions
```typescript
// src/routes/profile/+page.server.ts
import type { PageServerLoad, Actions } from './$types';
import { db } from '$lib/server/db';
import { users } from '$lib/server/db/schema';
import { eq } from 'drizzle-orm';
import { fail } from '@sveltejs/kit';

export const load: PageServerLoad = async ({ locals }) => {
  if (!locals.user) {
    throw redirect(302, '/login');
  }

  const user = await db.query.users.findFirst({
    where: eq(users.id, locals.user.id)
  });

  return { user };
};

export const actions = {
  updateProfile: async ({ request, locals }) => {
    if (!locals.user) {
      return fail(401, { message: 'Unauthorized' });
    }

    const data = await request.formData();
    const displayName = data.get('displayName') as string;

    try {
      await db
        .update(users)
        .set({ displayName, updatedAt: new Date() })
        .where(eq(users.id, locals.user.id));

      return { success: true };
    } catch (error) {
      return fail(500, { message: 'Failed to update profile' });
    }
  }
} satisfies Actions;
```

#### Step 2.6: Connect Components to Route
```svelte
<!-- src/routes/profile/+page.svelte -->
<script lang="ts">
  import { enhance } from '$app/forms';
  import type { PageData, ActionData } from './$types';

  export let data: PageData;
  export let form: ActionData;

  let isEditing = false;
</script>

{#if !isEditing}
  <div>
    <h1>Profile</h1>
    <p>{data.user.email}</p>
    {#if data.user.displayName}
      <p>{data.user.displayName}</p>
    {/if}
    <button on:click={() => isEditing = true}>Edit Profile</button>
  </div>
{:else}
  <form method="POST" action="?/updateProfile" use:enhance>
    <label>
      Display Name
      <input name="displayName" value={data.user.displayName || ''} />
    </label>
    <button type="submit">Save</button>
    <button type="button" on:click={() => isEditing = false}>Cancel</button>
  </form>

  {#if form?.success}
    <p>Profile updated successfully</p>
  {/if}
{/if}
```

#### Step 2.7: Run Playwright Test (GREEN)
```bash
pnpm run test:e2e
# ✅ Tests pass - feature works end-to-end
```

### Phase 3: Architecture Refinement (Unit Tests)

**Goal**: Add unit tests as patterns emerge and extract reusable logic.

#### Step 3.1: Extract Business Logic
Notice that profile validation logic might be reused. Extract it:

```typescript
// src/lib/utils/validation.ts
export function validateDisplayName(name: string): { valid: boolean; error?: string } {
  if (!name || name.trim().length === 0) {
    return { valid: false, error: 'Display name is required' };
  }

  if (name.length > 100) {
    return { valid: false, error: 'Display name must be less than 100 characters' };
  }

  if (!/^[\p{L}\p{N}\s'-]+$/u.test(name)) {
    return { valid: false, error: 'Display name contains invalid characters' };
  }

  return { valid: true };
}
```

#### Step 3.2: Write Unit Tests
```typescript
// tests/unit/validation.test.ts
import { describe, it, expect } from 'vitest';
import { validateDisplayName } from '$lib/utils/validation';

describe('validateDisplayName', () => {
  it('should accept valid display names', () => {
    expect(validateDisplayName('John Doe').valid).toBe(true);
    expect(validateDisplayName('María García').valid).toBe(true);
    expect(validateDisplayName("O'Connor").valid).toBe(true);
    expect(validateDisplayName('Jean-Pierre').valid).toBe(true);
  });

  it('should reject empty names', () => {
    const result = validateDisplayName('');
    expect(result.valid).toBe(false);
    expect(result.error).toBe('Display name is required');
  });

  it('should reject names that are too long', () => {
    const result = validateDisplayName('a'.repeat(101));
    expect(result.valid).toBe(false);
    expect(result.error).toContain('less than 100 characters');
  });

  it('should reject names with invalid characters', () => {
    const result = validateDisplayName('John<script>');
    expect(result.valid).toBe(false);
    expect(result.error).toContain('invalid characters');
  });

  it('should trim whitespace', () => {
    expect(validateDisplayName('  John  ').valid).toBe(true);
  });
});
```

#### Step 3.3: Write Component Tests
```typescript
// tests/unit/ProfileView.test.ts
import { render, screen } from '@testing-library/svelte';
import { describe, it, expect, vi } from 'vitest';
import ProfileView from '$lib/components/ProfileView.svelte';

describe('ProfileView', () => {
  it('should display user email', () => {
    render(ProfileView, {
      props: {
        user: { email: 'test@example.com' },
        onEdit: vi.fn()
      }
    });

    expect(screen.getByText('test@example.com')).toBeInTheDocument();
  });

  it('should display display name if provided', () => {
    render(ProfileView, {
      props: {
        user: { email: 'test@example.com', displayName: 'Test User' },
        onEdit: vi.fn()
      }
    });

    expect(screen.getByText('Test User')).toBeInTheDocument();
  });

  it('should call onEdit when edit button clicked', async () => {
    const onEdit = vi.fn();
    const { component } = render(ProfileView, {
      props: {
        user: { email: 'test@example.com' },
        onEdit
      }
    });

    const button = screen.getByRole('button', { name: 'Edit Profile' });
    await button.click();

    expect(onEdit).toHaveBeenCalledOnce();
  });
});
```

#### Step 3.4: Run Unit Tests
```bash
pnpm run test:unit
# ✅ All unit tests pass
```

### Phase 4: Internationalization (i18n)

**Goal**: Add translations and test in both languages.

#### Step 4.1: Add Translation Keys
```json
// messages/en.json
{
  "profile.title": "Profile",
  "profile.edit": "Edit Profile",
  "profile.save": "Save",
  "profile.cancel": "Cancel",
  "profile.displayName": "Display Name",
  "profile.updateSuccess": "Profile updated successfully",
  "profile.updateError": "Failed to update profile"
}
```

```json
// messages/vi.json
{
  "profile.title": "Hồ sơ",
  "profile.edit": "Chỉnh sửa hồ sơ",
  "profile.save": "Lưu",
  "profile.cancel": "Hủy",
  "profile.displayName": "Tên hiển thị",
  "profile.updateSuccess": "Cập nhật hồ sơ thành công",
  "profile.updateError": "Không thể cập nhật hồ sơ"
}
```

#### Step 4.2: Update Component with Translations
```svelte
<script lang="ts">
  import * as m from '$lib/paraglide/messages';
  // ... rest of script
</script>

{#if !isEditing}
  <div>
    <h1>{m.profile_title()}</h1>
    <p>{data.user.email}</p>
    {#if data.user.displayName}
      <p>{data.user.displayName}</p>
    {/if}
    <button on:click={() => isEditing = true}>{m.profile_edit()}</button>
  </div>
{/if}
```

#### Step 4.3: Add Playwright i18n Tests
```typescript
// tests/e2e/user-profile-i18n.spec.ts
import { test, expect } from '@playwright/test';

test.describe('User Profile i18n', () => {
  test('should display profile in English', async ({ page }) => {
    await page.goto('/en/profile');
    await expect(page.getByRole('heading', { name: 'Profile' })).toBeVisible();
    await expect(page.getByRole('button', { name: 'Edit Profile' })).toBeVisible();
  });

  test('should display profile in Vietnamese', async ({ page }) => {
    await page.goto('/vi/profile');
    await expect(page.getByRole('heading', { name: 'Hồ sơ' })).toBeVisible();
    await expect(page.getByRole('button', { name: 'Chỉnh sửa hồ sơ' })).toBeVisible();
  });

  test('should switch languages dynamically', async ({ page }) => {
    await page.goto('/en/profile');
    await expect(page.getByText('Profile')).toBeVisible();

    await page.getByRole('button', { name: 'Tiếng Việt' }).click();
    await expect(page).toHaveURL('/vi/profile');
    await expect(page.getByText('Hồ sơ')).toBeVisible();
  });
});
```

### Phase 5: Refactor & Optimize

**Goal**: Improve code quality while maintaining green tests.

#### Step 5.1: Refactor with Confidence
- Extract reusable components
- Improve naming and structure
- Add TypeScript types
- Optimize database queries
- Add loading states and error handling

#### Step 5.2: Run All Tests
```bash
pnpm run test
# ✅ All tests still pass after refactoring
```

#### Step 5.3: Check Code Quality
```bash
pnpm run lint
pnpm run format
pnpm run check
```

### Phase 6: Documentation & Review

**Goal**: Ensure feature is documented and ready for deployment.

#### Step 6.1: Update Storybook Documentation
- Add JSDoc comments to components
- Update Storybook stories with all variants
- Add interaction tests in Storybook

#### Step 6.2: Review Checklist
- [ ] All Playwright E2E tests pass
- [ ] All Vitest unit tests pass
- [ ] Component documented in Storybook
- [ ] Translations added for en and vi
- [ ] Database migrations created and tested
- [ ] Error handling implemented
- [ ] Loading states implemented
- [ ] Type checking passes
- [ ] Linting passes
- [ ] Code formatted with Prettier
- [ ] Accessibility tested (keyboard navigation, screen readers)
- [ ] Responsive design tested (mobile, tablet, desktop)

## Complete Development Cycle Summary

```
┌─────────────────────────────────────────────────────────────┐
│             1. BEHAVIOR DEFINITION (GitHub Issue)            │
│  • Create GitHub Issue with user story                      │
│  • Define acceptance criteria as checkboxes                 │
│  • Add labels (feature, user-story, etc.)                   │
└────────────────────────────┬────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────┐
│              2. E2E TEST (Playwright) - RED                  │
│  • Write Playwright test with @issue:N tag                  │
│  • Each test maps to acceptance criterion                   │
│  • Run test: pnpm run test:e2e --grep "@issue:N"            │
│  • ❌ Test fails (expected)                                 │
└────────────────────────────┬────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────┐
│              3. COMPONENT DEVELOPMENT (Storybook)            │
│  • Create component stories                                 │
│  • Develop UI in isolation: pnpm run storybook              │
│  • Test variants and states visually                        │
│  • Verify accessibility                                     │
└────────────────────────────┬────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────┐
│                4. IMPLEMENTATION - GREEN                     │
│  • Create database schema (Drizzle)                         │
│  • Implement server actions                                 │
│  • Connect components to routes                             │
│  • Wire up authentication (Lucia)                           │
│  • Run test: pnpm run test:e2e                              │
│  • ✅ Test passes                                           │
└────────────────────────────┬────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────┐
│           5. UNIT TESTS (Vitest) - Architecture              │
│  • Extract reusable logic                                   │
│  • Write unit tests for utilities                           │
│  • Write component tests                                    │
│  • Run tests: pnpm run test:unit                            │
│  • ✅ All unit tests pass                                   │
└────────────────────────────┬────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────┐
│              6. INTERNATIONALIZATION (Paraglide)             │
│  • Add translation keys (en.json, vi.json)                  │
│  • Update components with m.* functions                     │
│  • Add i18n E2E tests                                       │
│  • Test language switching                                  │
└────────────────────────────┬────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────┐
│                    7. REFACTOR                               │
│  • Improve code quality                                     │
│  • Optimize performance                                     │
│  • Add error handling & loading states                      │
│  • Run all tests: pnpm run test                             │
│  • ✅ All tests still pass                                  │
└────────────────────────────┬────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────┐
│                    8. CODE QUALITY                           │
│  • pnpm run lint                                            │
│  • pnpm run format                                          │
│  • pnpm run check                                           │
│  • Review accessibility                                     │
│  • Review responsive design                                 │
└────────────────────────────┬────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────┐
│                  9. DOCUMENTATION                            │
│  • Update Storybook stories                                 │
│  • Add JSDoc comments                                       │
│  • Complete review checklist                                │
└────────────────────────────┬────────────────────────────────┘
                             │
                             ▼
                    ✅ FEATURE COMPLETE
                    Ready for deployment
```

## Key Principles in Practice

### 1. Behavior-Driven Development (BDD)
- **Start with user behavior**: Every feature begins with "As a [user], I want [goal], so that [benefit]"
- **Document in GitHub Issues**: Use GitHub Issues to capture user stories and acceptance criteria
- **Map directly to tests**: Use `@issue:N` tags in Playwright test descriptions for traceability
- **No separate Gherkin files**: Playwright tests ARE the specification
- **Shared understanding**: Stakeholders, developers, and QA all reference the same GitHub Issue

### 2. Outside-In TDD
- **Outside (E2E)**: Playwright tests define complete user workflows
- **Inside (Unit)**: Vitest tests validate extracted business logic
- **Middle (Component)**: Storybook tests component behavior and variants

### 3. Red-Green-Refactor at Every Level
- **Red**: Write failing test first
- **Green**: Write minimal code to pass
- **Refactor**: Improve design while keeping tests green

### 4. Continuous Integration
```bash
# Before every commit
pnpm run test          # All tests must pass
pnpm run lint          # No lint errors
pnpm run check         # TypeScript checks pass
pnpm run format        # Code is formatted
```

### 5. Living Documentation
- **GitHub Issues**: Document user stories and requirements
- **Playwright tests**: Executable specifications linked to issues via tags
- **Storybook stories**: Component usage examples
- **Unit tests**: Document edge cases and business rules

## Example: Authentication Feature (Complete Flow)

### Step 1: Create GitHub Issue
**GitHub Issue #15: Google Authentication**
```markdown
## User Story
As a user
I want to sign in with my Google account
So that I can access protected features

## Acceptance Criteria
- [ ] User sees "Sign in with Google" button on login page
- [ ] Clicking button initiates Google OAuth flow
- [ ] After successful authentication, user is redirected to home page
- [ ] Home page displays welcome message with user's name
- [ ] Unauthenticated users cannot access protected routes
```

### Step 2: Write E2E Test (RED)
```typescript
// tests/e2e/auth.spec.ts
import { test, expect } from '@playwright/test';

test.describe('Google Authentication @issue:15', () => {
  test('should sign in with Google successfully @scenario:oauth-success', async ({ page }) => {
    await page.goto('/login');

    // Verify login button exists
    const loginButton = page.getByRole('button', { name: 'Sign in with Google' });
    await expect(loginButton).toBeVisible();

    await loginButton.click();

    // Mock OAuth or use test account
    await page.waitForURL('/');
    await expect(page.getByText(/Welcome/)).toBeVisible();
  });

  test('should redirect to login when accessing protected route unauthenticated @scenario:protected-route', async ({ page }) => {
    await page.goto('/profile');
    await expect(page).toHaveURL('/login');
  });
});
```

**Run specific feature tests:**
```bash
# Run all tests for authentication feature
pnpm run test:e2e --grep "@issue:15"

# Run only the OAuth success scenario
pnpm run test:e2e --grep "@scenario:oauth-success"
```

### Step 3: Develop in Storybook
```typescript
// src/lib/components/LoginButton.stories.ts
export const Default: Story = {
  args: {
    provider: 'google',
    loading: false
  }
};

export const Loading: Story = {
  args: {
    provider: 'google',
    loading: true
  }
};
```

### Step 4: Implement (GREEN)
- Set up Lucia with Google OAuth
- Create login route and callback handler
- Create session management
- Wire up components

### Step 5: Add Unit Tests
```typescript
// tests/unit/auth.test.ts
describe('createSession', () => {
  it('should create valid session', () => {
    // Test session creation logic
  });
});
```

### Step 6: Add i18n
```json
{
  "auth.signInWithGoogle": "Sign in with Google",
  "auth.welcome": "Welcome, {name}"
}
```

### Step 7: Refactor & Optimize
- Extract auth utilities
- Add error handling
- Improve loading states

## Benefits of This Approach

1. **Confidence**: E2E tests prove features work end-to-end
2. **Speed**: Unit tests provide fast feedback for logic changes
3. **Quality**: Multiple testing layers catch different types of bugs
4. **Documentation**: Tests serve as living specifications
5. **Design**: BDD ensures we build what users actually need
6. **Maintainability**: Well-tested code is easier to refactor
7. **Collaboration**: GitHub Issues facilitate stakeholder communication
8. **i18n Built-in**: Testing in multiple languages from the start
9. **Accessibility**: Testing with Playwright ensures keyboard/screen reader support
10. **Visual Quality**: Storybook ensures consistent UI across features

## Common Pitfalls to Avoid

1. ❌ **Implementing before writing E2E tests**
   - Always write Playwright test first

2. ❌ **Writing unit tests for everything before E2E tests pass**
   - Focus on making E2E tests pass first

3. ❌ **Skipping Storybook for "simple" components**
   - Every UI component benefits from isolated development

4. ❌ **Forgetting i18n until the end**
   - Add translations as you develop features

5. ❌ **Not running full test suite before commits**
   - Always run `pnpm run test` before committing

6. ❌ **Testing implementation details instead of behavior**
   - Focus on what users can see and do, not internal state

7. ❌ **Mocking too much in E2E tests**
   - E2E tests should use real database and real interactions

8. ❌ **Not testing error states**
   - Always test happy path, error path, and edge cases

9. ❌ **Ignoring accessibility in tests**
   - Use semantic selectors and test keyboard navigation

10. ❌ **Writing tests after the code**
    - This defeats the purpose of TDD/BDD

## Conclusion

This BDD/TDD workflow leverages the unique strengths of each tool:
- **Playwright** validates complete user behaviors
- **Vitest** validates isolated logic and components
- **Storybook** enables visual component development
- **Paraglide** ensures internationalization from the start
- **Drizzle** provides type-safe database operations
- **Lucia** handles authentication securely

By following this workflow, you build features that are:
- Well-tested at every level
- User-focused and behavior-driven
- Maintainable and refactorable
- Internationalized and accessible
- Documented and demonstrable

**Remember**: Tests are not just validation—they're your specification, documentation, and safety net.

## Git and GitHub Workflow

When assisting with Git operations, follow these conventions:

### 1. Staging changes
- Inspect `git status` before staging.
- Stage project changes using `git add -A`.
- Never stage `.env`, credentials, secrets, or other sensitive files.
- Show me the staged changes before committing.

### 2. Commit messages
- Follow Conventional Commits.
- Use the appropriate types:
  - `feat`: New functionality
  - `fix`: Bug fixes
  - `docs`: Documentation
  - `refactor`: Code restructuring
  - `test`: Tests
  - `chore`: Maintenance
  - `style`: Formatting changes
- Use concise, meaningful commit messages.
- Derive the commit message from the actual changes, not assumptions.

### 3. Git commits
- Propose a commit message before committing.
- Wait for my approval before executing `git commit`.

### 4. GitHub push
- Push changes to the current feature branch.
- Never push directly to `main` or `master`.
- Confirm the branch and remote before pushing.

### 5. Pull requests
- Create pull requests using GitHub CLI (`gh`).
- Write meaningful PR titles and descriptions.
- Include a summary of changes and relevant test results.
- Target dev as the default base branch for pull requests.
- Only target main when explicitly instructed.

### 6. Code reviews
- Review changes for:
  - Bugs and incorrect behaviour
  - Security vulnerabilities
  - Rails conventions and best practices
  - Database integrity
  - Performance issues
  - Missing or inadequate tests
- Prioritise actionable findings.
- Report file names, line numbers, severity and suggested fixes.
- Do not modify code during a review unless explicitly requested.

### 7. Safety
- Never force-push without explicit permission.
- Never delete branches without explicit permission.
- Never merge pull requests without explicit permission.
- Ask before performing irreversible Git operations.

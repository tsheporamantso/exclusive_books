
# Repository Instructions

## 1. Monorepo Structure

This repository contains multiple applications and shared project resources.

```text
exclusive_books/
├── backend/          # Ruby on Rails API
├── frontend/         # React application
├── docs/             # Project documentation
├── .github/          # GitHub Actions and workflows
├── compose.yaml      # Shared Docker Compose configuration
├── .gitignore
├── AGENTS.md
└── README.md
```

### Development boundaries

- Rails API development belongs inside `backend/`.
- React application development belongs inside `frontend/`.
- Project documentation belongs inside `docs/`.
- Shared infrastructure and repository configuration remain at the root.
- Keep the `.git` directory at the repository root.
- Do not move application files between directories without explicit instruction.

### Backend conventions

- Run Rails, Bundler, RSpec, RuboCop and other Rails-related commands from `backend/`.
- Follow existing Rails conventions and project configuration.
- Use PostgreSQL as the database.
- Write automated tests for new functionality and behaviour changes.

### Frontend conventions

- Keep React application code and its dependencies inside `frontend/`.
- Do not introduce frontend dependencies into the backend application.

## 2. Git and GitHub Workflow

When assisting with Git operations, follow these conventions.

### 2.1 Staging changes

- Inspect `git status` before staging.
- Stage project changes using `git add -A`.
- Never stage `.env`, credentials, secrets, or other sensitive files.
- Show me the staged changes before committing.

### 2.2 Commit messages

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

### 2.3 Git commits

- Propose a commit message before committing.
- Wait for my approval before executing `git commit`.

### 2.4 Git branches and GitHub push

- Use `dev` as the default integration branch.
- Never target `main` unless explicitly instructed.
- Push changes to the current feature branch.
- Never push directly to `main` or `master`.
- Confirm the branch and remote before pushing.

### 2.5 Pull requests

- Create pull requests using GitHub CLI (`gh`).
- Write meaningful PR titles and descriptions.
- Include a summary of changes and relevant test results.
- Target `dev` as the default base branch for pull requests.
- Only target `main` when explicitly instructed.

### 2.6 Code reviews

Review changes for:

- Bugs and incorrect behaviour
- Security vulnerabilities
- Rails conventions and best practices
- Database integrity
- Performance issues
- Missing or inadequate tests

Additional requirements:

- Prioritise actionable findings.
- Report file names, line numbers, severity and suggested fixes.
- Do not modify code during a review unless explicitly requested.

### 2.7 Safety

- Never force-push without explicit permission.
- Never delete branches without explicit permission.
- Never merge pull requests without explicit permission.
- Ask before performing irreversible Git operations.

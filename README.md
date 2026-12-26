# Exclusive Books

A monorepo containing the Exclusive Books platform, currently featuring a versioned RESTful API built with Ruby on Rails for managing a catalogue of books and their authors.

The project is being developed incrementally, with an emphasis on conventional Rails patterns, data integrity, automated testing, and maintainable development workflows.

## Repository structure

```text
exclusive_books/
├── api/              # Ruby on Rails API
├── web/              # React application (planned)
├── docs/             # Project documentation
├── .github/          # GitHub Actions and repository workflows
├── .gitignore
├── compose.yaml      # Shared Docker Compose infrastructure
├── AGENTS.md         # Development instructions
└── README.md
```

## Backend tech stack

- **Ruby:** 3.3.14
- **Ruby on Rails:** 8.1.4.1 (API-only)
- **Database:** PostgreSQL 17
- **Testing:** RSpec Rails, FactoryBot, and Shoulda Matchers
- **Code quality:** RuboCop (Rails Omakase)
- **Security analysis:** Brakeman and Bundler Audit
- **Local infrastructure:** Docker Compose
- **Git hooks:** Husky and Commitlint (Conventional Commits)

## Features

### Books

- Create, list, retrieve, update, and delete books.
- Associate each book with an author.
- Validate book attributes:
  - Title and category must be between 5 and 50 characters.
  - Synopsis must be between 5 and 2,000 characters.
  - Price must be greater than zero.
  - Rating must be between 0 and 5.
  - Published date is required and cannot be in the future.

### Authors

- Create, list, retrieve, update, and delete authors.
- Associate authors with their books through a one-to-many relationship.
- Validate author names and date of birth.
- Support optional email addresses with format and uniqueness validation.
- Normalize email addresses by trimming whitespace and converting them to lowercase.
- Deleting an author also deletes their associated books.

### API and data integrity

- Versioned JSON API under the `/api/v1` namespace.
- Appropriate HTTP response codes for successful creation, retrieval, updates, deletion, and validation failures.
- Validation errors returned as JSON.
- PostgreSQL database constraints for key data-integrity rules.
- Rails health-check endpoint at `/up`.

## API endpoints

All API endpoints accept and return JSON.

| Method | Endpoint | Description |
| --- | --- | --- |
| GET | `/api/v1/books` | List books |
| GET | `/api/v1/books/:id` | Retrieve a book |
| POST | `/api/v1/books` | Create a book |
| PATCH / PUT | `/api/v1/books/:id` | Update a book |
| DELETE | `/api/v1/books/:id` | Delete a book |
| GET | `/api/v1/authors` | List authors |
| GET | `/api/v1/authors/:id` | Retrieve an author |
| POST | `/api/v1/authors` | Create an author |
| PATCH / PUT | `/api/v1/authors/:id` | Update an author |
| DELETE | `/api/v1/authors/:id` | Delete an author |

The Rails health-check endpoint is available at `GET /up`.

### Example: create an author

```bash
curl -X POST http://localhost:3000/api/v1/authors \
  -H "Content-Type: application/json" \
  -d '{
    "author": {
      "first_name": "Chinua",
      "last_name": "Achebe",
      "email": "chinua@example.com",
      "contact_number": "0123456789",
      "date_of_birth": "1930-11-16"
    }
  }'
```

### Example: create a book

Use the ID of an existing author for `author_id`.

```bash
curl -X POST http://localhost:3000/api/v1/books \
  -H "Content-Type: application/json" \
  -d '{
    "book": {
      "title": "Things Fall Apart",
      "category": "Fiction",
      "synopsis": "A novel by Chinua Achebe.",
      "ratings": 4.5,
      "price": 199.99,
      "published_year": "1958-01-01",
      "author_id": 1
    }
  }'
```

### Response conventions

- Successful resource creation returns **201 Created**.
- Successful retrieval and update return **200 OK**.
- Successful deletion returns **204 No Content**.
- Validation failures return **422 Unprocessable Content**, with an `errors` array in the JSON response.
- Requests for records that do not exist return **404 Not Found**.

## Getting started

### Prerequisites

- Ruby 3.3.14
- Bundler
- PostgreSQL 17 (or use the provided Docker Compose service)
- Docker Engine and Docker Compose
- Node.js and npm (for Git commit hooks)

### 1. Clone the repository

```bash
git clone https://github.com/tsheporamantso/exclusive_books.git
cd exclusive_books
```

### 2. Configure environment variables

The API environment file is located inside `api/`.

```bash
cp api/.env.example api/.env
```

Update the environment variables if your local configuration differs.

**Do not use example credentials in production or commit your local `.env` file.**

### 3. Configure Stripe (Test Mode)

The API integrates with Stripe using the Stripe Ruby SDK.

#### Environment variables

Add the following variables to `api/.env`:

```dotenv
STRIPE_SECRET_KEY=sk_test_your_secret_key
STRIPE_PUBLISHABLE_KEY=pk_test_your_publishable_key
```

Add the same variable names with placeholder values to `api/.env.example`.

Obtain your test-mode API keys from the [Stripe Dashboard](https://dashboard.stripe.com/test/apikeys).

#### Stripe initialization

Stripe API access is configured in:

`api/config/initializers/stripe.rb`

```ruby
Stripe.api_key = ENV.fetch("STRIPE_SECRET_KEY")
```

The secret key is loaded from the environment and must never be committed to version control.

#### Verify Stripe connectivity

From the `api/` directory, run:

```bash
bin/rails runner 'puts Stripe::Balance.retrieve'
```

A successful response confirms that the API can authenticate with Stripe in test mode. The response should include:

```json
{
  "object": "balance",
  "livemode": false
}
```

**Security considerations**

- Use Stripe test-mode credentials during development.
- Never commit `api/.env` or expose secret API keys.
- Only expose the publishable key to client-side applications.
- Never expose the secret key to the frontend.
- Do not use test credentials in production.

### 4. Start PostgreSQL

From the repository root:

```bash
docker compose --env-file api/.env up -d db
```

This starts the PostgreSQL 17 database container defined in the root `compose.yaml`.

### 5. Install dependencies and prepare the database

Change into the api directory:

```bash
cd api
bin/setup
```

To prepare the environment without starting the server:

```bash
bin/setup --skip-server
```

The API is available at `http://localhost:3000` when the Rails server is running.

## Running the test suite

Run commands from `api/`.


Run the complete suite:

```bash
bundle exec rspec
```

Run an individual spec file:

```bash
bundle exec rspec spec/models/book_spec.rb
```

```bash
bundle exec rspec spec/requests/api/v1/authors_spec.rb
```

## Code quality and security checks

Run RuboCop:

```bash
bin/rubocop
```

Run the security checks:

```bash
bin/brakeman --no-pager
bin/bundler-audit
```

GitHub Actions runs the configured security scans and lint checks on pull requests and pushes to the `main` and `dev` branches.

## Commit conventions

This repository uses Conventional Commits, enforced locally with Husky and Commitlint.

Install the Node development dependencies from the api directory:

```bash
npm install
```

Examples of valid commit messages:

```text
feat: add book search
fix(auth): handle expired sessions
docs: update project readme
test: add author request specs
```

Commit messages must use an allowed type, a lowercase subject, and a maximum header length of 72 characters.

## Project status

The current implementation covers book and author CRUD operations, their model validations and associations, and corresponding automated specifications.

Authentication, authorization, book image uploads, and additional catalogue capabilities are part of the ongoing development work.

## License

No license has been specified for this project yet.

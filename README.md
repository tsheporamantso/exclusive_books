# README

This README would normally document whatever steps are necessary to get the
application up and running.

Things you may want to cover:

* Ruby version

* System dependencies

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

## Local development

Copy the local PostgreSQL placeholders before running setup:

```sh
cp .env.example .env
docker compose up -d db
bin/setup
```

The example values are for local development only. `.env` is ignored by Git; do
not put production credentials in `.env.example`.

## Commit messages

Install the Node development dependencies with `npm install`. Husky then checks
each commit message against the Conventional Commits format using Commitlint.
For example: `feat: add book search` or `fix(auth): handle expired sessions`.

* ...

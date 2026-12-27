# Exclusive Books --- Database Entity Relationship Diagram

**Document:** Database ERD and schema reference\
**Project:** Exclusive Books\
**Status:** Current schema with separately identified planned purchasing
domain\
**Schema source:** `api/db/schema.rb`\
**Rails schema version:** `ActiveRecord::Schema[8.1]`\
**Schema version timestamp:** `2026_12_22_042500`\
**Last reviewed:** 27 December 2026

---

## 1. Purpose and scope

This document describes the PostgreSQL data model used by the Exclusive
Books Rails API.

It separates three things that should not be confused:

1.  **Implemented database structure** --- tables, columns,
    relationships, indexes, defaults and constraints present in the
    current Rails schema.
2.  **Rails infrastructure** --- Active Storage tables used to attach
    book images.
3.  **Planned purchasing domain** --- proposed `orders` and
    `order_items` entities. These are not implemented in the current
    schema and are shown separately.

The Rails API is the system of record for persisted catalogue, user and
purchasing data. The React application consumes the API; it does not own
the authoritative database.

> **Source-of-truth rule:** `api/db/schema.rb` and the database
> migrations define the implemented database structure. This document is
> explanatory documentation and must be updated when migrations change
> the schema.

## 2. Implemented domain ERD

The diagram below focuses on the business entities currently
implemented. Audit timestamps are documented in the data dictionary but
omitted from the diagram to keep the relationships readable.

```mermaid
erDiagram
    USERS ||--o{ AUTHORS : owns
    USERS ||--o{ BOOKS : manages
    AUTHORS ||--o{ BOOKS : writes

    USERS {
        bigint id PK
        string email UK "NOT NULL; default empty string"
        string encrypted_password "NOT NULL; default empty string"
        string jti UK "NOT NULL"
        string role "NOT NULL; default general_user"
        string reset_password_token UK "nullable"
        datetime reset_password_sent_at "nullable"
        datetime remember_created_at "nullable"
        string confirmation_token UK "nullable"
        datetime confirmed_at "nullable"
        datetime confirmation_sent_at "nullable"
        string unconfirmed_email "nullable"
        datetime created_at "NOT NULL"
        datetime updated_at "NOT NULL"
    }

    AUTHORS {
        bigint id PK
        string first_name "NOT NULL"
        string last_name "NOT NULL"
        string email UK "nullable; unique when present"
        string contact_number "nullable"
        date date_of_birth "NOT NULL; must not be in future"
        bigint user_id FK "NOT NULL"
        datetime created_at "NOT NULL"
        datetime updated_at "NOT NULL"
    }

    BOOKS {
        bigint id PK
        string title "NOT NULL"
        decimal price "precision 10 scale 2; nullable"
        string synopsis "NOT NULL"
        decimal ratings "precision 3 scale 2; NOT NULL"
        string category "NOT NULL"
        date published_year "NOT NULL; must not be in future"
        bigint author_id FK "NOT NULL"
        bigint user_id FK "NOT NULL"
        datetime created_at "NOT NULL"
        datetime updated_at "NOT NULL"
    }
```

### 2.1 Relationship cardinality

---

Relationship Cardinality Meaning

---

User → Authors One-to-many A user can own/manage
multiple author
records. Each author
belongs to one user.

User → Books One-to-many A user can own/manage
multiple book records.
Each book belongs to
one user.

Author → Books One-to-many An author can be
associated with
multiple books. Each
book references one
author.

---

The `user_id` foreign keys represent record ownership/management. They
do **not** mean general users can only browse their own catalogue
records. Catalogue visibility and write permissions are application
authorization rules.

## 3. Rails infrastructure: Active Storage

Active Storage is included in the database schema because book images
are persisted through Rails Active Storage. These tables are framework
infrastructure rather than core bookstore domain entities.

```mermaid
erDiagram
    ACTIVE_STORAGE_BLOBS ||--o{ ACTIVE_STORAGE_ATTACHMENTS : has
    ACTIVE_STORAGE_BLOBS ||--o{ ACTIVE_STORAGE_VARIANT_RECORDS : has

    ACTIVE_STORAGE_BLOBS {
        bigint id PK
        string key UK "NOT NULL"
        string filename "NOT NULL"
        string content_type "nullable"
        text metadata "nullable"
        string service_name "NOT NULL"
        bigint byte_size "NOT NULL"
        string checksum "nullable"
        datetime created_at "NOT NULL"
    }

    ACTIVE_STORAGE_ATTACHMENTS {
        bigint id PK
        string name "NOT NULL"
        string record_type "NOT NULL; polymorphic"
        bigint record_id "NOT NULL; polymorphic"
        bigint blob_id FK "NOT NULL"
        datetime created_at "NOT NULL"
    }

    ACTIVE_STORAGE_VARIANT_RECORDS {
        bigint id PK
        bigint blob_id FK "NOT NULL"
        string variation_digest "NOT NULL"
    }
```

**Polymorphic association note:**
`active_storage_attachments.record_type` and `record_id` identify the
attachable Rails model and record. The target record is not represented
by a conventional foreign-key constraint. The attachment has a real
foreign key to `active_storage_blobs`.

## 4. Planned purchasing domain --- not yet implemented

The current schema does **not** contain `orders` or `order_items`. The
following is a conceptual target for the checkout domain, not a
representation of existing tables or approved migrations.

```mermaid
erDiagram
    USERS ||--o{ ORDERS : places
    ORDERS ||--|{ ORDER_ITEMS : contains
    BOOKS ||--o{ ORDER_ITEMS : referenced_by

    USERS {
        bigint id PK
    }

    ORDERS {
        bigint id PK
        bigint user_id FK
        string status "proposed"
        decimal subtotal "proposed"
        decimal delivery_fee "proposed"
        decimal total "proposed"
        string currency "proposed"
        datetime placed_at "proposed"
        datetime created_at
        datetime updated_at
    }

    ORDER_ITEMS {
        bigint id PK
        bigint order_id FK
        bigint book_id FK
        integer quantity "proposed"
        decimal unit_price "purchase-time price snapshot"
        datetime created_at
        datetime updated_at
    }

    BOOKS {
        bigint id PK
    }
```

### 4.1 Purchasing design considerations

- Each order belongs to exactly one user; a user can place multiple
  orders.
- Each order contains one or more order items once it has been checked
  out. If the application later needs draft/empty orders, that
  lifecycle rule should be reflected in the model and constraints.
- Each order item belongs to one order and references one catalogue
  book.
- `order_items.unit_price` should preserve the price charged at
  purchase time. Historical order totals must not change when the
  catalogue book price changes.
- `quantity` should be a positive integer, enforced at the database
  level.
- Monetary values should use fixed-precision decimal columns, not
  floating-point columns.
- The API must calculate and validate order totals from trusted
  server-side book prices and quantities. The React client must not be
  trusted to submit the payable total.
- The final order status lifecycle, currency strategy, delivery
  fields, payment references and deletion/retention rules must be
  decided before migrations are written.

The diagram intentionally does not show a payments table. Payment
persistence and the relationship between a payment record and an order
should be designed when the payment workflow is implemented.

## 5. Implemented schema reference

The following tables and attributes are taken from the current
`api/db/schema.rb`. `PK` denotes the Rails-generated primary key
(`id`). `FK` denotes a foreign key. Unless stated otherwise, columns are
nullable and have no database default.

### 5.1 `users`

Column PostgreSQL type Null? Default / constraint

---

`id` bigint No Primary key
`email` varchar No Default `''`; unique index
`encrypted_password` varchar No Default `''`
`reset_password_token` varchar Yes Unique index
`reset_password_sent_at` timestamp Yes ---
`remember_created_at` timestamp Yes ---
`confirmation_token` varchar Yes Unique index
`confirmed_at` timestamp Yes ---
`confirmation_sent_at` timestamp Yes ---
`unconfirmed_email` varchar Yes ---
`created_at` timestamp No ---
`updated_at` timestamp No ---
`jti` varchar No Unique index
`role` varchar No Default `'general_user'`

**Indexes:** unique indexes on `email`, `jti`, `confirmation_token` and
`reset_password_token`.

### 5.2 `authors`

Column PostgreSQL type Null? Default / constraint

---

`id` bigint No Primary key
`first_name` varchar No ---
`last_name` varchar No ---
`email` varchar Yes Unique index; format check when non-null
`contact_number` varchar Yes ---
`date_of_birth` date No Check: `date_of_birth <= CURRENT_DATE`
`created_at` timestamp No ---
`updated_at` timestamp No ---
`user_id` bigint No Foreign key to `users.id`; indexed

**Indexes:** unique index on `email`; non-unique index on `user_id`.

**Check constraints:** - `dob_not_in_future`:
`date_of_birth <= CURRENT_DATE`. - `email_format_check`: database
regular-expression check for email format. Since `email` is nullable,
the check does not make the field mandatory.

### 5.3 `books`

---

Column PostgreSQL type Null? Default / constraint

---

`id` bigint No Primary key

`title` varchar No ---

`price` numeric(10,2) Yes No database default or check
constraint shown

`created_at` timestamp No ---

`updated_at` timestamp No ---

`synopsis` varchar No ---

`ratings` numeric(3,2) No No database default or check
constraint shown

`category` varchar No Expression index on
`lower(category)`

`author_id` bigint No Foreign key to `authors.id`;
indexed

`published_year` date No Check:
`published_year <= CURRENT_DATE`

`user_id` bigint No Foreign key to `users.id`; indexed

---

**Indexes:** non-unique indexes on `author_id` and `user_id`; expression
index on `lower(category)`.

**Check constraint:** - `published_year_not_in_future`:
`published_year <= CURRENT_DATE`.

**Important:** The schema permits `price` to be `NULL`, and the schema
excerpt contains no database check enforcing a positive price or a
ratings range. Such rules may exist as Rails model validations; model
validations and database constraints should be documented separately.

### 5.4 `active_storage_blobs`

Column PostgreSQL type Null? Default / constraint

---

`id` bigint No Primary key
`key` varchar No Unique index
`filename` varchar No ---
`content_type` varchar Yes ---
`metadata` text Yes ---
`service_name` varchar No ---
`byte_size` bigint No ---
`checksum` varchar Yes ---
`created_at` timestamp No ---

**Indexes:** unique index on `key`.

### 5.5 `active_storage_attachments`

---

Column PostgreSQL type Null? Default / constraint

---

`id` bigint No Primary key

`name` varchar No ---

`record_type` varchar No Polymorphic record type

`record_id` bigint No Polymorphic record
identifier

`blob_id` bigint No Foreign key to
`active_storage_blobs.id`;
indexed

`created_at` timestamp No ---

---

**Indexes:** non-unique index on `blob_id`; unique composite index on
(`record_type`, `record_id`, `name`, `blob_id`).

### 5.6 `active_storage_variant_records`

Column PostgreSQL type Null? Default / constraint

---

`id` bigint No Primary key
`blob_id` bigint No Foreign key to `active_storage_blobs.id`
`variation_digest` varchar No ---

**Indexes:** unique composite index on (`blob_id`, `variation_digest`).

## 6. Foreign-key summary

---

Child table Foreign-key Parent table Parent key
column

---

`authors` `user_id` `users` `id`

`books` `author_id` `authors` `id`

`books` `user_id` `users` `id`

`active_storage_attachments` `blob_id` `active_storage_blobs` `id`

`active_storage_variant_records` `blob_id` `active_storage_blobs` `id`

---

## 7. Database constraints versus application validations

This ERD documents database-enforced constraints from `schema.rb`. Rails
model validations are a separate layer.

For example, a Rails validation such as `price > 0` does not by itself
prevent invalid data from being written through SQL or another database
client. If a rule must always hold, consider enforcing it with a
database constraint as well as an application validation.

Before describing any rule as a database guarantee, verify that it
exists in a migration and in the generated schema.

## 8. Maintenance

Update this document when: - a migration adds, removes or changes a
table or column; - a foreign key, index, unique constraint, default or
check constraint changes; - a domain relationship changes; - the
checkout or payment model is implemented.

When purchasing tables are implemented, move their ERD from the planned
section into the implemented domain ERD and replace the proposed fields
with the exact generated schema.

**Recommended review command:**

```bash
cd api
bin/rails db:schema:dump
git diff -- db/schema.rb
```

Do not edit `schema.rb` manually. Use migrations, then regenerate the
schema.


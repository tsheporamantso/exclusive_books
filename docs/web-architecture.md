# Web Application Architecture

**Project:** Exclusive Books  
**Document:** Web Application Architecture  
**Status:** Initial architecture decisions  
**Last updated:** 24 December 2026

## 1. Overview

Exclusive Books uses a monorepo architecture containing two independently managed applications:

- `api/` — Ruby on Rails API responsible for business logic, data persistence, authentication, authorization and application services.
- `web/` — React application responsible for the user interface and client-side interactions.

The web application communicates with the Rails API over HTTP using JSON.

The objective is to maintain a clear separation of responsibilities while allowing both applications to evolve within the same repository.

## 2. High-level architecture

```text
                 EXCLUSIVE BOOKS
                    MONOREPO
                       |
          +------------+------------+
          |                         |
        api/                       web/
    Rails API                   React App
          |                         |
          |       HTTP / JSON       |
          +<----------------------->+
          |                         |
      PostgreSQL              User Interface
          |                         |
    Business Logic              State Management
    Authentication              Routing
    Authorization               Presentation
    Order Processing
    Payments
```

### Responsibilities

**Rails API (`api/`)**

- Expose versioned REST API endpoints.
- Manage application data and database persistence.
- Enforce business rules and validations.
- Handle authentication and authorization.
- Manage books, authors, users, carts and orders.
- Calculate order totals and enforce pricing rules.
- Integrate with payment and other external services.

**React Web (`web/`)**

- Present the application interface.
- Allow users to browse books and authors.
- Handle user interactions and navigation.
- Communicate with the Rails API.
- Manage server state and client-side application state.
- Support authentication, shopping cart and checkout experiences.

The Rails API remains the authoritative source for business rules and application data. The React application must not be trusted to enforce business-critical rules.

## 3. Technology stack

| Concern | Technology | Purpose |
|---|---|---|
| Frontend framework | React | Build the user interface |
| Language | TypeScript | Type-safe application development |
| Build tool | Vite | Development server and production builds |
| Styling | Tailwind CSS | Utility-first CSS styling |
| UI component library | shadcn/ui (planned) | Accessible, reusable UI components |
| Server state | TanStack Query | Fetching, caching and synchronising API data |
| Client state | Zustand | Managing shared client-side state |
| Local component state | React state | Managing isolated component interactions |
| Backend | Ruby on Rails | API and business logic |
| Database | PostgreSQL | Persistent application data |
| API communication | HTTP / JSON | Communication between React and Rails |

## 4. State management strategy

State will be separated according to its responsibility rather than placing all application state in one state-management library.

### 4.1 Server state — TanStack Query

TanStack Query will manage data originating from the Rails API.

Examples include:

- Books and book details.
- Authors and author details.
- User profile information.
- Orders and order history.
- Other resources retrieved from the API.

Responsibilities include:

- Fetching API data.
- Caching responses.
- Managing loading and error states.
- Refetching stale data.
- Invalidating and updating cached data after mutations.

The API remains the source of truth for this information.

### 4.2 Client state — Zustand

Zustand will manage shared client-side state that does not need to be independently fetched from the server.

Examples include:

- Shopping cart interactions.
- Selected items and quantities before checkout.
- Temporary checkout interface state.
- Shared UI preferences where necessary.

Zustand will not replace TanStack Query or become a second source of truth for server-managed resources.

Sensitive authentication tokens will require a deliberate storage and security strategy. They should not automatically be persisted using browser storage.

### 4.3 Local component state — React

React's built-in `useState` and `useReducer` will handle state that belongs to individual components.

Examples include:

- Form input values.
- Dropdown visibility.
- Modal visibility.
- Temporary component interactions.

**Guiding principle:**

- Server state belongs to TanStack Query.
- Shared client state belongs to Zustand.
- Local component state belongs to React.

## 5. API communication

The React application will consume the Rails API through HTTP requests.

The API will expose versioned endpoints under:

```text
/api/v1/
```

The web application will communicate with these endpoints using JSON.

The architecture should support:

- Centralised API communication conventions.
- Consistent error handling.
- Appropriate handling of loading and failed requests.
- Environment-specific API configuration.
- Authentication credentials where required.

The API client implementation and request conventions will be documented as they are introduced.

## 6. Authentication and authorization

Authentication and authorization are enforced by the Rails API.

The React application may provide different interfaces based on the authenticated user's role, but frontend restrictions are not security controls.

The API must independently verify permissions for every protected operation.

Current product roles include:

- **Admin:** Can manage books and authors.
- **General user:** Can browse and view the catalogue, and access their own account and order-related functionality.

Future implementation must ensure that users cannot access or modify another user's protected resources.

Authentication token handling, session lifecycle and secure credential storage will be documented when the implementation approach is finalised.

## 7. Shopping cart and checkout

The shopping experience will separate temporary client-side interactions from authoritative server-side order processing.

The intended responsibilities are:

**React application:**
- Allow users to select books.
- Manage cart interactions.
- Display selected items and quantities.
- Present checkout information.
- Communicate checkout requests to the API.

**Rails API:**
- Validate requested products.
- Verify current prices and availability.
- Calculate authoritative order totals.
- Create and manage orders.
- Enforce ownership and access permissions.
- Coordinate payment processing.

The frontend must never be trusted to determine the final payable amount.

## 8. Error handling, loading states and UI consistency

The web application should provide consistent feedback when communicating with the API.

This includes:

- Loading indicators while data is being retrieved.
- Clear error messages when requests fail.
- Appropriate empty states when no data is available.
- Validation feedback for user-submitted forms.
- Handling expired or invalid authentication credentials.

**UI implementation approach:**

Tailwind CSS will provide the styling foundation, while shadcn/ui is the intended component library for reusable and accessible interface components.

Components should be customised where necessary to maintain a consistent Exclusive Books visual identity.

Errors should be handled consistently without exposing sensitive backend information to users.

## 9. Testing strategy

Testing will cover the web application's important behaviours and integration boundaries.

The initial testing approach includes:

- Component tests.
- Tests for application state and user interactions.
- Tests for API-dependent behaviour.
- Tests for important user journeys as the application grows.

The frontend test tooling and conventions will be documented alongside their implementation.

## 10. Architectural decisions and rationale

The following decisions establish the initial direction of the web application.

| Decision | Rationale |
|---|---|
| React for the web application | Component-based UI development |
| TypeScript | Improve type safety and maintainability |
| Vite for tooling | Modern development and build tooling |
| Tailwind CSS | Consistent utility-first styling |
| shadcn/ui | Reusable and accessible UI components |
| TanStack Query for server state | Dedicated API data fetching and caching |
| Zustand for shared client state | Lightweight shared state management |
| React state for local interactions | Avoid unnecessary global state |
| Rails API as source of truth | Centralised business rules and data integrity |
| Monorepo structure | Keep API and web applications within one repository while maintaining separation |

### Alternatives considered

**Redux Toolkit:** Considered for client-side state management. Zustand was selected as the initial approach because the current application does not require Redux's additional structure.

**Using Zustand for all state:** Not selected because server-managed data benefits from TanStack Query's dedicated caching and synchronisation capabilities.

These decisions can be revisited if the application's complexity or requirements change.

## 11. Future considerations

The following areas require further implementation decisions:

- Frontend routing.
- API client implementation.
- Authentication and token lifecycle.
- Form handling and validation.
- shadcn/ui integration and component conventions.
- Frontend deployment strategy.
- End-to-end testing.

These are not assumed to be completed simply because they appear in this document.

## 12. Architecture principles

The web application will follow these principles:

1. Maintain a clear separation between frontend and backend responsibilities.
2. Keep business logic and data integrity enforcement in the Rails API.
3. Use the right state-management tool for the right kind of state.
4. Avoid unnecessary dependencies and architectural complexity.
5. Prefer maintainable, testable and readable implementations.
6. Document significant architectural decisions and their rationale.
7. Evolve the architecture as actual product requirements emerge.

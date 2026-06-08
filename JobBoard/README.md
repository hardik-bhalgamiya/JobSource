# JobBoard — iOS Application

A production-quality iOS application for browsing and searching job listings, built with SwiftUI and modern Swift concurrency.

---

## Setup Instructions



## Architecture

### Pattern: MVVM + Service Layer



### Key Design Decisions

#### 1. Protocol-Driven Service Layer
`JobServiceProtocol` abstracts all data fetching. `MockJobService` (used in development and tests) and `NetworkJobService` (for production) both conform to this protocol. Switching between them requires a single change in `DependencyContainer`.

#### 2. DependencyContainer
A single `DependencyContainer` object is created at app startup and injected via SwiftUI's `.environmentObject`. It owns services as lazy singletons and exposes factory methods for ViewModels. This avoids global state while remaining simple — no third-party DI framework needed.

#### 3. ViewState<T> Enum
All async screens use a `ViewState<T>` enum:
```swift
enum ViewState<T> {
    case idle
    case loading
    case success(T)
    case empty
    case failure(AppError)
}
```
This makes impossible states unrepresentable and ensures every loading lifecycle is explicitly handled in the UI.

#### 4. async/await + Combine
- **async/await** handles all service calls (simple, readable, structured concurrency).
- **Combine** handles search debouncing — a `debounce(for: .milliseconds(350))` pipeline on `$searchQuery` prevents excessive API calls while the user types.
- Tasks are cancelled on new searches to avoid stale results.

#### 5. @MainActor on ViewModels
All ViewModels are annotated `@MainActor`, ensuring `@Published` property mutations always happen on the main thread without manual `DispatchQueue.main.async` calls.

---


## Testing

### Strategy

| Layer | Approach |
|---|---|
| ViewModels | Unit tested with `MockJobServiceStub` (spy + stub) |
| Service Layer | `MockJobService` tested with filter/sort logic |
| Domain Models | Pure logic tested (salary formatting, `postedAgo`, enums) |
| Persistence | `SavedJobsStore` tested for save/remove/idempotency |

### Test Count: 66 tests across 5 test files
Business logic coverage exceeds 70% target.

### Test Double Design
`MockJobServiceStub` is both a **stub** (configurable return values / errors) and a **spy** (records call count, last arguments). This allows testing both *outcomes* and *interactions*.

---

## Data Source

The app ships with **10 rich mock job listings** from real companies (Stripe, Airbnb, Figma, Apple, etc.) with realistic salaries, descriptions, requirements, and benefits. The `NetworkJobService` stub shows exactly how to wire a real REST API — swap it in via `DependencyContainer` with zero changes to ViewModels or Views.

---


## Extending to Production

| Feature | How to Add |
|---|---|
| Real API | Replace `MockJobService` with `NetworkJobService(baseURL:)` in `DependencyContainer` |
| Pagination | Add `page: Int` to `fetchJobs` protocol; ViewModel accumulates pages |
| Authentication | Add `AuthService` protocol; inject token into `NetworkJobService` headers |
| Image loading | Use `AsyncImage` with company `logoURL`; add placeholder in `CompanyLogoView` |
| Deep linking | Add `.onOpenURL` in `JobBoardApp` to navigate to a specific job by ID |
| Analytics | Add `AnalyticsService` protocol; call from ViewModel on key actions |

---


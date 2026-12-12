# StreetMenu

[![CI](https://github.com/Abdullahcan/StreetMenu/actions/workflows/ci.yml/badge.svg)](https://github.com/Abdullahcan/StreetMenu/actions/workflows/ci.yml)
![Swift 6](https://img.shields.io/badge/Swift-6-orange) ![iOS 17+](https://img.shields.io/badge/iOS-17%2B-blue) ![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-purple)

A small street-food ordering app built with **SwiftUI**, showing how I structure production iOS code: MVVM, async/await, Swift 6 strict concurrency, unit tests and CI.

> Demo project. Menu data is bundled locally; no real orders are sent.

<p align="center">
  <img src="docs/menu.png" width="240" alt="Menu screen">
  <img src="docs/detail.png" width="240" alt="Item detail screen">
  <img src="docs/cart.png" width="240" alt="Cart screen">
</p>

## Features
- Menu grouped by category, with category chips and live search
- Item detail screen with add-to-cart and quantity stepper
- Cart with subtotal, delivery fee and free-delivery threshold
- Loading, empty, error and retry states
- Sold-out items and per-item quantity limits

## Architecture
```
StreetMenu/
├── App/          App entry and tab layout
├── Models/       MenuItem, MenuCategory, currency formatting
├── Services/     MenuService protocol + bundled JSON implementation
├── Stores/       Cart — observable, UI-independent business rules
├── ViewModels/   MenuViewModel — loading state, search and filtering
└── Views/        SwiftUI screens
```
- **MVVM with `@Observable`.** View models and the cart are `@MainActor` classes; views stay thin.
- **Protocol-based services.** `MenuService` is injected, so tests use a stub and a real API can replace the bundled JSON without touching the UI.
- **Money as integers.** Prices are stored in kuruş (`Int`) to avoid floating-point rounding errors, and formatted as `₺` only at the edge.
- **Swift 6 strict concurrency** is enabled for the whole project.

## Tests
Written with **Swift Testing** (`StreetMenuTests/`):
- `CartTests` — quantities, limits, sold-out items, delivery fee rules
- `MenuViewModelTests` — success/failure states, search, category filtering, JSON decoding

Run locally:
```bash
xcodebuild test -project StreetMenu.xcodeproj -scheme StreetMenu \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```
Every push runs the same command on GitHub Actions (`.github/workflows/ci.yml`).

## Project setup
The Xcode project is generated from `project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen). After changing the file structure:
```bash
xcodegen generate
```

## Author
**Abdullahcan Elibol** — Mobile & Web Developer · [canelibol.com.tr](https://canelibol.com.tr) · [LinkedIn](https://www.linkedin.com/in/can-elibol-aa836b18b)

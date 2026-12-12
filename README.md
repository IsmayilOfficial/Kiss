<p align="center">
  <img src="assets/kiss-logo.svg" width="112" alt="Kiss app logo" />
</p>

<h1 align="center">Kiss</h1>
<p align="center"><strong>Find your spark.</strong><br />A dating app concept, rebuilt with SwiftUI.</p>

<p align="center">
  <img alt="Platform" src="https://img.shields.io/badge/platform-iOS-111827?style=for-the-badge&logo=apple&logoColor=white" />
  <img alt="Language" src="https://img.shields.io/badge/language-Swift-orange?style=for-the-badge&logo=swift&logoColor=white" />
  <img alt="UI" src="https://img.shields.io/badge/UI-SwiftUI-6E5BFF?style=for-the-badge" />
  <img alt="Status" src="https://img.shields.io/badge/status-in%20modernization-EC4899?style=for-the-badge" />
</p>

---

## About

Kiss is a dating app project created by **Ismayil Tahmazov** in June 2020. This repository is where the original app is being revived: keeping the original idea while rebuilding the experience with a cleaner interface, more thoughtful interactions, and a stronger technical foundation.

The current redesign is a UI prototype. Profile examples and swipe actions are local demo content; they are not real users, likes, matches, or messages.

## Phase 2 — Modern interface

- Fresh Kiss visual identity with a pink-to-violet heart mark.
- Redesigned discovery screen with a profile card, location, bio, and interest chips.
- Swipe left to pass and right to like.
- Action buttons for rewind, pass, super-like, and like.
- Lightweight match-style feedback for local demo interactions.
- Three-step first-run introduction with a skip option and a local completion flag.
- Preferences, likes, chats, and profile entry points with honest “coming next” states.
- Layout and controls built with SwiftUI, keeping the existing iOS 13.5 deployment target in mind.

## Visual preview

The image below is a **static design mockup** of the planned Kiss discovery experience. It is included so visitors can review the visual direction without running Xcode. It is not a screenshot captured from the running iOS app.

<p align="center">
  <img src="docs/images/kiss-discover-preview.svg" alt="Kiss discovery screen design mockup showing a profile card and action buttons" width="420" />
</p>

## Animated interaction preview

This lightweight SVG simulation illustrates the intended profile-card swipe interaction. It is an animated design concept, **not a screen recording of the running iOS app**; real device footage can be added after the project is built and launched in Xcode.

<p align="center">
  <img src="docs/images/kiss-swipe-simulation.svg" alt="Animated concept showing a Kiss profile card swiping to like" width="420" />
</p>

## Design vision

See [the Kiss design vision and future roadmap](docs/DESIGN-VISION.md) for the product direction, screen map, design principles, and planned phases.

## Project roadmap

| Phase | Focus | Status |
|---|---|---|
| 1 | Architecture and technical audit | Completed |
| 2 | Modern SwiftUI redesign and brand identity | Completed |
| 3 | Discovery engine and swipe state | Completed |
| 4 | Profiles and authentication | In progress |
| 5 | Real matches and messaging | Planned |
| 6 | Firebase backend, security and privacy | Planned |
| 7 | Accessibility, testing and release polish | Planned |

## Technology

- **Swift / SwiftUI** — native iOS interface.
- **UIKit lifecycle** — existing app entry point.
- **Firebase Authentication / Firestore** — email/password account flows plus the existing Firestore integration; profile data is still local.
- **SDWebImageSwiftUI** — remote profile image rendering in the discovery prototype.
- **Xcode** — project and asset management.

## Phase 2 implementation progress

- Extracted the discovery profile presentation and swipe gesture handling into a reusable `KissProfileCard` SwiftUI view in `ContentView.swift`.
- Added a three-page onboarding flow with animated page changes, progress indicators, a skip action, and local completion persistence through `UserDefaults`.
- Corrected Swift string interpolation and key-path syntax in the profile and onboarding views.
- Kept profile data supplied by the parent view and exposed swipe outcomes through callbacks, making the card easier to reuse and test.
- The current profiles and interactions remain local demonstration data; no real account, match, or messaging service is connected.

## Phase 3 — Discovery engine

The discovery screen now uses a deterministic local decision engine instead of wrapping through the same sample profiles indefinitely.

- Tracks pass, like, and super-like decisions by profile ID.
- Advances to the next undecided profile and prevents duplicate decisions while a swipe animation is running.
- Maintains an action history so the rewind button reverses the most recent decision.
- Persists local decisions and undo history with `UserDefaults`, so the demo state survives app relaunches.
- Filters undecided profiles by a configurable age range and maximum distance.
- Persists discovery preferences locally and distinguishes an empty filtered result from a fully reviewed deck.
- Shows an explicit end-of-deck state after all demo profiles have been reviewed.
- Provides a reset action to replay the local demo deck.
- Labels feedback as a local demo decision; it does not imply a real like, mutual match, or server write.

This phase is still a client-side prototype. Decisions, undo history, and discovery preferences persist locally with `UserDefaults`; they are not synchronized with Firebase or any server. Backend-backed discovery remains future work.

## Phase 4 — Profiles and authentication

The first Phase 4 increment adds an editable personal profile screen.

- Edit display name, age, city, bio, interests, and an optional profile-photo URL.
- Validate the required name, city, and bio fields before saving.
- Persist the profile locally with `UserDefaults`, including across app relaunches.
- Keep profile data separate from the sample discovery profiles.
- Add Firebase Email/Password account creation and sign-in, with a Firebase auth-state listener.
- Add password-reset email, email-verification delivery/resend, and sign-out.
- Show the signed-in email and verification state from Firebase's current user.
- Keep profile details device-local; authentication does not yet upload profile fields or photos.

**Authentication setup required before testing:**
1. In Firebase Console, open the Firebase project used by this app and enable **Authentication → Sign-in method → Email/Password**.
2. Confirm the matching `GoogleService-Info.plist` is available at the path referenced by the Xcode project.
3. From the `Kiss` directory run `pod install` to install Firebase Auth and refresh `Podfile.lock`.
4. Open `Kiss.xcworkspace` (not the `.xcodeproj`) in Xcode.

The app currently uses the legacy Firebase 6.27.0 dependency generation to match the existing Firestore integration. This is an intentional compatibility step, not a Firebase SDK upgrade. Account creation, sign-in, password reset, and email verification require the Firebase project configuration and network access. Profile sync, photo upload/storage, and server-side profile records remain future work.

## Tools used for this update

- **GitHub** — repository inspection, branch creation, and source/README updates.
- **SwiftUI** — rebuilt the discovery screen and interactions.
- **SDWebImageSwiftUI** — profile image loading using the dependency already present in the project.
- **SVG** — created a scalable Kiss logo mark for the README.
- **GitHub** — committed the reusable profile-card refactor, onboarding flow, visual previews, and README updates.
- **Swift / SwiftUI** — implemented the local discovery decision state, undo history, and end-of-deck experience.
- **SwiftUI** — added a validated, editable personal profile form with local persistence.
- **Firebase Authentication** — added email/password account creation, sign-in, password reset, verification email, auth-state observation, and sign-out. The Firebase Console provider and local CocoaPods installation must be configured before testing.
- **SVG** — created repository-hosted static and animated design previews for the README.

> Build status: the source changes have not been compiled in Xcode in this environment. Run `cd Kiss && pod install`, open `Kiss.xcworkspace`, configure the Firebase Email/Password provider, and build on macOS before shipping. No Firebase profile database, photo storage, or discovery backend has been added.

## Creator

**Ismayil Tahmazov** is a QA Engineer (Manual & Automation) and Software Developer focused on test automation and building simple, useful tools like Kiss.

His technical toolkit includes **JavaScript, React, Python, Playwright, Selenium, Cucumber, Postman, Jira, and Git**. His interests include test automation, web applications, clean and simple tools that save time, game engines, and interactive projects.

Ismayil created Kiss with the goal of making everyday experiences simpler, faster, and more distraction-free. His vision is for Kiss to become a reliable tool people can use every day.

**Public profiles:** [GitHub](https://github.com/IsmayilOfficial) · [LinkedIn](https://www.linkedin.com/in/ismayil-tahmazov-3bab17141) · [Portfolio](https://color-shifting-portfolio.lovable.app)

---

<p align="center">Made with ❤️ while bringing Kiss back to life.</p>

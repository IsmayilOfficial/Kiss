# Kiss — Design vision

This document records the visual direction for the modernization of Kiss. The accompanying concept board is an exploration of the intended product experience, not a claim that every screen or backend feature is already implemented.

## Product direction

**Positioning:** a warm, modern dating experience that feels personal, safe, and effortless.

**Brand line:** Swipe. Match. Connect.

**Visual language**
- Primary palette: vivid rose, magenta, and deep violet, balanced with warm off-white surfaces.
- Typography: SF Pro system typography; bold display headlines and readable body text.
- Shape language: generous rounded cards, soft shadows, pill-shaped interest chips, and restrained gradients.
- Motion: responsive card gestures, subtle feedback, and clear reduced-motion alternatives.
- Accessibility: strong contrast, Dynamic Type support, VoiceOver labels, and comfortable touch targets.

## Experience map

| Screen | Purpose | Planned experience |
|---|---|---|
| Discover | Find people | Profile cards, interests, location, pass/like/super-like |
| Match | Celebrate mutual interest | Match moment and clear next actions |
| Chat | Start a conversation | Conversation list, message thread, delivery states |
| Profile | Express yourself | Photos, bio, interests, preferences, privacy controls |

## Roadmap

1. **Foundation and audit** — understand the legacy app, dependencies, deployment target, and configuration.
2. **Visual redesign** — establish Kiss branding, reusable SwiftUI components, and the discovery experience.
3. **Discovery engine** — reliable local swipe decisions, undo history, end-of-deck handling, local persistence, and age/distance preferences are implemented. Backend persistence remains future work.
4. **Profiles and authentication** — an editable local profile form is implemented with validation and device-only persistence. Firebase Email/Password account creation, sign-in, password reset, email verification, and sign-out are wired to Firebase Auth. Cloud profile sync and photo upload remain future work.
5. **Matches and messaging** — mutual-match logic, conversations, realtime messaging, and notifications.
6. **Backend and trust** — Firebase data model, security rules, reporting/blocking, privacy, and abuse prevention.
7. **Production readiness** — accessibility, automated tests, performance, analytics, documentation, and release checks.

## Implementation principles

- Keep UI state and backend services separate.
- Do not present demo profiles, likes, or messages as real users or production functionality.
- Keep secrets and Firebase configuration out of source control.
- Design privacy, consent, blocking, and reporting into the product rather than treating them as later polish.
- Validate the deployment target and compile in Xcode after each implementation phase.

## Tools and technologies

**Used in the modernization work:** Swift, SwiftUI, UIKit (existing app lifecycle), GitHub, Xcode project structure, and SVG for scalable branding and repository-hosted visual previews.

**Existing project integrations to verify during implementation:** Firebase/Firestore and SDWebImageSwiftUI.

The concept board is a visual north star. The roadmap above is the implementation plan; future phases must update this document and the root README with actual changes and tools used.

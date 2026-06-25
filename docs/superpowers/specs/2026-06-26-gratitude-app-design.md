# Unfold — Design Spec
**Date:** 2026-06-26
**Status:** Approved

---

## Overview

**App Name:** Unfold
**Tagline:** "365 questions to know yourself, one day at a time"

A science-based gratitude and wellbeing app that surfaces one question per day via a lock screen widget. Users tap the widget to open the app and write their answer directly. No sign-up, no push notifications, no AI — just a quiet daily practice.

---

## Core Principles

- No sign-up or login — use immediately on launch
- All data stored on-device only (no server)
- No AI — fixed questions, user writes the answers
- Each interaction takes 30 seconds or less
- Apple-native aesthetic: system fonts, generous whitespace, clean layouts
- Ads are restrained: only shown immediately after saving a record — never during writing, viewing a question, or on the widget

---

## Tech Stack

| Item | Choice | Reason |
|------|--------|--------|
| UI Framework | SwiftUI | Apple's recommended modern approach; best for native feel |
| Data Persistence | SwiftData | iOS 17+, minimal boilerplate, simple model |
| Widget | WidgetKit | Apple's official lock screen widget framework |
| Ads | Google AdMob | iOS ad standard, free to integrate |
| Minimum iOS | iOS 17 | Covers 90%+ of users as of 2026 |
| Platform | iPhone only | Android handled separately if needed later |

---

## Screen Structure

No tab bar. Three screens connected in sequence.

```
[Lock Screen Widget]
        ↓ tap
[Screen 1: Today] ──→ [Screen 2: Record List] ──→ [Screen 3: Settings]
                               ↓
                       [Record Detail View]
```

### Screen 1 — Today (Main)

- Top: Day N · Date (e.g. Day 47 · June 26)
- Center: Today's question (large, system font)
- Below: Text input field (pre-filled if already answered today)
- Bottom: Save button
- Top-right: Button to go to Record List (Screen 2)
- If already saved today: Save button changes to "Already written for today" and is disabled

**Post-save flow:**
1. Brief save confirmation message
2. If a record exists exactly 30 days ago → show "A month ago today, you wrote this..."
3. Full-screen interstitial ad (AdMob)
4. Return to Today screen

### Screen 2 — Record List

- Top: "N entries total · N days in a row"
- Cards in reverse chronological order
- Each card: date / Day N / question / answer preview
- Tap card → Record Detail View
- Top-right: Settings button (Screen 3)

### Record Detail View (opened from Screen 2)

- Date / Day N / category
- Full question text
- Full answer text
- Read-only — past records cannot be edited

### Screen 3 — Settings

- Remove ads purchase (placeholder for future release)
- App version info
- Kept as minimal as possible

---

## Lock Screen Widget

**Type:** Rectangular only (one variant)

**Display:**
```
Day 47
What's one small thing you're
grateful for today?
```

- System font, blends naturally with the lock screen
- Tap → deep links to Screen 1 (Today)
- Updates automatically at midnight with the next day's question

---

## Data Model

### Questions (bundled in app, not fetched from server)

```
Question {
  id: Int          // unique identifier
  dayNumber: Int   // 1–365 (assigned day)
  category: String // one of 17 categories
  text: String     // question text
}
```

- Embedded in app code at build time
- Adding or editing questions requires an app update

### User Records (on-device, SwiftData)

```
Entry {
  date: String     // primary key, "YYYY-MM-DD" format (one per day)
  questionId: Int  // which question was shown
  answer: String   // user's written answer
  savedAt: Date    // full timestamp of when saved
}
```

- One entry per calendar day
- Re-saving on the same day overwrites the existing entry

### Day Number Calculation

- First launch date = Day 1 (stored in UserDefaults)
- Today's Day = (today − first launch date) + 1
- Wraps around after 365 using modulo
- If fewer than 365 questions exist, wraps at the question count
- App deletion and reinstall resets the first launch date → Day 1 restarts (records are also deleted — intended behavior)

### Streak Calculation

- **Total entries:** total row count in the Entry table
- **Consecutive days:** count backward from today, stop at the first missing day

---

## Ad Strategy

| Location | Ads | Format |
|----------|-----|--------|
| Today screen (question view) | None | — |
| While writing | None | — |
| Lock screen widget | None | — |
| Immediately after saving | Yes | Interstitial (full-screen) |
| Record list | TBD later | Banner (optional) |

- v1.0: interstitial only
- Future: add banner option or paid "remove ads" upgrade

---

## Question Content Plan

**17 categories:**
People / "What if this didn't exist?" / Small & simple things / Body & senses / Myself / Good within difficulty / Anticipation / Depth of relationships / Achievement / Flow / Meaning / Growth / Nature / Giving / Self-care / Stillness / Hope

**Launch target:** 60–90 questions, distributed evenly across all 17 categories
**Long-term goal:** 365 questions, added gradually via app updates

**Day assignment rule:** Categories are spread evenly across the year so each day feels distinct in tone.

> **Note:** Question content must be written and day-assigned before the app ships. This is a content task independent of development and should be started in parallel.

---

## v1.0 Scope

**Included:**
- 3 screens (Today / Record List / Settings)
- Lock screen widget (Rectangular)
- Full-screen ad after saving
- "A month ago today" memory feature
- Streak display (total entries + consecutive days)
- 60–90 questions at launch

**Excluded (future releases):**
- Home screen widget
- Calendar-style record view
- Paid "remove ads" purchase
- Export records feature
- Android version

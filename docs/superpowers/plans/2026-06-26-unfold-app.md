# Unfold iOS App — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build "Unfold" — a native iOS app that shows one science-based self-reflection question per day via a lock screen widget, lets users write an answer, and stores all records locally on the device.

**Architecture:** SwiftUI app with a Widget Extension target sharing a QuestionBank module. Data persists via SwiftData (local only, no server). Navigation is stack-based with no tab bar — Today → RecordList → Settings, plus a RecordDetail sheet.

**Tech Stack:** Swift 5.9+, SwiftUI, SwiftData, WidgetKit, Google Mobile Ads SDK (AdMob), XCTest, Xcode 16+, iOS 17+

## Global Constraints

- Minimum deployment target: iOS 17.0
- No server, no network calls except AdMob ad loading
- All user data stored on-device via SwiftData only
- Question content is bundled in code — no remote fetch
- App display name: **Unfold**
- Language: English (US App Store)
- AdMob: interstitial ad shown only immediately after saving a record — never during writing, never on the widget
- Day 1 = first app launch date (stored in UserDefaults key `"firstLaunchDate"`)
- Entry date key format: `"yyyy-MM-dd"` string (not a Date timestamp)
- Past records are read-only — no editing of previous entries

---

## File Structure

```
Unfold/                              # Main app target
├── UnfoldApp.swift                  # App entry point, ModelContainer setup
├── Models/
│   ├── Question.swift               # Question value type
│   ├── Entry.swift                  # SwiftData @Model for user records
│   └── QuestionBank.swift           # All 85 bundled questions + lookup
├── Services/
│   ├── DayService.swift             # Install date tracking, day number calc
│   └── StreakService.swift          # Total count + consecutive days calc
├── Views/
│   ├── TodayView.swift              # Screen 1: today's question + input
│   ├── PostSaveView.swift           # Post-save: memory card + ad trigger
│   ├── RecordListView.swift         # Screen 2: record list + streak header
│   ├── RecordDetailView.swift       # Read-only record detail sheet
│   └── SettingsView.swift           # Screen 3: minimal settings
├── AdManager/
│   └── AdManager.swift             # AdMob interstitial wrapper
└── Info.plist                       # GADApplicationIdentifier added here

UnfoldWidget/                        # Widget extension target
├── UnfoldWidget.swift               # @main widget entry, configuration
├── UnfoldWidgetEntry.swift          # TimelineEntry struct
├── UnfoldWidgetView.swift           # Rectangular lock screen view
└── Info.plist

UnfoldTests/                         # Unit test target
├── DayServiceTests.swift
├── StreakServiceTests.swift
└── QuestionBankTests.swift
```

---

## Task 1: Xcode Project Setup

**Files:**
- Create: `Unfold.xcodeproj` (entire project)
- Create: `UnfoldWidget/` extension target
- Modify: `Unfold/Info.plist`
- Modify: `UnfoldWidget/Info.plist`

**Interfaces:**
- Produces: Buildable Xcode project with two targets (Unfold, UnfoldWidget) and one test target (UnfoldTests)

- [ ] **Step 1: Create the Xcode project**

  In Xcode: File → New → Project → iOS → App
  - Product Name: `Unfold`
  - Bundle Identifier: `com.yourname.unfold` (replace with your actual identifier)
  - Interface: SwiftUI
  - Storage: SwiftData
  - Include Tests: ✅
  - Language: Swift

- [ ] **Step 2: Add the Widget Extension target**

  File → New → Target → Widget Extension
  - Product Name: `UnfoldWidget`
  - Include Configuration Intent: ❌ (uncheck)
  - Activate scheme when prompted: Yes

- [ ] **Step 3: Add Google Mobile Ads SDK via Swift Package Manager**

  File → Add Package Dependencies → enter URL:
  ```
  https://github.com/googleads/swift-package-manager-google-mobile-ads
  ```
  Version: Up to Next Major from 11.0.0
  Add to target: **Unfold only** (not the widget)

- [ ] **Step 4: Set deployment target to iOS 17**

  In Project settings → General → Minimum Deployments:
  - Unfold target: iOS 17.0
  - UnfoldWidget target: iOS 17.0
  - UnfoldTests target: iOS 17.0

- [ ] **Step 5: Add AdMob App ID to Info.plist**

  In `Unfold/Info.plist`, add:
  ```xml
  <key>GADApplicationIdentifier</key>
  <string>ca-app-pub-3940256099942544~1458002511</string>
  ```
  *(This is Google's test App ID. Replace with your real App ID before release.)*

  Also add App Transport Security exception for AdMob:
  ```xml
  <key>NSAppTransportSecurity</key>
  <dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
  </dict>
  ```

- [ ] **Step 6: Verify the project builds**

  In Xcode: Product → Build (⌘B)
  Expected: Build Succeeded with 0 errors

- [ ] **Step 7: Commit**

  ```bash
  git add .
  git commit -m "feat: initial Xcode project setup with widget extension and AdMob"
  ```

---

## Task 2: Core Data Models

**Files:**
- Create: `Unfold/Models/Question.swift`
- Create: `Unfold/Models/Entry.swift`
- Modify: `Unfold/UnfoldApp.swift`

**Interfaces:**
- Produces:
  - `Question` struct with fields: `id: Int`, `dayNumber: Int`, `category: String`, `text: String`
  - `Entry` SwiftData model with fields: `date: String`, `questionId: Int`, `answer: String`, `savedAt: Date`
  - `ModelContainer` configured in `UnfoldApp` with `Entry.self`

- [ ] **Step 1: Create Question.swift**

  ```swift
  // Unfold/Models/Question.swift
  struct Question {
      let id: Int
      let dayNumber: Int
      let category: String
      let text: String
  }
  ```

- [ ] **Step 2: Create Entry.swift**

  ```swift
  // Unfold/Models/Entry.swift
  import SwiftData
  import Foundation

  @Model
  final class Entry {
      var date: String      // "yyyy-MM-dd" — primary key for one-per-day
      var questionId: Int
      var answer: String
      var savedAt: Date

      init(date: String, questionId: Int, answer: String, savedAt: Date = Date()) {
          self.date = date
          self.questionId = questionId
          self.answer = answer
          self.savedAt = savedAt
      }
  }
  ```

- [ ] **Step 3: Configure ModelContainer in UnfoldApp.swift**

  ```swift
  // Unfold/UnfoldApp.swift
  import SwiftUI
  import SwiftData
  import GoogleMobileAds

  @main
  struct UnfoldApp: App {
      init() {
          MobileAds.shared.start(completionHandler: nil)
      }

      var body: some Scene {
          WindowGroup {
              TodayView()
          }
          .modelContainer(for: Entry.self)
      }
  }
  ```

- [ ] **Step 4: Build to verify**

  Product → Build (⌘B)
  Expected: Build Succeeded

- [ ] **Step 5: Commit**

  ```bash
  git add Unfold/Models/ Unfold/UnfoldApp.swift
  git commit -m "feat: add Question and Entry models, configure SwiftData container"
  ```

---

## Task 3: Question Bank

**Files:**
- Create: `Unfold/Models/QuestionBank.swift`
- Create: `UnfoldTests/QuestionBankTests.swift`

**Interfaces:**
- Consumes: `Question` struct from Task 2
- Produces:
  - `QuestionBank.questions: [Question]` — all 85 questions
  - `QuestionBank.question(forDay day: Int) -> Question?` — lookup by day number

- [ ] **Step 1: Write the failing test**

  ```swift
  // UnfoldTests/QuestionBankTests.swift
  import XCTest
  @testable import Unfold

  final class QuestionBankTests: XCTestCase {
      func test_questionBankHas85Questions() {
          XCTAssertEqual(QuestionBank.questions.count, 85)
      }

      func test_questionForDay1IsFound() {
          let q = QuestionBank.question(forDay: 1)
          XCTAssertNotNil(q)
          XCTAssertEqual(q?.dayNumber, 1)
      }

      func test_questionForDay85IsFound() {
          let q = QuestionBank.question(forDay: 85)
          XCTAssertNotNil(q)
      }

      func test_questionForDay86ReturnsNil() {
          let q = QuestionBank.question(forDay: 86)
          XCTAssertNil(q)
      }

      func test_allDayNumbersAreUnique() {
          let dayNumbers = QuestionBank.questions.map { $0.dayNumber }
          let unique = Set(dayNumbers)
          XCTAssertEqual(dayNumbers.count, unique.count)
      }

      func test_allQuestionsHaveNonEmptyText() {
          for q in QuestionBank.questions {
              XCTAssertFalse(q.text.isEmpty, "Question \(q.id) has empty text")
          }
      }
  }
  ```

- [ ] **Step 2: Run test to verify it fails**

  Product → Test (⌘U)
  Expected: FAIL — "QuestionBank" not found

- [ ] **Step 3: Create QuestionBank.swift with all 85 questions**

  ```swift
  // Unfold/Models/QuestionBank.swift
  struct QuestionBank {
      static let questions: [Question] = [
          Question(id: 1,  dayNumber: 1,  category: "People",              text: "Who made you feel seen today, even in a small way?"),
          Question(id: 2,  dayNumber: 2,  category: "What if",             text: "What's one thing in your home you'd genuinely miss if it were gone?"),
          Question(id: 3,  dayNumber: 3,  category: "Small things",        text: "What's something you own that cost almost nothing but makes you inexplicably happy?"),
          Question(id: 4,  dayNumber: 4,  category: "Body & senses",       text: "What's something your body did well today that you didn't thank it for?"),
          Question(id: 5,  dayNumber: 5,  category: "Myself",              text: "What's a habit or quirk of yours that you've actually come to like?"),
          Question(id: 6,  dayNumber: 6,  category: "Good within difficulty", text: "What's something that went wrong recently but turned out fine — or even better than planned?"),
          Question(id: 7,  dayNumber: 7,  category: "Anticipation",        text: "What's something small you're looking forward to tomorrow?"),
          Question(id: 8,  dayNumber: 8,  category: "Depth of relationships", text: "Think of a friendship that has lasted a long time. What has kept it going?"),
          Question(id: 9,  dayNumber: 9,  category: "Achievement",         text: "What's something you did this week that was harder than it looked?"),
          Question(id: 10, dayNumber: 10, category: "Flow",                text: "When did time disappear for you recently?"),
          Question(id: 11, dayNumber: 11, category: "Meaning",             text: "What did you do today that felt like it actually mattered?"),
          Question(id: 12, dayNumber: 12, category: "Growth",              text: "What's something you're better at now than you were a year ago?"),
          Question(id: 13, dayNumber: 13, category: "Nature",              text: "What's something you noticed outside today — a color, a sound, a feeling?"),
          Question(id: 14, dayNumber: 14, category: "Giving",              text: "What's something small you did for someone else today or recently?"),
          Question(id: 15, dayNumber: 15, category: "Self-care",           text: "What's one thing you did for your body this week that felt good?"),
          Question(id: 16, dayNumber: 16, category: "Stillness",           text: "When did you last feel truly quiet inside?"),
          Question(id: 17, dayNumber: 17, category: "Hope",                text: "What's something small you're quietly hoping for this week?"),
          Question(id: 18, dayNumber: 18, category: "People",              text: "Think of someone who's been quietly there for you. What do you appreciate about them?"),
          Question(id: 19, dayNumber: 19, category: "What if",             text: "If you couldn't listen to music for a month, what would you miss most about it?"),
          Question(id: 20, dayNumber: 20, category: "Small things",        text: "What's a texture, color, or sound you noticed today that you usually just walk past?"),
          Question(id: 21, dayNumber: 21, category: "Body & senses",       text: "What smell instantly takes you somewhere good?"),
          Question(id: 22, dayNumber: 22, category: "Myself",              text: "What's a quality you have that you don't give yourself enough credit for?"),
          Question(id: 23, dayNumber: 23, category: "Good within difficulty", text: "What's a mistake you made that taught you something you actually needed to learn?"),
          Question(id: 24, dayNumber: 24, category: "Anticipation",        text: "What's something on your calendar — or just on your mind — that you keep looking forward to?"),
          Question(id: 25, dayNumber: 25, category: "Depth of relationships", text: "What's something a loved one does that you've stopped noticing but actually love?"),
          Question(id: 26, dayNumber: 26, category: "Achievement",         text: "What's a skill you've built quietly over the years?"),
          Question(id: 27, dayNumber: 27, category: "Flow",                text: "What activity makes you forget to check your phone?"),
          Question(id: 28, dayNumber: 28, category: "Meaning",             text: "What's something you keep coming back to, year after year?"),
          Question(id: 29, dayNumber: 29, category: "Growth",              text: "What belief have you quietly let go of?"),
          Question(id: 30, dayNumber: 30, category: "Nature",              text: "When did being outdoors last make you feel genuinely good?"),
          Question(id: 31, dayNumber: 31, category: "Giving",              text: "When did helping someone feel genuinely rewarding?"),
          Question(id: 32, dayNumber: 32, category: "Self-care",           text: "What does rest actually feel like for you?"),
          Question(id: 33, dayNumber: 33, category: "Stillness",           text: "What's a place where you feel calm just by being there?"),
          Question(id: 34, dayNumber: 34, category: "Hope",                text: "What are you rooting for right now?"),
          Question(id: 35, dayNumber: 35, category: "People",              text: "Who in your life makes hard things feel lighter?"),
          Question(id: 36, dayNumber: 36, category: "What if",             text: "What technology do you use every day that you almost never think about?"),
          Question(id: 37, dayNumber: 37, category: "Small things",        text: "What's something you walk past often but actually love?"),
          Question(id: 38, dayNumber: 38, category: "Body & senses",       text: "When did your body feel most at ease this week?"),
          Question(id: 39, dayNumber: 39, category: "Myself",              text: "What's something you do differently from most people around you?"),
          Question(id: 40, dayNumber: 40, category: "Good within difficulty", text: "What's a situation you were dreading that ended up being surprisingly okay?"),
          Question(id: 41, dayNumber: 41, category: "Anticipation",        text: "What's something you're hoping to try for the first time?"),
          Question(id: 42, dayNumber: 42, category: "Depth of relationships", text: "When did someone really listen to you recently? How did it feel?"),
          Question(id: 43, dayNumber: 43, category: "Achievement",         text: "What's something you kept showing up for even when it wasn't fun yet?"),
          Question(id: 44, dayNumber: 44, category: "Flow",                text: "What were you doing the last time you felt completely absorbed?"),
          Question(id: 45, dayNumber: 45, category: "Meaning",             text: "If this week had a theme, what would it be?"),
          Question(id: 46, dayNumber: 46, category: "Growth",              text: "What's something you used to be afraid of that doesn't scare you as much anymore?"),
          Question(id: 47, dayNumber: 47, category: "Nature",              text: "What season feels most like home to you?"),
          Question(id: 48, dayNumber: 48, category: "Giving",              text: "Is there someone in your life who gives a lot quietly? What do they do?"),
          Question(id: 49, dayNumber: 49, category: "Self-care",           text: "What's something your body is asking for right now?"),
          Question(id: 50, dayNumber: 50, category: "Stillness",           text: "What helps you slow down when things feel too fast?"),
          Question(id: 51, dayNumber: 51, category: "Hope",                text: "What's something you used to worry about constantly that barely crosses your mind now?"),
          Question(id: 52, dayNumber: 52, category: "People",              text: "Is there someone you've been meaning to thank? What would you say?"),
          Question(id: 53, dayNumber: 53, category: "What if",             text: "Think about a comfort food you love. What would life feel like without it?"),
          Question(id: 54, dayNumber: 54, category: "Small things",        text: "What's a tiny daily ritual that feels surprisingly good?"),
          Question(id: 55, dayNumber: 55, category: "Body & senses",       text: "What taste has been bringing you joy lately?"),
          Question(id: 56, dayNumber: 56, category: "Myself",              text: "What's something you know about yourself now that you didn't know a year ago?"),
          Question(id: 57, dayNumber: 57, category: "Good within difficulty", text: "Is there something that frustrated you recently that also showed you what you care about?"),
          Question(id: 58, dayNumber: 58, category: "Anticipation",        text: "What season are you looking forward to, and what specifically about it?"),
          Question(id: 59, dayNumber: 59, category: "Depth of relationships", text: "What did someone say to you recently that you've been thinking about since?"),
          Question(id: 60, dayNumber: 60, category: "Achievement",         text: "What's something you crossed off your list recently that felt really good to finish?"),
          Question(id: 61, dayNumber: 61, category: "Flow",                text: "What's something you do so naturally that you forget other people might find it hard?"),
          Question(id: 62, dayNumber: 62, category: "Meaning",             text: "What's a topic you could talk about for an hour without running out of things to say?"),
          Question(id: 63, dayNumber: 63, category: "Growth",              text: "What's the most useful thing you've learned in the last few months?"),
          Question(id: 64, dayNumber: 64, category: "Nature",              text: "What's a natural place that makes you feel calm just thinking about it?"),
          Question(id: 65, dayNumber: 65, category: "Giving",              text: "What's something you gave someone that cost you nothing but meant a lot to them?"),
          Question(id: 66, dayNumber: 66, category: "Self-care",           text: "When did you last eat something and really taste it?"),
          Question(id: 67, dayNumber: 67, category: "Stillness",           text: "Is there a moment from today — however small — that felt peaceful?"),
          Question(id: 68, dayNumber: 68, category: "Hope",                text: "What's something you haven't done yet that you still believe you will?"),
          Question(id: 69, dayNumber: 69, category: "People",              text: "Who taught you something important without knowing it?"),
          Question(id: 70, dayNumber: 70, category: "What if",             text: "If your internet went out for a whole weekend, what would you actually end up doing?"),
          Question(id: 71, dayNumber: 71, category: "Small things",        text: "What's something you noticed today that most people would have walked right past?"),
          Question(id: 72, dayNumber: 72, category: "Body & senses",       text: "What sound makes you feel instantly at home?"),
          Question(id: 73, dayNumber: 73, category: "Myself",              text: "What does a really good day look like for you?"),
          Question(id: 74, dayNumber: 74, category: "Good within difficulty", text: "What's something that annoyed you recently but made you laugh about it afterward?"),
          Question(id: 75, dayNumber: 75, category: "Anticipation",        text: "What would make next week feel good?"),
          Question(id: 76, dayNumber: 76, category: "Depth of relationships", text: "Is there a relationship in your life that's grown deeper over time? What changed it?"),
          Question(id: 77, dayNumber: 77, category: "Achievement",         text: "What's something you did recently that you didn't know you had it in you to do?"),
          Question(id: 78, dayNumber: 78, category: "Flow",                text: "What's something you started doing just to try it, and then couldn't stop?"),
          Question(id: 79, dayNumber: 79, category: "Meaning",             text: "What's something that's been part of your life for years that still makes you happy every time?"),
          Question(id: 80, dayNumber: 80, category: "Growth",              text: "What's something you stopped doing that you used to think was essential?"),
          Question(id: 81, dayNumber: 81, category: "Nature",              text: "What's something in nature that always surprises you?"),
          Question(id: 82, dayNumber: 82, category: "Giving",              text: "When did showing up for someone matter more than you expected?"),
          Question(id: 83, dayNumber: 83, category: "Self-care",           text: "What's the one thing you do for yourself that you'd notice immediately if you skipped it?"),
          Question(id: 84, dayNumber: 84, category: "Stillness",           text: "What's something you did recently purely for the pleasure of it, with no goal in mind?"),
          Question(id: 85, dayNumber: 85, category: "Hope",                text: "What's something you're looking forward to that's still months away but already makes you smile?"),
      ]

      static func question(forDay day: Int) -> Question? {
          questions.first { $0.dayNumber == day }
      }
  }
  ```

- [ ] **Step 4: Run tests to verify they pass**

  Product → Test (⌘U)
  Expected: All 6 QuestionBankTests pass

- [ ] **Step 5: Commit**

  ```bash
  git add Unfold/Models/QuestionBank.swift UnfoldTests/QuestionBankTests.swift
  git commit -m "feat: add question bank with 85 bundled questions"
  ```

---

## Task 4: Day Service

**Files:**
- Create: `Unfold/Services/DayService.swift`
- Create: `UnfoldTests/DayServiceTests.swift`

**Interfaces:**
- Produces:
  - `DayService.currentDay(questionCount:) -> Int` — today's day number (1-based, wraps at questionCount)
  - `DayService.todayString() -> String` — today as `"yyyy-MM-dd"`
  - `DayService.firstLaunchDate() -> Date` — returns stored date or saves today and returns it

- [ ] **Step 1: Write the failing tests**

  ```swift
  // UnfoldTests/DayServiceTests.swift
  import XCTest
  @testable import Unfold

  final class DayServiceTests: XCTestCase {
      override func setUp() {
          super.setUp()
          // Reset UserDefaults before each test
          UserDefaults.standard.removeObject(forKey: "firstLaunchDate")
      }

      func test_firstLaunchDateIsStoredOnFirstCall() {
          let date1 = DayService.firstLaunchDate()
          let date2 = DayService.firstLaunchDate()
          XCTAssertEqual(date1.timeIntervalSince1970, date2.timeIntervalSince1970, accuracy: 1.0)
      }

      func test_todayStringIsYYYYMMDD() {
          let result = DayService.todayString()
          XCTAssertEqual(result.count, 10)
          XCTAssertTrue(result.contains("-"))
          // Format: "2026-06-26"
          let parts = result.split(separator: "-")
          XCTAssertEqual(parts.count, 3)
          XCTAssertEqual(parts[0].count, 4) // year
          XCTAssertEqual(parts[1].count, 2) // month
          XCTAssertEqual(parts[2].count, 2) // day
      }

      func test_dayOneOnFirstLaunch() {
          // First launch = today, so currentDay should be 1
          let day = DayService.currentDay(questionCount: 85)
          XCTAssertEqual(day, 1)
      }

      func test_dayWrapsAtQuestionCount() {
          // Simulate 85 days after first launch → wraps to day 1
          let past = Calendar.current.date(byAdding: .day, value: -85, to: Date())!
          UserDefaults.standard.set(past, forKey: "firstLaunchDate")
          let day = DayService.currentDay(questionCount: 85)
          XCTAssertEqual(day, 1)
      }

      func test_dayDoesNotExceedQuestionCount() {
          for offset in 0..<200 {
              let past = Calendar.current.date(byAdding: .day, value: -offset, to: Date())!
              UserDefaults.standard.set(past, forKey: "firstLaunchDate")
              let day = DayService.currentDay(questionCount: 85)
              XCTAssertGreaterThanOrEqual(day, 1)
              XCTAssertLessThanOrEqual(day, 85)
          }
      }
  }
  ```

- [ ] **Step 2: Run to verify failure**

  Product → Test (⌘U)
  Expected: FAIL — "DayService" not found

- [ ] **Step 3: Implement DayService**

  ```swift
  // Unfold/Services/DayService.swift
  import Foundation

  struct DayService {
      static let firstLaunchKey = "firstLaunchDate"

      static func firstLaunchDate() -> Date {
          if let stored = UserDefaults.standard.object(forKey: firstLaunchKey) as? Date {
              return stored
          }
          let now = Date()
          UserDefaults.standard.set(now, forKey: firstLaunchKey)
          return now
      }

      static func currentDay(questionCount: Int = 85) -> Int {
          let calendar = Calendar.current
          let first = calendar.startOfDay(for: firstLaunchDate())
          let today = calendar.startOfDay(for: Date())
          let elapsed = calendar.dateComponents([.day], from: first, to: today).day ?? 0
          return (elapsed % questionCount) + 1
      }

      static func todayString() -> String {
          let formatter = DateFormatter()
          formatter.dateFormat = "yyyy-MM-dd"
          return formatter.string(from: Date())
      }

      static func dateString(for date: Date) -> String {
          let formatter = DateFormatter()
          formatter.dateFormat = "yyyy-MM-dd"
          return formatter.string(from: date)
      }
  }
  ```

- [ ] **Step 4: Run tests to verify they pass**

  Product → Test (⌘U)
  Expected: All 5 DayServiceTests pass

- [ ] **Step 5: Commit**

  ```bash
  git add Unfold/Services/DayService.swift UnfoldTests/DayServiceTests.swift
  git commit -m "feat: add DayService with install-date-based day calculation"
  ```

---

## Task 5: Streak Service

**Files:**
- Create: `Unfold/Services/StreakService.swift`
- Create: `UnfoldTests/StreakServiceTests.swift`

**Interfaces:**
- Consumes: `[Entry]` array (SwiftData models from Task 2)
- Produces:
  - `StreakService.totalCount(entries: [Entry]) -> Int`
  - `StreakService.consecutiveDays(entries: [Entry]) -> Int` — counts backward from today, stops at first missing day

- [ ] **Step 1: Write the failing tests**

  ```swift
  // UnfoldTests/StreakServiceTests.swift
  import XCTest
  @testable import Unfold

  final class StreakServiceTests: XCTestCase {
      private func makeEntry(daysAgo: Int) -> Entry {
          let date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: Date())!
          return Entry(date: DayService.dateString(for: date), questionId: 1, answer: "test")
      }

      func test_totalCountIsZeroForEmpty() {
          XCTAssertEqual(StreakService.totalCount(entries: []), 0)
      }

      func test_totalCountMatchesEntryCount() {
          let entries = [makeEntry(daysAgo: 0), makeEntry(daysAgo: 1), makeEntry(daysAgo: 5)]
          XCTAssertEqual(StreakService.totalCount(entries: entries), 3)
      }

      func test_consecutiveDaysIsZeroForEmpty() {
          XCTAssertEqual(StreakService.consecutiveDays(entries: []), 0)
      }

      func test_consecutiveDaysCountsFromToday() {
          let entries = [makeEntry(daysAgo: 0), makeEntry(daysAgo: 1), makeEntry(daysAgo: 2)]
          XCTAssertEqual(StreakService.consecutiveDays(entries: entries), 3)
      }

      func test_consecutiveDaysStopsAtGap() {
          // Today and yesterday, but not 2 days ago
          let entries = [makeEntry(daysAgo: 0), makeEntry(daysAgo: 1)]
          XCTAssertEqual(StreakService.consecutiveDays(entries: entries), 2)
      }

      func test_consecutiveDaysIsZeroIfNotToday() {
          // Wrote yesterday but not today
          let entries = [makeEntry(daysAgo: 1)]
          XCTAssertEqual(StreakService.consecutiveDays(entries: entries), 0)
      }
  }
  ```

- [ ] **Step 2: Run to verify failure**

  Product → Test (⌘U)
  Expected: FAIL — "StreakService" not found

- [ ] **Step 3: Implement StreakService**

  ```swift
  // Unfold/Services/StreakService.swift
  import Foundation

  struct StreakService {
      static func totalCount(entries: [Entry]) -> Int {
          entries.count
      }

      static func consecutiveDays(entries: [Entry]) -> Int {
          let dateSet = Set(entries.map { $0.date })
          let calendar = Calendar.current
          var count = 0
          var current = calendar.startOfDay(for: Date())

          while true {
              let key = DayService.dateString(for: current)
              guard dateSet.contains(key) else { break }
              count += 1
              current = calendar.date(byAdding: .day, value: -1, to: current)!
          }

          return count
      }
  }
  ```

- [ ] **Step 4: Run tests to verify they pass**

  Product → Test (⌘U)
  Expected: All 6 StreakServiceTests pass

- [ ] **Step 5: Commit**

  ```bash
  git add Unfold/Services/StreakService.swift UnfoldTests/StreakServiceTests.swift
  git commit -m "feat: add StreakService for total count and consecutive days"
  ```

---

## Task 6: Today View

**Files:**
- Create: `Unfold/Views/TodayView.swift`

**Interfaces:**
- Consumes: `DayService.currentDay()`, `DayService.todayString()`, `QuestionBank.question(forDay:)`, `Entry` (SwiftData), `ModelContext`
- Produces: Screen 1 UI — displays day number, question, text input, save button; navigates to RecordListView

- [ ] **Step 1: Create TodayView.swift**

  ```swift
  // Unfold/Views/TodayView.swift
  import SwiftUI
  import SwiftData

  struct TodayView: View {
      @Environment(\.modelContext) private var modelContext
      @Query private var entries: [Entry]

      @State private var answerText: String = ""
      @State private var showPostSave: Bool = false
      @State private var navigateToList: Bool = false

      private var dayNumber: Int { DayService.currentDay() }
      private var todayString: String { DayService.todayString() }
      private var question: Question? { QuestionBank.question(forDay: dayNumber) }

      private var todayEntry: Entry? {
          entries.first { $0.date == todayString }
      }

      private var alreadySaved: Bool { todayEntry != nil }

      var body: some View {
          NavigationStack {
              VStack(alignment: .leading, spacing: 0) {
                  // Header
                  HStack {
                      VStack(alignment: .leading, spacing: 4) {
                          Text("Day \(dayNumber)")
                              .font(.caption)
                              .foregroundStyle(.secondary)
                          Text(formattedDate)
                              .font(.caption)
                              .foregroundStyle(.secondary)
                      }
                      Spacer()
                      NavigationLink(destination: RecordListView()) {
                          Image(systemName: "list.bullet")
                              .foregroundStyle(.primary)
                      }
                  }
                  .padding(.horizontal, 24)
                  .padding(.top, 20)
                  .padding(.bottom, 32)

                  // Question
                  Text(question?.text ?? "")
                      .font(.title2)
                      .fontWeight(.semibold)
                      .padding(.horizontal, 24)
                      .padding(.bottom, 32)

                  // Input
                  TextEditor(text: alreadySaved ? .constant(todayEntry?.answer ?? "") : $answerText)
                      .font(.body)
                      .padding(16)
                      .background(Color(.secondarySystemBackground))
                      .clipShape(RoundedRectangle(cornerRadius: 12))
                      .padding(.horizontal, 24)
                      .frame(minHeight: 180)
                      .disabled(alreadySaved)

                  Spacer()

                  // Save button
                  Button(action: saveEntry) {
                      Text(alreadySaved ? "Already written for today" : "Save")
                          .font(.body.weight(.semibold))
                          .frame(maxWidth: .infinity)
                          .padding(.vertical, 16)
                          .background(alreadySaved ? Color(.systemGray4) : Color.primary)
                          .foregroundStyle(alreadySaved ? Color(.systemGray) : Color(UIColor.systemBackground))
                          .clipShape(RoundedRectangle(cornerRadius: 14))
                  }
                  .disabled(alreadySaved || answerText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                  .padding(.horizontal, 24)
                  .padding(.bottom, 32)
              }
              .navigationBarHidden(true)
              .fullScreenCover(isPresented: $showPostSave) {
                  PostSaveView(currentEntries: entries)
              }
          }
          .onAppear {
              if let saved = todayEntry {
                  answerText = saved.answer
              }
          }
      }

      private var formattedDate: String {
          let formatter = DateFormatter()
          formatter.dateFormat = "MMMM d"
          return formatter.string(from: Date())
      }

      private func saveEntry() {
          let trimmed = answerText.trimmingCharacters(in: .whitespacesAndNewlines)
          guard !trimmed.isEmpty, let q = question else { return }

          if let existing = todayEntry {
              existing.answer = trimmed
              existing.savedAt = Date()
          } else {
              let entry = Entry(date: todayString, questionId: q.id, answer: trimmed)
              modelContext.insert(entry)
          }

          try? modelContext.save()
          showPostSave = true
      }
  }
  ```

- [ ] **Step 2: Build and run on simulator**

  Product → Run (⌘R), select iPhone simulator
  Expected:
  - Day 1 shown with today's date
  - Question text displayed
  - Text field is editable
  - Save button is active when text is entered
  - After save, button changes to "Already written for today"

- [ ] **Step 3: Commit**

  ```bash
  git add Unfold/Views/TodayView.swift
  git commit -m "feat: add TodayView with question display and save functionality"
  ```

---

## Task 7: Post-Save Flow

**Files:**
- Create: `Unfold/Views/PostSaveView.swift`

**Interfaces:**
- Consumes: `[Entry]` array, `DayService.dateString(for:)`, `QuestionBank.question(forDay:)`
- Produces: Full-screen modal shown after save — confirmation → optional memory card → dismisses (ad will be injected in Task 11)

- [ ] **Step 1: Create PostSaveView.swift**

  ```swift
  // Unfold/Views/PostSaveView.swift
  import SwiftUI

  struct PostSaveView: View {
      @Environment(\.dismiss) private var dismiss
      let currentEntries: [Entry]

      private var monthAgoEntry: Entry? {
          let thirtyDaysAgo = Calendar.current.date(byAdding: .day, value: -30, to: Date())!
          let key = DayService.dateString(for: thirtyDaysAgo)
          return currentEntries.first { $0.date == key }
      }

      private var monthAgoQuestion: Question? {
          guard let entry = monthAgoEntry else { return nil }
          return QuestionBank.question(forDay: entry.questionId)
      }

      var body: some View {
          VStack(spacing: 32) {
              Spacer()

              // Confirmation
              VStack(spacing: 12) {
                  Image(systemName: "checkmark.circle.fill")
                      .font(.system(size: 48))
                      .foregroundStyle(.primary)
                  Text("Saved.")
                      .font(.title2.weight(.semibold))
              }

              // Month ago memory (shown only if it exists)
              if let entry = monthAgoEntry, let question = monthAgoQuestion {
                  VStack(alignment: .leading, spacing: 12) {
                      Text("A month ago today, you wrote this:")
                          .font(.caption)
                          .foregroundStyle(.secondary)
                      Text(question.text)
                          .font(.footnote)
                          .foregroundStyle(.secondary)
                      Text(""\(entry.answer)"")
                          .font(.body)
                          .italic()
                  }
                  .padding(20)
                  .background(Color(.secondarySystemBackground))
                  .clipShape(RoundedRectangle(cornerRadius: 14))
                  .padding(.horizontal, 24)
              }

              Spacer()

              Button(action: { dismiss() }) {
                  Text("Done")
                      .font(.body.weight(.semibold))
                      .frame(maxWidth: .infinity)
                      .padding(.vertical, 16)
                      .background(Color.primary)
                      .foregroundStyle(Color(UIColor.systemBackground))
                      .clipShape(RoundedRectangle(cornerRadius: 14))
              }
              .padding(.horizontal, 24)
              .padding(.bottom, 32)
          }
      }
  }
  ```

- [ ] **Step 2: Run on simulator and test post-save flow**

  - Save an entry → PostSaveView appears with checkmark
  - If no 30-day-old entry: only checkmark and Done button shown
  - To test memory card: manually set an Entry with date = 30 days ago in the simulator, then save today's entry

- [ ] **Step 3: Commit**

  ```bash
  git add Unfold/Views/PostSaveView.swift
  git commit -m "feat: add PostSaveView with save confirmation and month-ago memory"
  ```

---

## Task 8: Record List + Detail Views

**Files:**
- Create: `Unfold/Views/RecordListView.swift`
- Create: `Unfold/Views/RecordDetailView.swift`

**Interfaces:**
- Consumes: `[Entry]` (SwiftData @Query), `StreakService`, `QuestionBank`, `DayService`
- Produces: Screen 2 (RecordListView) and read-only detail sheet (RecordDetailView)

- [ ] **Step 1: Create RecordListView.swift**

  ```swift
  // Unfold/Views/RecordListView.swift
  import SwiftUI
  import SwiftData

  struct RecordListView: View {
      @Query(sort: \Entry.date, order: .reverse) private var entries: [Entry]
      @State private var selectedEntry: Entry?

      var body: some View {
          VStack(spacing: 0) {
              // Streak header
              HStack {
                  VStack(alignment: .leading, spacing: 2) {
                      Text("\(StreakService.totalCount(entries: entries)) entries total")
                          .font(.subheadline.weight(.semibold))
                      Text("\(StreakService.consecutiveDays(entries: entries)) days in a row")
                          .font(.caption)
                          .foregroundStyle(.secondary)
                  }
                  Spacer()
                  NavigationLink(destination: SettingsView()) {
                      Image(systemName: "gearshape")
                          .foregroundStyle(.primary)
                  }
              }
              .padding(.horizontal, 24)
              .padding(.vertical, 20)

              if entries.isEmpty {
                  Spacer()
                  Text("No entries yet.\nWrite your first one today.")
                      .multilineTextAlignment(.center)
                      .foregroundStyle(.secondary)
                      .font(.body)
                  Spacer()
              } else {
                  ScrollView {
                      LazyVStack(spacing: 12) {
                          ForEach(entries, id: \.date) { entry in
                              EntryCard(entry: entry)
                                  .onTapGesture { selectedEntry = entry }
                          }
                      }
                      .padding(.horizontal, 24)
                      .padding(.top, 8)
                      .padding(.bottom, 32)
                  }
              }
          }
          .navigationTitle("Your Records")
          .navigationBarTitleDisplayMode(.inline)
          .sheet(item: $selectedEntry) { entry in
              RecordDetailView(entry: entry)
          }
      }
  }

  private struct EntryCard: View {
      let entry: Entry
      private var question: Question? { QuestionBank.question(forDay: entry.questionId) }

      var body: some View {
          VStack(alignment: .leading, spacing: 8) {
              HStack {
                  Text(entry.date)
                      .font(.caption)
                      .foregroundStyle(.secondary)
                  Spacer()
                  Text("Day \(entry.questionId)")
                      .font(.caption)
                      .foregroundStyle(.secondary)
              }
              Text(question?.text ?? "")
                  .font(.footnote)
                  .foregroundStyle(.secondary)
                  .lineLimit(1)
              Text(entry.answer)
                  .font(.body)
                  .lineLimit(3)
          }
          .padding(16)
          .background(Color(.secondarySystemBackground))
          .clipShape(RoundedRectangle(cornerRadius: 12))
      }
  }
  ```

- [ ] **Step 2: Create RecordDetailView.swift**

  ```swift
  // Unfold/Views/RecordDetailView.swift
  import SwiftUI

  struct RecordDetailView: View {
      @Environment(\.dismiss) private var dismiss
      let entry: Entry

      private var question: Question? { QuestionBank.question(forDay: entry.questionId) }

      var body: some View {
          NavigationStack {
              ScrollView {
                  VStack(alignment: .leading, spacing: 24) {
                      HStack {
                          Text(entry.date)
                              .font(.caption)
                              .foregroundStyle(.secondary)
                          Spacer()
                          Text(question?.category ?? "")
                              .font(.caption)
                              .foregroundStyle(.secondary)
                      }

                      Text(question?.text ?? "")
                          .font(.title3.weight(.semibold))

                      Text(entry.answer)
                          .font(.body)
                  }
                  .padding(24)
              }
              .navigationTitle("Day \(entry.questionId)")
              .navigationBarTitleDisplayMode(.inline)
              .toolbar {
                  ToolbarItem(placement: .confirmationAction) {
                      Button("Done") { dismiss() }
                  }
              }
          }
      }
  }

  extension Entry: Identifiable {
      var id: String { date }
  }
  ```

- [ ] **Step 3: Run on simulator**

  - Navigate from TodayView → RecordListView (tap list icon)
  - Expected: streak header shows correct counts
  - Expected: saved entries appear as cards
  - Tap a card → RecordDetailView sheet opens, read-only

- [ ] **Step 4: Commit**

  ```bash
  git add Unfold/Views/RecordListView.swift Unfold/Views/RecordDetailView.swift
  git commit -m "feat: add RecordListView with streak header and RecordDetailView"
  ```

---

## Task 9: Settings View

**Files:**
- Create: `Unfold/Views/SettingsView.swift`

**Interfaces:**
- Produces: Screen 3 — minimal settings UI (placeholder for future ad removal purchase)

- [ ] **Step 1: Create SettingsView.swift**

  ```swift
  // Unfold/Views/SettingsView.swift
  import SwiftUI

  struct SettingsView: View {
      var body: some View {
          List {
              Section {
                  HStack {
                      Text("Remove Ads")
                      Spacer()
                      Text("Coming soon")
                          .font(.caption)
                          .foregroundStyle(.secondary)
                  }
              }

              Section {
                  HStack {
                      Text("Version")
                      Spacer()
                      Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                          .foregroundStyle(.secondary)
                  }
              }
          }
          .navigationTitle("Settings")
          .navigationBarTitleDisplayMode(.inline)
      }
  }
  ```

- [ ] **Step 2: Run on simulator**

  - Navigate TodayView → RecordList → Settings (tap gear icon)
  - Expected: "Remove Ads / Coming soon" row and version row

- [ ] **Step 3: Commit**

  ```bash
  git add Unfold/Views/SettingsView.swift
  git commit -m "feat: add minimal SettingsView"
  ```

---

## Task 10: Lock Screen Widget

**Files:**
- Create: `UnfoldWidget/UnfoldWidgetEntry.swift`
- Create: `UnfoldWidget/UnfoldWidgetView.swift`
- Modify: `UnfoldWidget/UnfoldWidget.swift` (replace Xcode-generated content)

**Interfaces:**
- Consumes: `DayService.currentDay()`, `QuestionBank.question(forDay:)` — both must be in a shared framework or copied into the widget target
- Produces: Rectangular lock screen widget showing Day N + question text; taps deep link to app

> **Important:** The widget runs in a separate process and cannot access the main app's code directly. You must add `Question.swift`, `QuestionBank.swift`, and `DayService.swift` to the **UnfoldWidget target** as well. In Xcode: select each file → File Inspector → Target Membership → check UnfoldWidget.

- [ ] **Step 1: Add shared files to UnfoldWidget target**

  In Xcode, for each of these files:
  - `Unfold/Models/Question.swift`
  - `Unfold/Models/QuestionBank.swift`
  - `Unfold/Services/DayService.swift`

  Select the file → open File Inspector (right panel) → under Target Membership, check **UnfoldWidget**.

- [ ] **Step 2: Create UnfoldWidgetEntry.swift**

  ```swift
  // UnfoldWidget/UnfoldWidgetEntry.swift
  import WidgetKit

  struct UnfoldWidgetEntry: TimelineEntry {
      let date: Date
      let dayNumber: Int
      let questionText: String
  }
  ```

- [ ] **Step 3: Create UnfoldWidgetView.swift**

  ```swift
  // UnfoldWidget/UnfoldWidgetView.swift
  import SwiftUI
  import WidgetKit

  struct UnfoldWidgetView: View {
      let entry: UnfoldWidgetEntry

      var body: some View {
          VStack(alignment: .leading, spacing: 4) {
              Text("Day \(entry.dayNumber)")
                  .font(.caption2.weight(.semibold))
                  .foregroundStyle(.secondary)
              Text(entry.questionText)
                  .font(.caption)
                  .lineLimit(3)
                  .foregroundStyle(.primary)
          }
          .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
          .padding(12)
          .widgetURL(URL(string: "unfold://today"))
      }
  }
  ```

- [ ] **Step 4: Replace UnfoldWidget.swift with provider and configuration**

  ```swift
  // UnfoldWidget/UnfoldWidget.swift
  import WidgetKit
  import SwiftUI

  struct UnfoldWidgetProvider: TimelineProvider {
      func placeholder(in context: Context) -> UnfoldWidgetEntry {
          UnfoldWidgetEntry(date: Date(), dayNumber: 1, questionText: "What made today worth remembering?")
      }

      func getSnapshot(in context: Context, completion: @escaping (UnfoldWidgetEntry) -> Void) {
          let day = DayService.currentDay()
          let text = QuestionBank.question(forDay: day)?.text ?? ""
          completion(UnfoldWidgetEntry(date: Date(), dayNumber: day, questionText: text))
      }

      func getTimeline(in context: Context, completion: @escaping (Timeline<UnfoldWidgetEntry>) -> Void) {
          let day = DayService.currentDay()
          let text = QuestionBank.question(forDay: day)?.text ?? ""
          let entry = UnfoldWidgetEntry(date: Date(), dayNumber: day, questionText: text)

          // Refresh at midnight
          let tomorrow = Calendar.current.startOfDay(
              for: Calendar.current.date(byAdding: .day, value: 1, to: Date())!
          )
          let timeline = Timeline(entries: [entry], policy: .after(tomorrow))
          completion(timeline)
      }
  }

  @main
  struct UnfoldWidget: Widget {
      let kind: String = "UnfoldWidget"

      var body: some WidgetConfiguration {
          StaticConfiguration(kind: kind, provider: UnfoldWidgetProvider()) { entry in
              UnfoldWidgetView(entry: entry)
          }
          .configurationDisplayName("Unfold")
          .description("Today's question, right on your lock screen.")
          .supportedFamilies([.accessoryRectangular])
      }
  }
  ```

- [ ] **Step 5: Register deep link URL scheme in Unfold/Info.plist**

  Add to `Unfold/Info.plist`:
  ```xml
  <key>CFBundleURLTypes</key>
  <array>
    <dict>
      <key>CFBundleURLSchemes</key>
      <array>
        <string>unfold</string>
      </array>
    </dict>
  </array>
  ```

- [ ] **Step 6: Build UnfoldWidget target**

  In Xcode, set the scheme to **UnfoldWidget** → Product → Build (⌘B)
  Expected: Build Succeeded

- [ ] **Step 7: Test widget on simulator**

  - Run the Unfold app on simulator
  - Open Simulator → go to lock screen (Device → Lock)
  - Long-press to customize → add widget → search "Unfold"
  - Expected: Rectangular widget appears with Day 1 and question text

- [ ] **Step 8: Commit**

  ```bash
  git add UnfoldWidget/
  git commit -m "feat: add lock screen widget with midnight refresh and deep link"
  ```

---

## Task 11: AdMob Interstitial

**Files:**
- Create: `Unfold/AdManager/AdManager.swift`
- Modify: `Unfold/Views/PostSaveView.swift`

**Interfaces:**
- Consumes: `GoogleMobileAds` SDK (added in Task 1)
- Produces: `AdManager` observable class that loads and presents an interstitial ad; PostSaveView triggers it before dismissing

- [ ] **Step 1: Create AdManager.swift**

  ```swift
  // Unfold/AdManager/AdManager.swift
  import GoogleMobileAds
  import UIKit

  @MainActor
  final class AdManager: NSObject, ObservableObject {
      // Use test ad unit ID during development.
      // Replace with your real ad unit ID before App Store submission.
      private let adUnitID = "ca-app-pub-3940256099942544/4411468910"

      private var interstitial: GADInterstitialAd?

      override init() {
          super.init()
          loadAd()
      }

      func loadAd() {
          let request = GADRequest()
          GADInterstitialAd.load(withAdUnitID: adUnitID, request: request) { [weak self] ad, error in
              if let error {
                  print("AdManager: failed to load — \(error.localizedDescription)")
                  return
              }
              self?.interstitial = ad
              self?.interstitial?.fullScreenContentDelegate = self
          }
      }

      func showIfReady(from viewController: UIViewController, completion: @escaping () -> Void) {
          if let ad = interstitial {
              ad.present(fromRootViewController: viewController)
              // Completion is called in delegate after ad dismisses
              self.onDismiss = completion
          } else {
              completion() // No ad loaded — continue without it
          }
      }

      private var onDismiss: (() -> Void)?
  }

  extension AdManager: GADFullScreenContentDelegate {
      func adDidDismissFullScreenContent(_ ad: GADFullScreenPresentingAd) {
          interstitial = nil
          onDismiss?()
          onDismiss = nil
          loadAd() // Preload next ad
      }

      func ad(_ ad: GADFullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
          onDismiss?()
          onDismiss = nil
          loadAd()
      }
  }
  ```

- [ ] **Step 2: Update PostSaveView to show ad before dismissing**

  Replace `PostSaveView.swift` with:

  ```swift
  // Unfold/Views/PostSaveView.swift
  import SwiftUI
  import UIKit

  struct PostSaveView: View {
      @Environment(\.dismiss) private var dismiss
      @StateObject private var adManager = AdManager()
      let currentEntries: [Entry]

      private var monthAgoEntry: Entry? {
          let thirtyDaysAgo = Calendar.current.date(byAdding: .day, value: -30, to: Date())!
          let key = DayService.dateString(for: thirtyDaysAgo)
          return currentEntries.first { $0.date == key }
      }

      private var monthAgoQuestion: Question? {
          guard let entry = monthAgoEntry else { return nil }
          return QuestionBank.question(forDay: entry.questionId)
      }

      var body: some View {
          VStack(spacing: 32) {
              Spacer()

              VStack(spacing: 12) {
                  Image(systemName: "checkmark.circle.fill")
                      .font(.system(size: 48))
                      .foregroundStyle(.primary)
                  Text("Saved.")
                      .font(.title2.weight(.semibold))
              }

              if let entry = monthAgoEntry, let question = monthAgoQuestion {
                  VStack(alignment: .leading, spacing: 12) {
                      Text("A month ago today, you wrote this:")
                          .font(.caption)
                          .foregroundStyle(.secondary)
                      Text(question.text)
                          .font(.footnote)
                          .foregroundStyle(.secondary)
                      Text(""\(entry.answer)"")
                          .font(.body)
                          .italic()
                  }
                  .padding(20)
                  .background(Color(.secondarySystemBackground))
                  .clipShape(RoundedRectangle(cornerRadius: 14))
                  .padding(.horizontal, 24)
              }

              Spacer()

              Button(action: doneAndShowAd) {
                  Text("Done")
                      .font(.body.weight(.semibold))
                      .frame(maxWidth: .infinity)
                      .padding(.vertical, 16)
                      .background(Color.primary)
                      .foregroundStyle(Color(UIColor.systemBackground))
                      .clipShape(RoundedRectangle(cornerRadius: 14))
              }
              .padding(.horizontal, 24)
              .padding(.bottom, 32)
          }
      }

      private func doneAndShowAd() {
          guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                let rootVC = windowScene.windows.first?.rootViewController else {
              dismiss()
              return
          }
          adManager.showIfReady(from: rootVC) {
              dismiss()
          }
      }
  }
  ```

- [ ] **Step 3: Run on simulator and test ad flow**

  - Save an entry → PostSaveView → tap Done
  - Expected: test interstitial ad appears (Google test ad with "Test Ad" label)
  - Dismiss the ad → returns to TodayView

  > Note: Test ads only work when using the test ad unit ID above. You will not see real ads until you replace the ID and publish to App Store.

- [ ] **Step 4: Commit**

  ```bash
  git add Unfold/AdManager/AdManager.swift Unfold/Views/PostSaveView.swift
  git commit -m "feat: add AdMob interstitial shown after saving an entry"
  ```

---

## Task 12: Final Polish & App Configuration

**Files:**
- Modify: `Unfold/Info.plist`
- Modify: `Unfold/Assets.xcassets/AppIcon.appiconset/`

**Interfaces:**
- Produces: App display name set to "Unfold", app icon placeholder, app builds and runs end-to-end on simulator

- [ ] **Step 1: Set the app display name**

  In `Unfold/Info.plist`, add:
  ```xml
  <key>CFBundleDisplayName</key>
  <string>Unfold</string>
  ```

- [ ] **Step 2: Add a placeholder app icon**

  In Xcode, open `Assets.xcassets` → `AppIcon` → drag any 1024×1024 PNG image into the "App Store" slot. The app will not be rejected at build time for missing icons, but it is required for App Store submission.

- [ ] **Step 3: Full end-to-end test on simulator**

  Run the app on iPhone simulator (iPhone 16 recommended). Walk through this entire flow:
  - [ ] App launches → TodayView shows Day 1 with a question
  - [ ] Type an answer → Save button active
  - [ ] Tap Save → PostSaveView appears with checkmark
  - [ ] Tap Done → test interstitial ad appears → dismiss → back to TodayView
  - [ ] Save button now shows "Already written for today" (disabled)
  - [ ] Tap list icon → RecordListView shows "1 entry total · 1 day in a row"
  - [ ] Tap the entry card → RecordDetailView opens (read-only)
  - [ ] Tap Done on detail → back to list
  - [ ] Tap gear icon → SettingsView with "Remove Ads / Coming soon"

- [ ] **Step 4: Run all unit tests**

  Product → Test (⌘U)
  Expected: All tests in QuestionBankTests, DayServiceTests, StreakServiceTests pass

- [ ] **Step 5: Final commit**

  ```bash
  git add .
  git commit -m "feat: final polish — app name, icon placeholder, end-to-end verified"
  ```

---

## Prerequisites Before App Store Submission (not in this plan)

These are not implementation tasks but must be completed before release:

1. **AdMob account:** Create account at admob.google.com → create an iOS app → get your real App ID and Interstitial ad unit ID → replace the test IDs in `Info.plist` and `AdManager.swift`
2. **Apple Developer account:** Required for TestFlight and App Store submission ($99/year)
3. **App icon:** 1024×1024 PNG, no transparency, no rounded corners (Apple adds them)
4. **App Store metadata:** Screenshots, description, keywords, privacy policy URL (required since this app shows ads)
5. **Privacy policy:** AdMob requires a privacy policy URL. Host a simple one (e.g., on GitHub Pages) before submission.

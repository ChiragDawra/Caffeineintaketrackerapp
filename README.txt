# ⚡ Pulse — Personal Energy Tracker
> Know your energy. Own your day.

Pulse is a SwiftUI iOS app that helps you track and understand your daily energy levels based on four key wellness inputs: **sleep**, **stress**, **focus**, and **mood**. In seconds, get a personalized energy score, actionable tips, and a visual energy field — then share your results or review your history over time.

---

## 📱 Screenshots & Features

### Core Flow

1. **Login** — Enter your name to personalize the experience
2. **Input** — Rate your Sleep, Stress, Focus, and Mood on a 1–10 scale
3. **Result** — View your Energy Score, personalized tips, and an animated energy field
4. **History** — Track past entries, streaks, and unlocked badges

---

## 🧠 How the Score Works

The energy score (0–100) is a weighted formula across your four inputs:

| Input | Weight |
|-------|--------|
| Sleep | 30% |
| Stress | 25% (inverted — lower stress = higher score) |
| Focus | 25% |
| Mood | 20% |

### Score Tiers

| Tier | Score | Description |
|------|-------|-------------|
| 🔥 High Energy | 70–100 | Peak state — tackle your hardest tasks |
| 〰 Moderate Energy | 40–69 | Take a short reset and hydrate |
| 🌙 Low Energy | 0–39 | Prioritize rest and recovery |

---

## ✨ Features

### Energy Analysis
- Weighted score calculator with instant feedback
- Category-specific, expandable tip cards (Sleep, Stress, Focus, Mood)
- Animated particle "Energy Field" visualization that reacts to your score

### History & Gamification
- Persistent entry log saved via `UserDefaults`
- Daily streak tracker
- **6 unlockable badges:**
  - ⭐ First Entry
  - 🔥 3 Day Streak
  - ⚡ High Flyer (score 70+)
  - 📅 Perfect Week (7 entries)
  - 🌿 Zen Master (stress ≤ 3)
  - 💤 Sleep Champion (sleep ≥ 8)
- Badge unlock toast notification on the result screen

### Share Card
- Beautifully designed shareable energy card rendered as a `UIImage`
- Shows score ring, all four stats, suggestion, and date
- Uses `ImageRenderer` + `UIActivityViewController` for native sharing

---

## 🗂 Project Structure

```
Pulse/
├── PulseApp.swift          # App entry point, NavigationStack root
├── LoginView.swift         # Name entry screen
├── InputView.swift         # Slider-based input form + navigation
├── ResultView.swift        # Score display, tips, actions, badge toast
├── TipsView.swift          # Expandable category tip cards
├── HistoryView.swift       # Entry log, streaks, badge grid
├── ShareCard.swift         # Shareable card UI + image rendering
├── UIComponents.swift      # ProgressRing, ParticleEffectView, GlassCard
├── EnergyCalculator.swift  # Score formula + all category tips logic
├── EnergyModel.swift       # EnergyEntry data model (Codable)
└── EnergyStore.swift       # ObservableObject store, persistence, badges
```

---

## 🛠 Tech Stack

| Technology | Usage |
|------------|-------|
| **SwiftUI** | Declarative UI across all screens |
| **NavigationStack + NavigationPath** | Type-safe programmatic navigation |
| **Combine / ObservableObject** | Reactive state management via `EnergyStore` |
| **UserDefaults + Codable** | Lightweight local persistence |
| **ImageRenderer** | On-device card rendering for sharing |
| **UIActivityViewController** | Native iOS share sheet |

---

## 🚀 Getting Started

1. Clone the repository
2. Open `Pulse.xcodeproj` in Xcode 15+
3. Select a simulator or device running iOS 16+
4. Build and run (`Cmd + R`)

> No external dependencies or package manager setup required.

---

## 📋 Requirements

- iOS 16.0+
- Xcode 15+
- Swift 5.9+

---

## 🔮 Potential Improvements

- iCloud sync for cross-device history
- Notifications / daily check-in reminders
- Weekly trend charts with SwiftCharts
- Apple Health integration for automatic sleep data
- Widget support for quick daily logging

---

## 📄 License

MIT License. Feel free to use, modify, and build upon this project.

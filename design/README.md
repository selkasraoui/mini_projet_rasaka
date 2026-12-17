# Relay Desk — Support Ticket App UI

![Preview](preview.png)

High-fidelity mobile UI kit, 8 screens:

- `support_ticket_ui.html` — the source (open it in a browser).
- `preview.png` — rendered with headless Chrome at 1904 px wide.

| # | Screen | Key components |
|---|--------|----------------|
| 01 | Onboarding / Sign in | Illustration, email + password fields, black pill button, Passkey / SSO |
| 02 | Dashboard | Greeting + avatar, search, weekly bar chart, 4 stat cards, recent tickets, bottom nav |
| 03 | Tickets list | Pill filter tabs, search + filter button, ticket cards (ID, avatar, status badge, priority chip, date) |
| 04 | Ticket details | Status / priority / SLA badges, metadata grid, attachments, activity timeline, chat bubbles, action bar |
| 05 | Create ticket | Subject, category dropdown, priority pill selector, description counter, upload zone, Submit |
| 06 | Notifications | Grouped by day, red "Urgent" badge, avatar and icon rows |
| 07 | Profile / Settings | Avatar, role segmented control (User / Agent / Admin), KPIs, toggles (dark mode), log out |
| 08 | (Admin) Statistics | Tickets per week, average resolution and first response time, agent workload progress bars |

## Design tokens

| Token | Value |
|-------|-------|
| Background | `#F4F6FA` |
| Surface | `#FFFFFF` |
| Primary | `#2563EB` |
| Primary soft (charts, secondary) | `#BFD3FF` |
| Ink (headings, primary buttons) | `#0B0F1A` |
| Grey text | `#8A93A6` |
| Open | `#2563EB` |
| In progress | `#F59E0B` |
| Resolved | `#16A34A` |
| Urgent / Overdue | `#EF4444` |
| Radius | 12 (chips, icon boxes), 16 (inputs), 24 (cards), pill (buttons, tabs, badges) |
| Spacing | 8 px grid (4 / 8 / 12 / 16 / 24 / 32 / 48) |
| Shadow | `0 8 24 rgba(17,24,39,.06)` + `0 2 6 rgba(17,24,39,.03)` — no borders |
| Font | Plus Jakarta Sans (Inter fallback): 800 headings, 700 labels, 500–600 body |

## Flutter mapping (Material 3)

```dart
const bg = Color(0xFFF4F6FA);
const primary = Color(0xFF2563EB);
const primarySoft = Color(0xFFBFD3FF);
const ink = Color(0xFF0B0F1A);

final theme = ThemeData(
  useMaterial3: true,
  fontFamily: 'PlusJakartaSans', // add the font in pubspec.yaml (assets)
  scaffoldBackgroundColor: bg,
  colorScheme: ColorScheme.fromSeed(
    seedColor: primary,
    primary: primary,
    secondary: primarySoft,
    surface: Colors.white,
    onSurface: ink,
  ),
  cardTheme: CardThemeData(
    color: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: ink,
      minimumSize: const Size.fromHeight(52),
      shape: const StadiumBorder(),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: primary, width: 1.5),
    ),
  ),
  chipTheme: const ChipThemeData(shape: StadiumBorder(), side: BorderSide.none),
  navigationBarTheme: const NavigationBarThemeData(
    backgroundColor: Colors.white,
    indicatorColor: ink,
  ),
);
```

### Component to widget mapping

| Component | Flutter widget |
|-----------|----------------|
| Stat cards | `GridView.builder` with `Card` |
| Ticket list | `ListView.builder` |
| Pill tabs | `ChoiceChip` / `SegmentedButton` |
| Priority selector | `ChoiceChip` row |
| Bottom nav | `NavigationBar` inside a rounded `Container` |
| Bar chart | `Row` of `Expanded` + `Container` with `BorderRadius.circular(10)`, no package needed |
| Progress bars | `LinearProgressIndicator(borderRadius: …)` |
| Timeline | `Stack` + `Column` |
| Chat bubbles | `Container` with asymmetric `BorderRadius.only` |

Note: the user names, emails and ticket data in the mockups are fictional.

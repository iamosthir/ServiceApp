# CLAUDE.md — Master Instructions for Claude Code

## PROJECT OVERVIEW
This is **HIRFLI** — a services marketplace Flutter app connecting customers with professionals via GPS.
- **Framework:** Flutter 3.x (Dart)
- **State Management:** Riverpod 2.x
- **Routing:** GoRouter with StatefulShellRoute
- **Backend:** Laravel 12 REST API (being built separately)
- **Real-time:** Laravel Reverb WebSocket via laravel_echo_dart
- **Default Language:** English (LTR) — supports Arabic (RTL) via toggle

---

## CRITICAL: REFERENCE FILES — READ BEFORE EVERY TASK

Before writing ANY code, always read the relevant reference files:

```
plan/
├── SERVICE_APP_FULL_PLAN.md          # Full backend + frontend architecture
├── UI_DESIGN_SYSTEM.md               # Colors, typography, spacing, components
├── ANIMATIONS.md                     # Animation specs (staggered entry, transitions)
└── mockups/                          # HTML mockup files — visual reference
    ├── auth/
    │   ├── splash_screen.html
    │   ├── onboarding_screen.html
    │   ├── login_screen.html
    │   ├── register_screen.html
    │   ├── otp_screen.html
    │   └── forgot_reset_password.html
    ├── home/
    │   ├── bottom_nav_bar.html
    │   ├── home_screen.html
    │   ├── home_component_specs.html
    │   └── banner_variants.html
    ├── categories/
    ├── professionals/
    ├── chat/
    ├── marketplace/
    └── settings/
```

**Workflow for every screen:**
1. Read `UI_DESIGN_SYSTEM.md` for tokens (colors, fonts, spacing)
2. Read `ANIMATIONS.md` for animation behavior
3. Open the matching HTML mockup file in `plan/mockups/` for pixel reference
4. Read `SERVICE_APP_FULL_PLAN.md` section for API endpoints and data models
5. Then write the code

---

## RTL SUPPORT (EXTREMELY IMPORTANT)

This app defaults to **English (LTR)** but must fully support **Arabic (RTL)** via a locale toggle in Settings.
Every widget must be RTL-ready from day one so switching works without any layout breaking.

### Rules — follow without exception:

1. **NEVER use `EdgeInsets`** — always use `EdgeInsetsDirectional`
   ```dart
   // WRONG
   padding: EdgeInsets.only(left: 20, right: 12)
   
   // CORRECT
   padding: EdgeInsetsDirectional.only(start: 20, end: 12)
   ```

2. **NEVER use `Alignment.centerLeft/Right`** — use `AlignmentDirectional`
   ```dart
   // WRONG
   alignment: Alignment.centerLeft
   
   // CORRECT
   alignment: AlignmentDirectional.centerStart
   ```

3. **NEVER use `Row` with hardcoded left/right logic** — Row auto-reverses in RTL

4. **Icons that indicate direction must flip:**
   ```dart
   // Arrows, chevrons, back buttons:
   Directionality.of(context) == TextDirection.rtl
       ? Icon(LucideIcons.chevronRight)  // "back" in RTL
       : Icon(LucideIcons.chevronLeft)   // "back" in LTR
   ```

5. **Use `TextDirection` aware widgets:**
   ```dart
   Positioned.directional(
     textDirection: Directionality.of(context),
     start: 16,  // NOT left: 16
     child: ...
   )
   ```

6. **All strings in ARB files — ZERO hardcoded strings:**
   ```dart
   // WRONG
   Text('Good morning')
   
   // CORRECT
   Text(context.l10n.goodMorning)
   ```

7. **Font family switches by locale:**
   ```dart
   // In app_theme.dart:
   String fontFamily(BuildContext context) {
     return Localizations.localeOf(context).languageCode == 'ar'
         ? 'Cairo'
         : 'Poppins';
   }
   ```

8. **Horizontal scrollable lists:** `ListView` auto-handles RTL. Do NOT set `reverse: true`.

9. **TextField textDirection:** Let it inherit. Arabic text auto-aligns right, English auto-aligns left.

10. **Swipe gestures:** `Dismissible` and `PageView` auto-reverse in RTL. Don't override.

### Setup in MaterialApp:
```dart
// Locale comes from a Riverpod provider so it can be toggled at runtime.
// Default is English. User switches to Arabic in Settings → entire app rebuilds RTL.
final settings = ref.watch(appSettingsProvider);

MaterialApp.router(
  locale: settings.locale,  // Default: Locale('en')
  supportedLocales: const [Locale('en'), Locale('ar')],
  localizationsDelegates: [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  // ...
)

// Toggle in Settings screen:
// ref.read(appSettingsProvider.notifier).toggleLocale();
```

### AppSettingsProvider (create in core/providers/app_settings_provider.dart):
- Holds `locale` (default `Locale('en')`) and `themeMode` (default `ThemeMode.light`)
- `toggleLocale()` flips between en↔ar, persists to SharedPreferences
- `toggleTheme()` flips between light↔dark, persists to SharedPreferences
- Both app.dart theme and locale are driven by this single provider

---

## ANIMATION SYSTEM (EXTREMELY IMPORTANT)

Every screen, every section, every item must animate in. The app should feel alive.
Read `plan/ANIMATIONS.md` for the full spec. Here is the summary:

### Core principle: Staggered entrance animations
When a screen loads, its content does NOT appear all at once. Each section fades + slides in from bottom with a stagger delay.

### Use this reusable widget for ALL animated entries:

```dart
class AnimatedEntrance extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset beginOffset;
  final Curve curve;

  const AnimatedEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 500),
    this.beginOffset = const Offset(0, 0.08),  // 8% from bottom
    this.curve = Curves.easeOutCubic,
  });

  @override
  State<AnimatedEntrance> createState() => _AnimatedEntranceState();
}

class _AnimatedEntranceState extends State<AnimatedEntrance>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _opacity = CurvedAnimation(parent: _controller, curve: widget.curve);
    _slide = Tween<Offset>(
      begin: widget.beginOffset,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: widget.curve));

    Future.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}
```

### Stagger pattern for every screen:
```dart
// Each section gets an incremental delay:
AnimatedEntrance(delay: Duration(milliseconds: 0),   child: TopBar(...)),
AnimatedEntrance(delay: Duration(milliseconds: 80),  child: SearchBar(...)),
AnimatedEntrance(delay: Duration(milliseconds: 160), child: BannerCarousel(...)),
AnimatedEntrance(delay: Duration(milliseconds: 240), child: GovernorateSelector(...)),
AnimatedEntrance(delay: Duration(milliseconds: 320), child: CategoryGrid(...)),
AnimatedEntrance(delay: Duration(milliseconds: 400), child: NearbyProfessionals(...)),
AnimatedEntrance(delay: Duration(milliseconds: 480), child: FeaturedSkills(...)),
```

### Items WITHIN horizontal lists also stagger:
```dart
// Inside ListView.builder for professional cards:
itemBuilder: (context, index) {
  return AnimatedEntrance(
    delay: Duration(milliseconds: 400 + (index * 60)), // base section delay + per-item
    beginOffset: const Offset(0.15, 0),  // slide from end (horizontal)
    child: ProfessionalCard(data: professionals[index]),
  );
}
```

### Other animations required:
- **Page transitions:** SlideTransition right-to-left (LTR) or left-to-right (RTL) + fade, 300ms
- **Button press:** `AnimatedScale` to 0.96 on tap down, back to 1.0 on release, 100ms
- **Banner auto-scroll:** PageView with 500ms `Curves.easeInOutCubic`
- **Shimmer loading:** 1.5s infinite shimmer sweep on skeleton placeholders
- **Bottom sheet:** slide up 350ms `Curves.easeOutCubic`
- **Tab switch:** crossfade 200ms
- **Pull to refresh:** standard `RefreshIndicator` with primary color
- **Heart/favorite toggle:** scale bounce 0.8→1.2→1.0 with `Curves.elasticOut`

---

## PROJECT STRUCTURE — FOLLOW EXACTLY

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── theme/
│   │   ├── app_colors.dart
│   │   ├── app_typography.dart
│   │   ├── app_theme.dart
│   │   └── app_spacing.dart
│   ├── constants/
│   │   ├── api_constants.dart
│   │   └── app_constants.dart
│   ├── router/
│   │   └── app_router.dart
│   ├── network/
│   │   ├── dio_client.dart
│   │   ├── api_response.dart
│   │   └── api_exceptions.dart
│   ├── utils/
│   │   ├── validators.dart
│   │   ├── date_formatter.dart
│   │   └── location_utils.dart
│   ├── providers/
│   │   └── app_settings_provider.dart  ← LOCALE + THEME TOGGLE
│   └── widgets/
│       ├── animated_entrance.dart    ← REUSABLE ANIMATION WIDGET
│       ├── app_button.dart
│       ├── app_input.dart
│       ├── app_card.dart
│       ├── app_avatar.dart
│       ├── app_rating_stars.dart
│       ├── app_chip.dart
│       ├── app_badge.dart
│       ├── app_shimmer.dart
│       ├── app_empty_state.dart
│       └── app_bottom_sheet.dart
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── auth_repository.dart
│   │   │   └── auth_api.dart
│   │   ├── providers/
│   │   │   └── auth_provider.dart
│   │   └── screens/
│   │       ├── splash_screen.dart
│   │       ├── onboarding_screen.dart
│   │       ├── login_screen.dart
│   │       ├── register_screen.dart
│   │       ├── otp_screen.dart
│   │       ├── forgot_password_screen.dart
│   │       └── reset_password_screen.dart
│   ├── home/ ...
│   ├── categories/ ...
│   ├── professionals/ ...
│   ├── service_requests/ ...
│   ├── tracking/ ...
│   ├── chat/ ...
│   ├── marketplace/ ...
│   ├── reviews/ ...
│   ├── favorites/ ...
│   ├── notifications/ ...
│   ├── settings/ ...
│   └── professional_dashboard/ ...
└── l10n/
    ├── app_ar.arb
    └── app_en.arb
```

---

## CODE STYLE RULES

1. **Every color** from `AppColors` — NEVER hardcode hex values
2. **Every text style** from `AppTypography` — NEVER inline font sizes
3. **Every spacing** from `AppSpacing` — NEVER magic numbers for padding/margin
4. **Every string** from ARB localization files — NEVER hardcode display text
5. **Every screen** uses `AnimatedEntrance` wrappers with stagger delays
6. **Every list** uses `AnimatedEntrance` per-item with index-based delays
7. **Every button** uses `app_button.dart` shared widget — not custom ones per screen
8. **Every input** uses `app_input.dart` shared widget — not custom TextFields
9. **Riverpod** for all state — no `setState` except inside shared widgets
10. **GoRouter** for all navigation — no `Navigator.push` calls
11. **`EdgeInsetsDirectional`** everywhere — no `EdgeInsets` ever
12. **Feature-based folders** — each feature has data/, providers/, screens/
13. **No business logic in widgets** — use service classes and Riverpod notifiers
14. **Always dispose controllers** — AnimationController, TextEditingController, ScrollController

---

## WHEN BUILDING A SCREEN — CHECKLIST

For each screen you build, verify all of these:

- [ ] Read the HTML mockup file first
- [ ] All colors from `AppColors`
- [ ] All text styles from `AppTypography`  
- [ ] All spacing from `AppSpacing`
- [ ] All strings from ARB files (both `app_ar.arb` and `app_en.arb`)
- [ ] `EdgeInsetsDirectional` used (not `EdgeInsets`)
- [ ] `AnimatedEntrance` wraps each section with stagger delays
- [ ] Items in lists have per-item `AnimatedEntrance` with index delay
- [ ] Buttons use `AppButton` shared widget
- [ ] Inputs use `AppInput` shared widget
- [ ] Works in RTL (test by switching locale)
- [ ] Loading state has shimmer skeletons
- [ ] Empty state has illustration + message
- [ ] Error state has retry button
- [ ] Pull-to-refresh where applicable
- [ ] Riverpod provider for data fetching
- [ ] GoRouter for navigation

---

## BUILD ORDER

Build the app in this exact sequence:

### Phase 1: Foundation (do this FIRST before any screens)
1. `core/theme/app_colors.dart` — all colors from UI_DESIGN_SYSTEM.md
2. `core/theme/app_spacing.dart` — spacing scale
3. `core/theme/app_typography.dart` — text styles with Poppins/Cairo switching
4. `core/theme/app_theme.dart` — ThemeData for light + dark
5. `core/providers/app_settings_provider.dart` — locale (en default) + theme toggle with SharedPreferences
6. `core/widgets/animated_entrance.dart` — the reusable animation widget
7. `core/widgets/app_button.dart` — Primary, Secondary, Text button variants
8. `core/widgets/app_input.dart` — styled text field with all states
9. `core/widgets/app_shimmer.dart` — skeleton loading widget
10. `core/widgets/app_avatar.dart` — avatar with initials fallback
11. `l10n/app_en.arb` (template) + `l10n/app_ar.arb` + `l10n.yaml` — localization with English default
12. `core/router/app_router.dart` — GoRouter with all routes stubbed, RTL-aware transitions
13. `app.dart` — MaterialApp.router with theme + locale from appSettingsProvider
14. `main.dart` — ProviderScope wrapper

### Phase 2: Auth screens
14-20. Splash → Onboarding → Login → Register → OTP → Forgot → Reset

### Phase 3: Main shell + Home
21. MainShell with BottomNavBar (StatefulShellRoute)
22. HomeScreen with all sections

### Phase 4: Continue per SERVICE_APP_FULL_PLAN.md build order


## API INTEGRATION RULES

### Base URL Configuration
- Define these as global constants in a single config file (e.g., lib/core/config/api_config.dart):
```dart
  static const String domain = 'http://127.0.0.1:8000';
  static const String apiVersion = '/api/v1';
  static const String baseUrl = '$domain$apiVersion'; // http://127.0.0.1:8000/api/v1
```
- ALL API calls use `baseUrl` as the Dio baseUrl — never hardcode the domain or version anywhere else.
- When the domain changes for staging/production, ONLY this file needs to change.

### Image URL Construction
- The API returns image/icon paths as RELATIVE paths starting with `/storage/...`
  Example: `"icon": "/storage/categories/icons/01KP69YJH4AVQRFW3E4494ZFR5.png"`
- To get the full image URL, ALWAYS prepend `domain` (NOT `baseUrl`):
  `$domain$imagePath` → `http://127.0.0.1:8000/storage/categories/icons/01KP69YJH4AVQRFW3E4494ZFR5.png`
- Create a helper function in api_config.dart:
```dart
  static String imageUrl(String? path) => path != null ? '$domain$path' : '';
```
- Use this helper EVERYWHERE an image from the API is displayed — never concatenate manually in widgets.

### Postman MCP Usage
- The Postman MCP server is configured and available.
- Collection name: "Hirfli API v1"
- BEFORE writing any API call, ALWAYS use the Postman MCP to:
  1. Find the exact endpoint in the collection
  2. Read the request body / query params / headers
  3. Read the example response JSON
  4. Match your Dart models EXACTLY to the response structure
- NEVER guess API request/response shapes. Always verify via Postman MCP first.
- If an endpoint is ambiguous, check multiple examples in the collection.

### API Architecture
- HTTP client: Dio with interceptors (auth, error, logging)
- State management: Riverpod 2.x with AsyncValue for all API states
- Pattern: Repository → Provider → UI (screens never call Dio directly)
- Error handling: All API calls must handle errors gracefully — show user-friendly messages, never crash
- Token: Stored in flutter_secure_storage, attached via Dio interceptor

### Integration Rules — DO NOT BREAK THE UI
- NEVER modify existing widget trees, layouts, colors, themes, fonts, padding, margins, animations, or transitions
- ONLY add: data binding, state management connections, API calls, loading/error states
- If a screen needs a loading state, use shimmer/skeleton matching the existing card shapes
- If a screen needs an error state, show a centered message with retry button — matching the app's design system
- All text fields with _ar/_en suffixes: use the localized version based on app locale

### WebSocket (Laravel Reverb)
- Use laravel_echo_dart + web_socket_channel
- Connect after successful login, disconnect on logout
- Auto-reconnect with exponential backoff on disconnect
- Channels use the format: private-{resource}.{id}

### Pagination
- API returns paginated responses with meta: { current_page, last_page, per_page, total }
- Implement infinite scroll — trigger load next page when user scrolls to 80% of list
- Show loading indicator at bottom while fetching next page
- Never duplicate items in the list
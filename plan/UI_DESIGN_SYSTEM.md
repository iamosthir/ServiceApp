# HIRFLI — UI Design System & Flutter Implementation Guide
## For Claude Code Agent — Follow This Exactly

---

## DESIGN PHILOSOPHY

**Aesthetic Direction:** Modern Warmth — Clean, trustworthy, premium but approachable.
Not cold-corporate, not playful-childish. Think: a well-designed fintech app meets a friendly neighborhood marketplace.

**Key Principles:**
1. **Depth through subtle shadows** — Cards float, not sit flat
2. **Generous whitespace** — Let content breathe (min 16px padding)
3. **Bold primary actions** — One clear CTA per screen, always visible
4. **Micro-animations** — Page transitions, button presses, loading states
5. **Consistent radius** — Rounded corners create warmth (16px default, 24px for cards, 32px for buttons)

---

## COLOR SYSTEM

### Light Theme
```dart
// Primary Palette
static const Color primaryDark    = Color(0xFF0B3D2E);  // Deep forest — headers, emphasis
static const Color primary        = Color(0xFF14A76C);  // Emerald green — primary actions, links
static const Color primaryLight   = Color(0xFFE8F8F0);  // Mint wash — backgrounds, chips

// Accent (CTA / Highlights)
static const Color accent         = Color(0xFFFF8C42);  // Warm amber — CTA buttons, badges
static const Color accentLight    = Color(0xFFFFF3E8);  // Peach tint — accent backgrounds

// Neutrals
static const Color textPrimary    = Color(0xFF1A1D21);  // Near-black — headings
static const Color textSecondary  = Color(0xFF6B7280);  // Cool gray — body text
static const Color textTertiary   = Color(0xFF9CA3AF);  // Light gray — placeholders, hints
static const Color divider        = Color(0xFFE5E7EB);  // Separator lines
static const Color background     = Color(0xFFF9FAFB);  // Off-white page background
static const Color surface        = Color(0xFFFFFFFF);  // Card/sheet background
static const Color surfaceElevated = Color(0xFFFFFFFF); // Elevated cards

// Semantic
static const Color success        = Color(0xFF10B981);  // Green
static const Color warning        = Color(0xFFF59E0B);  // Amber
static const Color error          = Color(0xFFEF4444);  // Red
static const Color info           = Color(0xFF3B82F6);  // Blue
static const Color star           = Color(0xFFFBBF24);  // Gold — ratings
```

### Dark Theme
```dart
static const Color dPrimaryDark    = Color(0xFF14A76C);
static const Color dPrimary        = Color(0xFF2DD4A0);
static const Color dPrimaryLight   = Color(0xFF0F2922);

static const Color dAccent         = Color(0xFFFFAB6B);
static const Color dAccentLight    = Color(0xFF2A1F14);

static const Color dTextPrimary    = Color(0xFFF3F4F6);
static const Color dTextSecondary  = Color(0xFF9CA3AF);
static const Color dTextTertiary   = Color(0xFF6B7280);
static const Color dDivider        = Color(0xFF2D3139);
static const Color dBackground     = Color(0xFF111318);
static const Color dSurface        = Color(0xFF1A1D24);
static const Color dSurfaceElevated = Color(0xFF22262E);
```

---

## TYPOGRAPHY

**Font Family:** `Poppins` (Latin) + `Cairo` (Arabic)
Both are on Google Fonts. Use `google_fonts` package in Flutter.

```dart
// Heading Hierarchy
displayLarge:   Poppins  700  32px  letterSpacing: -0.5
displayMedium:  Poppins  700  28px  letterSpacing: -0.3
displaySmall:   Poppins  600  24px
headlineLarge:  Poppins  600  22px
headlineMedium: Poppins  600  20px
headlineSmall:  Poppins  600  18px

// Body
titleLarge:     Poppins  500  17px
titleMedium:    Poppins  500  15px
titleSmall:     Poppins  500  13px
bodyLarge:      Poppins  400  16px  lineHeight: 1.5
bodyMedium:     Poppins  400  14px  lineHeight: 1.5
bodySmall:      Poppins  400  12px  lineHeight: 1.4
labelLarge:     Poppins  600  14px  letterSpacing: 0.5  (BUTTON TEXT)
labelMedium:    Poppins  500  12px
labelSmall:     Poppins  500  10px

// Arabic: Replace Poppins with Cairo, same weights
```

---

## SPACING SCALE

```dart
// Use multiples of 4
static const double xs  = 4;
static const double sm  = 8;
static const double md  = 12;
static const double base = 16;
static const double lg  = 20;
static const double xl  = 24;
static const double xxl = 32;
static const double xxxl = 40;
static const double huge = 48;
static const double mega = 64;

// Screen horizontal padding: 20px (all screens)
// Card internal padding: 16px
// Section vertical gap: 24px
// List item vertical gap: 12px
```

---

## COMPONENT SPECIFICATIONS

### Primary Button (CTA)
```
Height: 56px
Border Radius: 28px (pill shape)
Background: accent (FF8C42)
Text: White, labelLarge (Poppins 600 14px), uppercase tracking 0.5
Shadow: 0 4px 16px rgba(255,140,66,0.3)
Pressed: Scale 0.97, shadow reduces
Disabled: Opacity 0.5
Loading: White CircularProgressIndicator inside
Full width: Always (minus 20px horizontal margin)
```

### Secondary Button
```
Height: 56px
Border Radius: 28px
Background: Transparent
Border: 1.5px solid primary (14A76C)
Text: primary color, labelLarge
Pressed: Background primaryLight (E8F8F0)
```

### Text Button
```
No background, no border
Text: primary color, titleMedium (500 15px)
Underline on hover/focus
```

### Input Field
```
Height: 56px
Border Radius: 16px
Background: surface (white) in light, dSurface in dark
Border: 1.5px solid divider (E5E7EB)
Focused Border: 2px solid primary (14A76C)
Error Border: 2px solid error (EF4444)
Padding: horizontal 16px
Label: Above field, bodySmall (12px), textSecondary, margin-bottom 6px
Hint: textTertiary, bodyMedium
Prefix Icon: 20px, textTertiary
Error Text: Below field, bodySmall, error color, margin-top 4px
```

### Card
```
Border Radius: 24px
Background: surface
Shadow: 0 2px 12px rgba(0,0,0,0.06)
Padding: 16px
Margin between cards: 12px
```

### Bottom Sheet
```
Border Radius: top-left 24px, top-right 24px
Handle bar: 40px wide, 4px tall, centered, divider color, margin-top 8px
Background: surface
Max height: 90% screen
```

### App Bar
```
Height: 56px (+ status bar)
Background: transparent or surface (no elevation default)
Title: headlineMedium (600 20px), textPrimary, center or left
Back button: 44x44px tap target, icon 24px
```

### Bottom Navigation Bar
```
Height: 72px (+ safe area)
Background: surface
Shadow: 0 -2px 12px rgba(0,0,0,0.06)
Items: 5
Active: primary color, icon filled, label bold
Inactive: textTertiary, icon outlined
Icon size: 24px
Label: labelSmall (10px)
Active indicator: Pill shape behind icon, primaryLight background
```

### Avatar
```
Small: 40x40px, radius 20px
Medium: 56x56px, radius 28px
Large: 80x80px, radius 40px
XLarge: 120x120px, radius 60px
Border: 2px white (for on-image placement)
Placeholder: Primary background + white initials
```

### Rating Stars
```
Icon: Star filled / Star outline
Size: 16px (compact), 24px (normal), 32px (input)
Color: star (FBBF24) filled, divider outlined
Spacing: 2px between
```

### Chip / Tag
```
Height: 32px
Border Radius: 16px
Padding: horizontal 12px
Background: primaryLight
Text: primary, labelMedium
Selected: primary background, white text
```

### Badge / Counter
```
Min size: 20px diameter
Border Radius: 10px
Background: error (EF4444)
Text: White, labelSmall, bold
Position: top-right of parent, offset (-4, -4)
```

---

## ANIMATION SPECIFICATIONS

```dart
// Page Transitions
Duration: 300ms
Curve: Curves.easeOutCubic
Type: SlideTransition (right to left) + FadeTransition

// Button Press
Duration: 100ms
Scale: 0.97
Curve: Curves.easeInOut

// List Item Appear (staggered)
Duration: 400ms per item
Delay: 50ms between items
Curve: Curves.easeOutBack
Type: FadeIn + SlideUp (20px)

// Modal / Bottom Sheet
Duration: 350ms
Curve: Curves.easeOutCubic
Type: SlideUp from bottom

// Skeleton Loading
Duration: 1500ms, repeat
Type: Shimmer gradient sweep (left to right)
Colors: [divider, surface, divider]

// Banner Auto-Scroll
Duration: 4000ms per slide
Transition: 500ms, Curves.easeInOutCubic
Indicator: Animated width change on active dot

// Success Checkmark
Duration: 600ms
Type: Scale up + bounce (Curves.elasticOut)
```

---

## ICON SYSTEM

Use **Lucide Icons** (via `lucide_icons` Flutter package) as primary icon set.
Consistent 24px size, 1.5px stroke weight.

Key icons mapping:
```
Home:        home / home (filled when active)
Categories:  grid-2x2 / layout-grid
Chat:        message-circle / message-circle (filled)
Marketplace: shopping-bag / shopping-bag (filled)
Settings:    settings / settings (filled)
Search:      search
Filter:      sliders-horizontal
Location:    map-pin
Phone:       phone
WhatsApp:    (custom SVG — WhatsApp logo)
Star:        star / star (filled)
Heart:       heart / heart (filled)
Back:        chevron-left (LTR) / chevron-right (RTL)
Close:       x
Camera:      camera
Send:        send-horizontal
Notification: bell
User:        user
Clock:       clock
Check:       check-circle
Navigate:    navigation
```

---

## SCREEN STRUCTURE TEMPLATE

Every screen in the app follows this skeleton:

```dart
class ExampleScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      // App bar: transparent or surface, no default elevation
      appBar: ...,

      // Body: SingleChildScrollView or CustomScrollView
      // Horizontal padding: 20px via Padding widget
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: ...
        ),
      ),

      // Bottom: Fixed CTAs go in bottomNavigationBar or bottomSheet
      // NOT inside scrollable body
    );
  }
}
```

---

## RTL / LOCALIZATION NOTES

- All directional icons flip in RTL (chevrons, arrows)
- Text alignment follows locale automatically
- Padding/Margin: Use `EdgeInsetsDirectional` not `EdgeInsets` for start/end
- Row children order reverses automatically with `TextDirection`
- Store all strings in ARB files, never hardcode
- Default locale: English (en) — Arabic (ar) supported via toggle
- Font switches: Poppins → Cairo based on locale

---

## IMAGE / ASSET CONVENTIONS

```
assets/
├── images/
│   ├── logo.svg                    # App logo (SVG for crispness)
│   ├── logo_dark.svg               # Dark theme variant
│   ├── onboarding_1.svg            # Onboarding illustrations
│   ├── onboarding_2.svg
│   ├── onboarding_3.svg
│   ├── empty_state_orders.svg      # Empty states
│   ├── empty_state_chat.svg
│   ├── empty_state_favorites.svg
│   └── placeholder_avatar.svg
├── icons/
│   └── whatsapp.svg                # Custom brand icons
└── animations/
    ├── splash_logo.json            # Lottie animations
    ├── success_check.json
    ├── loading_dots.json
    └── location_pulse.json
```

---

## FLUTTER PROJECT STRUCTURE

```
lib/
├── main.dart
├── app.dart                          # MaterialApp + theme + routing
│
├── core/
│   ├── theme/
│   │   ├── app_colors.dart           # All colors (light + dark)
│   │   ├── app_typography.dart       # Text styles
│   │   ├── app_theme.dart            # ThemeData builder
│   │   └── app_spacing.dart          # Spacing constants
│   ├── constants/
│   │   ├── api_constants.dart        # Base URL, endpoints
│   │   └── app_constants.dart        # Timeouts, limits
│   ├── router/
│   │   └── app_router.dart           # GoRouter configuration
│   ├── network/
│   │   ├── dio_client.dart           # Dio setup + interceptors
│   │   ├── api_response.dart         # Generic response wrapper
│   │   └── api_exceptions.dart       # Error handling
│   ├── utils/
│   │   ├── validators.dart           # Form validation helpers
│   │   ├── date_formatter.dart
│   │   └── location_utils.dart
│   └── widgets/                      # SHARED WIDGETS (reusable)
│       ├── app_button.dart           # Primary, Secondary, Text buttons
│       ├── app_input.dart            # Styled TextField
│       ├── app_card.dart             # Styled card wrapper
│       ├── app_avatar.dart           # Avatar with placeholder
│       ├── app_rating_stars.dart     # Star display + input
│       ├── app_chip.dart             # Category chips
│       ├── app_badge.dart            # Notification badge
│       ├── app_shimmer.dart          # Skeleton loading
│       ├── app_empty_state.dart      # Empty state with illustration
│       ├── app_error_state.dart      # Error state with retry
│       ├── app_bottom_sheet.dart     # Styled bottom sheet
│       ├── app_snackbar.dart         # Styled snackbar
│       └── map_view.dart             # Reusable Google Map
│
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
│   │
│   ├── home/
│   │   ├── data/
│   │   ├── providers/
│   │   └── screens/
│   │       └── home_screen.dart
│   │       └── widgets/
│   │           ├── banner_carousel.dart
│   │           ├── category_grid.dart
│   │           └── nearby_professionals.dart
│   │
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
│
└── l10n/
    ├── app_ar.arb                    # Arabic strings
    └── app_en.arb                    # English strings
```

---

> **INSTRUCTION TO CLAUDE CODE AGENT:**
> When implementing each screen, reference the JSX mockup images and this design system.
> Match colors, spacing, typography, and component styles EXACTLY.
> Every widget should use the shared theme — never hardcode colors or font sizes.
> Use Riverpod for all state. Use GoRouter for navigation.
> All text must come from ARB localization files.

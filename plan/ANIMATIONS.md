# ANIMATIONS.md — Complete Animation Specifications

## PHILOSOPHY
Every transition should feel like the UI is breathing — elements gently rise into position 
as if floating up from below. Nothing appears instantly. Nothing jumps. The entire app 
should feel like a choreographed sequence where each piece knows when to enter.

---

## 1. STAGGERED SCREEN ENTRANCE (Core Pattern)

When ANY screen loads, its child sections animate in one by one from bottom to top.

### Timing:
```
Section 0:  delay    0ms   (top bar / header)
Section 1:  delay   80ms   (search bar / subtitle)
Section 2:  delay  160ms   (primary content - banner, form fields start)
Section 3:  delay  240ms   (secondary content)
Section 4:  delay  320ms   (tertiary content)
Section 5:  delay  400ms   (additional sections)
Section N:  delay  (N × 80)ms
```

### Each section animation:
```
Duration:    500ms
Curve:       Curves.easeOutCubic
Fade:        0.0 → 1.0
Slide:       Offset(0, 0.08) → Offset.zero   (8% of parent height, from below)
```

### Example — Home Screen stagger map:
```
 0ms  ┃ Top bar (greeting + avatar + bell)
 80ms ┃ Search bar
160ms ┃ Banner carousel
240ms ┃ Governorate chips
320ms ┃ Category grid header + grid
400ms ┃ Nearby professionals header + cards
480ms ┃ Featured skills header + cards
```

### Example — Login Screen stagger map:
```
 0ms  ┃ Logo + app name
 80ms ┃ "Welcome back" title + subtitle
160ms ┃ Phone/Email tab switcher
240ms ┃ Phone number input (or email input)
320ms ┃ Password input (email mode only)
400ms ┃ CTA button
480ms ┃ Divider + social login row
560ms ┃ "Don't have an account?" text
```

---

## 2. ITEMS INSIDE HORIZONTAL LISTS

Horizontal scroll lists (professionals, skills, banners) have their items stagger from the leading edge.

### Timing:
```
Item 0:  sectionDelay +   0ms
Item 1:  sectionDelay +  60ms
Item 2:  sectionDelay + 120ms
Item 3:  sectionDelay + 180ms
...
Item N:  sectionDelay + (N × 60)ms
Cap at:  sectionDelay + 300ms  (items beyond 5 use same delay — prevents long waits)
```

### Each item animation:
```
Duration:    400ms
Curve:       Curves.easeOutCubic
Fade:        0.0 → 1.0
Slide:       Offset(0.15, 0) → Offset.zero   (15% from the trailing edge, horizontal)
```

### Implementation:
```dart
itemBuilder: (context, index) {
  final itemDelay = Duration(
    milliseconds: sectionBaseDelay + (index.clamp(0, 5) * 60),
  );
  return AnimatedEntrance(
    delay: itemDelay,
    duration: const Duration(milliseconds: 400),
    beginOffset: const Offset(0.15, 0), // horizontal slide
    child: ProfessionalCard(data: list[index]),
  );
}
```

---

## 3. ITEMS INSIDE VERTICAL LISTS / GRIDS

Vertical lists (order history, chat list, reviews) stagger from top.

### Timing:
```
Item 0:   0ms
Item 1:  50ms
Item 2: 100ms
...
Cap:    250ms (items beyond 5 share the same delay)
```

### Each item animation:
```
Duration:    400ms
Curve:       Curves.easeOutCubic
Fade:        0.0 → 1.0
Slide:       Offset(0, 0.05) → Offset.zero   (5% from below, vertical — subtler than sections)
```

### Grid items (category grid):
Same as vertical but items go left-to-right then top-to-bottom:
```
Item index 0 (row0 col0):   0ms
Item index 1 (row0 col1):  40ms
Item index 2 (row0 col2):  80ms
Item index 3 (row0 col3): 120ms
Item index 4 (row1 col0): 160ms
...
```

---

## 4. PAGE TRANSITIONS (GoRouter)

All route transitions use a custom `SlideTransition` + `FadeTransition`.

```dart
// In app_router.dart — custom transition builder:
CustomTransitionPage(
  child: screen,
  transitionDuration: const Duration(milliseconds: 300),
  reverseTransitionDuration: const Duration(milliseconds: 250),
  transitionsBuilder: (context, animation, secondaryAnimation, child) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final slideBegin = Offset(isRtl ? -1.0 : 1.0, 0); // Slide from correct side

    return SlideTransition(
      position: Tween<Offset>(
        begin: slideBegin,
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      )),
      child: FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: Curves.easeOut,
        ),
        child: child,
      ),
    );
  },
)
```

### Bottom sheet pages (modal):
```dart
// Slide from bottom:
transitionsBuilder: (context, animation, _, child) {
  return SlideTransition(
    position: Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    )),
    child: child,
  );
}
```

### Tab switches inside MainShell:
```dart
// Crossfade between tab bodies:
AnimatedSwitcher(
  duration: const Duration(milliseconds: 200),
  switchInCurve: Curves.easeOut,
  child: currentTabBody,  // key: ValueKey(tabIndex)
)
```

---

## 5. INTERACTIVE MICRO-ANIMATIONS

### Button press (all buttons):
```dart
// Wrap every button in:
GestureDetector(
  onTapDown: (_) => _scaleController.reverse(),  // scale to 0.96
  onTapUp: (_) => _scaleController.forward(),     // back to 1.0
  onTapCancel: () => _scaleController.forward(),
  child: AnimatedScale(
    scale: _isPressed ? 0.96 : 1.0,
    duration: const Duration(milliseconds: 100),
    curve: Curves.easeInOut,
    child: buttonContent,
  ),
)
```

### Favorite heart toggle:
```dart
// On tap:
// 1. Scale down to 0.8 (80ms)
// 2. Bounce up to 1.2 (200ms, Curves.easeOut)
// 3. Settle to 1.0 (150ms, Curves.elasticOut)
// Total: ~430ms
// Color: simultaneously transition gray → red (filled)
```

### Rating stars (input mode):
```dart
// When user taps a star:
// 1. Selected star scales to 1.3 then 1.0 (Curves.elasticOut, 300ms)
// 2. Stars to the left fill sequentially with 30ms stagger
// 3. Color animates from gray to gold (#FBBF24)
```

### Pull to refresh:
```dart
RefreshIndicator(
  color: AppColors.primary,        // green spinner
  backgroundColor: AppColors.surface,
  displacement: 60,
  strokeWidth: 2.5,
  onRefresh: () => ref.refresh(homeDataProvider.future),
  child: scrollableContent,
)
```

### Shimmer loading skeleton:
```dart
// Duration: 1500ms, infinite repeat
// Direction: start → end (auto-flips in RTL)
// Base color: AppColors.divider (E5E7EB)
// Highlight color: AppColors.surface (FFFFFF)
// Shape: matches the widget it replaces (same dimensions, border-radius)
```

---

## 6. BANNER CAROUSEL SPECIFIC

```dart
// Auto-scroll:
Timer.periodic(const Duration(seconds: 4), (_) {
  final next = (_currentPage + 1) % bannerCount;
  _pageController.animateToPage(
    next,
    duration: const Duration(milliseconds: 500),
    curve: Curves.easeInOutCubic,
  );
});

// Dot indicator animation:
// Active dot: width animates 6→20px over 300ms (Curves.easeOut)
// Color: simultaneously animates gray → primary
// Use AnimatedContainer for each dot
```

---

## 7. OTP INPUT SPECIAL

```dart
// When a digit is entered in an OTP box:
// 1. Box border color animates gray → green (200ms)
// 2. Box background animates white → primaryLight (200ms)
// 3. Digit text scales from 0.5 → 1.0 (Curves.easeOutBack, 250ms)
// 4. Focus auto-advances to next box
// 5. Subtle bounce on the next box border (pulse animation, 150ms)

// When all 6 digits filled:
// 1. All boxes simultaneously pulse scale 1.0 → 1.05 → 1.0 (200ms)
// 2. Auto-submit after 300ms delay
// 3. Loading state: boxes fade to 0.6 opacity, spinner appears center

// Error state:
// 1. All boxes shake horizontally (translate X: 0 → -8 → 8 → -4 → 4 → 0, 400ms)
// 2. Color animates green → red simultaneously
// 3. After shake: boxes clear, focus returns to first box
```

---

## 8. SPLASH SCREEN SPECIFIC

```dart
// Sequence (total ~2.5s):
// 0ms:     Screen appears, dark green background
// 0ms:     Glow pulse begins (infinite, 3s cycle, radial gradient opacity 0.5→0.8)
// 200ms:   Logo container scales from 0.8 → 1.0 (Curves.easeOutCubic, 600ms)
// 200ms:   Logo container fades from 0.0 → 1.0 (parallel with scale)
// 600ms:   App name text fades in (Curves.easeOut, 400ms)
// 800ms:   Tagline fades in (Curves.easeOut, 300ms)
// 1200ms:  Loading dots appear (Curves.easeOut, 200ms)
// 1200ms+: Dots bounce loop (staggered 200ms, infinite)
// 2500ms:  Entire screen fades out (300ms) → navigate to next screen
```

---

## 9. ONBOARDING SWIPE

```dart
// Page transition:
// Uses PageView with default physics (BouncingScrollPhysics)
// Custom page transition: simultaneous slide + slight scale
// Outgoing page: slides out + scales to 0.92
// Incoming page: slides in from edge + scales from 0.92 → 1.0

// Dot indicator:
// Active dot width animates: 6 → 20px (300ms, Curves.easeOut)
// Background color animates: gray → primary

// "Get Started" button (page 3):
// When reaching page 3:
// 1. Button color morphs amber → green (400ms)
// 2. Text crossfades "Next" → "Get started" (200ms)
// 3. Subtle bounce scale (1.0 → 1.05 → 1.0, Curves.elasticOut, 400ms)
```

---

## 10. SEARCH BAR HERO ANIMATION

```dart
// Home screen search bar → Search screen:
// Uses Flutter Hero widget:
// 1. Search bar container morphs from rounded (radius 16) to full-width header
// 2. Placeholder text fades out
// 3. Real TextField fades in + gets autofocus
// 4. Filter button slides out to the right
// 5. Back button slides in from the left
// Total transition: 300ms
//
// Hero tag: 'search-bar'
```

---

## SUMMARY — ANIMATION DURATION CHEAT SHEET

| Animation | Duration | Curve | Delay Pattern |
|-----------|----------|-------|--------------|
| Section entrance | 500ms | easeOutCubic | N × 80ms |
| Horizontal list item | 400ms | easeOutCubic | base + N × 60ms |
| Vertical list item | 400ms | easeOutCubic | N × 50ms |
| Grid item | 400ms | easeOutCubic | N × 40ms |
| Page transition | 300ms | easeOutCubic | — |
| Button press | 100ms | easeInOut | — |
| Tab switch | 200ms | easeOut | — |
| Bottom sheet | 350ms | easeOutCubic | — |
| Banner auto-scroll | 500ms | easeInOutCubic | every 4s |
| Dot indicator | 300ms | easeOut | — |
| Favorite toggle | 430ms | elasticOut | — |
| Shimmer cycle | 1500ms | linear | infinite |
| Pull to refresh | system | system | — |
| OTP digit enter | 250ms | easeOutBack | — |
| OTP error shake | 400ms | easeInOut | — |
| Splash sequence | 2500ms | various | choreographed |

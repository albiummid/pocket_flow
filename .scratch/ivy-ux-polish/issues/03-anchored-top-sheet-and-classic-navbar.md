# 03: Anchored top sheet & 2-tab shell with Classic/Modern navbar modes

**What to build:** Move Plan out of the bottom navigation bar into the top menu sheet as a pushed screen, convert the bottom shell to 2 primary tabs (`Home` and `Money`), add a persisted Navbar Style setting switching between **Modern** (floating capsule + right `+`) and **Classic** (Ivy Wallet-style full-width bar with `Home` left, centered `+`, and `Money` right), and upgrade the top menu sheet to expand with an anchor animation from the tapped header button.

**Blocked by:** 02: Remove navbar glass shine rim & propagate accent color tokens

**Status:** ready-for-agent

- [ ] Bottom navigation shell hosts 2 tabs (`Home` and `Money`), and `Plan` opens as a pushed route from the top menu sheet.
- [ ] `AppSettings` persists a `navbarStyle` preference (`modern` | `classic`, defaulting to `modern`), exposed in Settings/Customize.
- [ ] `Modern` mode renders the 2-tab floating capsule + right-side `+` button; `Classic` mode renders an Ivy-style full-width docked bar with `Home` on the left, centered `+`, and `Money` on the right.
- [ ] `showAppTopSheet` animates with an anchored reveal (scale/size + fade) originating from the tapped header button's position.
- [ ] Widget tests verify 2-tab navigation, switching between `Modern` and `Classic` navbar modes, and opening `Plan` from the top menu sheet.

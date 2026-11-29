# 02: Remove navbar glass shine rim & propagate accent color tokens

**What to build:** Remove the 1px top-lit glass shine border rendered over the floating capsule navbar and `+` button in Cupertino mode, and extend accent color derivation so selecting any accent color in Customize updates the navbar active pill, navbar active label, Plan day-strip selected pill, and accent-tinted gradients across light, dark, and pure-black themes while preserving 4.5:1 text contrast.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

- [ ] Neither the floating capsule navbar nor the `+` button renders the `_GlassRim` shine border in Cupertino or Material mode.
- [ ] `AppColors.withAccent` dynamically derives `navActivePill`, `navActiveLabel`, and `dayPillSelectedBottom` from the chosen accent color with at least 4.5:1 label contrast in light, dark, and pure-black modes.
- [ ] Accent-tinted gradients (`AppGradients` and menu/card accents) read from theme `AppColors` rather than hardcoded rose/crimson constants.
- [ ] Unit and widget tests verify accent propagation to navbar active tokens, Plan day-strip tokens, and contrast thresholds across brightness modes.

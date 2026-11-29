# 04: Ivy-style unified bottom sheet frame & Add flow conversions

**What to build:** Standardize all bottom sheets on an Ivy Wallet-inspired layout (rounded top corners, bold header with close and optional delete icon buttons, scrollable inline controls, and a pinned full-width pill CTA at the bottom), and convert Add Account, Schedule Planned Payment, Add Category, and Add Buying List Item from full-screen routes or centered dialogs into bottom sheets while keeping Buying List and Notepad as full screens whose add actions open bottom sheets.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

- [ ] Shared bottom sheet frame provides consistent Ivy-style header (title, close button, optional delete action) and pinned full-width pill primary CTA.
- [ ] Creating an Account, scheduling/editing a Planned Payment, adding a Category, and adding a Buying List item all open in bottom sheets instead of full-screen routes or centered dialogs.
- [ ] Buying List and Notepad remain full screens for browsing/editing, with their item-creation actions opening bottom sheets.
- [ ] Existing bottom sheets (Budgets, Goals, Loans, Jewelry, Quick Add) adopt the unified header/CTA anatomy without regressions.
- [ ] Widget tests verify opening, submitting, and dismissing each converted Add bottom sheet.

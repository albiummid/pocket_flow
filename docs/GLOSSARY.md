# Pocket Flow Domain Glossary

Core domain terms used across the codebase and documentation.

- **Khata (খাতা)**: Traditional paper ledger; the visual and conceptual inspiration for Pocket Flow's daily transaction ledger.
- **Paisa**: Integer minor unit of BDT (1 BDT = 100 paisa). All monetary amounts are stored as integer minor units (`Money`), never `double`.
- **Lakh / Crore**: South Asian numbering grouping (`1,00,000` / `1,00,00,000`) used for BDT formatting.
- **Safe-to-spend**: Daily discretionary budget computed as `dailyBudget = (free + spentToday - billsBeforeNextIncome) / daysUntilNextIncome`, with `remaining = max(0, dailyBudget - spentToday)`.
- **DPS (Deposit Pension Scheme)**: Recurring fixed-deposit savings account common in Bangladesh.
- **MFS (Mobile Financial Services)**: Mobile wallets such as bKash, Nagad, and Rocket.
- **Jewelry weight units**: Stored internally as integer milligrams, displayed in `gram`, `tola`, `vori` (bhori), `ana`, and `rati`.
- **Zakat Nisab**: Minimum wealth threshold for Zakat eligibility (2.5%), measured against either gold (7.5 tola = 87.48 g) or silver (52.5 tola = 612.36 g).

# Design direction

POS Platform uses a professional restaurant-software look: a **white workspace**, **dark navy navigation**, clear typography, large touch targets, rounded cards, responsive layouts and consistent spacing. The Flutter Admin and Staff station screens take every token from `apps/packages/pos_core/lib/src/theme`, so they stay consistent. The customer websites and the Staff kiosk (**Quiosque**) intentionally use a separate warm cream/tomato-red/amber appetite-driven visual language to match each restaurant's logo and make customers want to order and eat.

## Palette

| Token (`PosColors`) | Hex | Use |
|---------------------|-----|-----|
| `white` | `#FFFFFF` | Workspace cards, inputs, navigation text/icon when active |
| `darkNavy` | `#102A43` | Navigation sidebar background, headings, primary text |
| `secondaryNavy` | `#163B65` | Selected navigation item, dark secondary surfaces |
| `blue` | `#2563EB` | Primary buttons, links, focus rings, progress indicators |
| `background` | `#F5F7FA` | App and workspace background |
| `border` | `#DCE3EB` | Card borders, dividers, input borders, outlined buttons |
| `success` | `#15803D` | Success badges and "Online" connection state |
| `warning` | `#D97706` | Warning badges and "API degraded" connection state |
| `error` | `#DC2626` | Error text, error panels, destructive buttons, offline state |

Supporting navy-tinted neutrals used only for text hierarchy:

| Token (`PosColors`) | Hex | Use |
|---------------------|-----|-----|
| `textSecondary` | `#486581` | Secondary body text, helper copy |
| `textMuted` | `#627D98` | Captions, hints, placeholder text |
| `textOnNavyMuted` | `#BCCCDC` | Inactive navigation labels and footer text on navy |
| `navyBorder` | `#1E3A5F` | Dividers and borders on the dark navy sidebar |

## Typography

The system UI font stack (San Francisco on Apple devices, Roboto on Android, Segoe UI/others elsewhere) keeps the apps native and fast. `PosTheme.light()` defines the hierarchy:

| Style | Size / weight | Typical use |
|-------|---------------|-------------|
| `displaySmall` | 32 / w700 | Large headline numbers or welcome titles |
| `headlineMedium` | 26 / w700 | Page titles (`PosPageHeader`) |
| `headlineSmall` | 22 / w700 | Section titles |
| `titleLarge` | 18 / w600 | Card titles, app bar titles, dialog titles |
| `titleMedium` | 16 / w600 | Empty-state titles, sub-headings |
| `titleSmall` | 14 / w600 | Inline emphasis, error panel titles |
| `bodyLarge` | 16 / w400 | Comfortable reading text |
| `bodyMedium` | 14 / w400 | Default body text |
| `bodySmall` | 13 / w400, muted | Captions, hints, helper notes |
| `labelLarge` | 15 / w600 | Button labels |

## Spacing, radii and sizing

| Token | Values |
|-------|--------|
| `PosSpacing` | `xs` 4, `sm` 8, `md` 12, `lg` 16, `xl` 24, `xxl` 32 |
| `PosRadii` | `sm` 8, `md` 12 (inputs, buttons), `lg` 16 (cards, dialogs), `pill` 999 (badges) |
| `PosBreakpoints` | `tablet` 600, `desktop` 1024, `sidebarWidth` 256 |
| Touch targets | `minTouchTarget` 48, `largeTouchTarget` 56 (large buttons) |

## Shared components (`apps/packages/pos_core/lib/src/widgets`)

| Widget | Purpose |
|--------|---------|
| `PosButton` | Primary, secondary, danger and ghost buttons; medium/large touch sizes; loading state |
| `PosTextField` | Labelled input with helper and error text, icons, keyboard actions |
| `PosDropdown` / `PosDropdownItem` | Select control styled like `PosTextField` |
| `PosCard` | White rounded card with border and optional tap action |
| `PosDialog` / `showPosDialog` / `showPosConfirmDialog` | Dialog surface and confirmation helper |
| `PosSidebar` / `PosNavDestination` | Dark navy navigation list |
| `PosAppShell` | Responsive frame: permanent sidebar at `>= 1024` px, drawer below |
| `PosStatusBadge` | Pill badge in neutral/info/success/warning/error tones |
| `PosLoadingIndicator` | Centered or compact spinner with optional caption |
| `PosEmptyState` | Honest empty workspace with icon, explanation and optional action |
| `PosErrorMessage` | Inline error panel with optional retry |
| `PosConnectionIndicator` | Online / Checking / API degraded / Offline / Not checked indicator |
| `PosPageHeader` | Page title, subtitle and optional trailing action |

## Usage rules

- **Light workspace:** `#F5F7FA` background, white cards with `#DCE3EB` borders, `#102A43` text, `#2563EB` primary actions.
- **Dark navigation:** the sidebar is `#102A43`; the selected item uses `#163B65` with white text and icon; inactive items use `#BCCCDC`.
- **Status colors are functional:** green, amber and red communicate state only (connection, validation, destructive actions); they are never decorative.
- **Generous touch controls:** interactive controls are at least 48 px tall; primary actions on staff screens should use `PosButtonSize.large` (56 px).
- **Responsive first:** layouts switch from drawer navigation to a permanent sidebar at 1024 px and adjust page padding below 600 px.
- **Honest UI:** never show invented restaurants, menus, prices, sales figures or dashboard statistics. Empty states explain what is not available yet and why. Unimplemented features are labelled as such.
- **Payments in-store:** customer-facing surfaces state that payments are taken in-store and never present online checkout.
- **Copy:** plain, factual and concise.

## Application

- **Phase 2:** `pos_core` provides `PosTheme.light()`, tokens and widgets; `pos_admin` and the shared station screens (Waiter, Kitchen/Bar, Cashier) used by both `pos_admin` and `pos_staff` use them.
- **Customer websites and kiosk:** `web/brasa-de-miraflores` and `web/brasa-quente` share a warm cream `#FFF7EA` surface, tomato-red `#C1121F` headline/CTA accents, orange/amber highlights, olive accents, rounded cards and pill CTAs, with each restaurant's logo, hero and gallery photos bundled as fixed assets. The Staff kiosk (**Quiosque**, `apps/pos_staff/lib/src/pages/kiosk_page.dart`) mirrors that visual language with its own `_K` palette (cream `#FFF7EA`, red `#C1121F`, espresso `#1B1714`, amber/gold highlights, warm brown text, soft tile lines) and large touch-first cards/CTAs so the ordering flow feels like the customer website.
- **Later phases:** new Admin/station screens compose the shared `pos_core` widgets; the customer sites and kiosk keep their restaurant-branded warm palette. Both surfaces always state that payment is at the restaurant and never present online checkout.

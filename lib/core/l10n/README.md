# Localization (l10n) Naming Convention Guide

To keep the project organized and make it easier to search for variables in the `.arb` files, we use a hierarchical structure based on prefixes.

## Key Structure

Keys should follow this format:
`[screen_or_module]_[type]_[description]`

### 1. Prefix (Screen or Module)
Indicates the section the variable belongs to. This groups related variables when looking through the file.
-   `fan_curve_`: For everything related to fan curve configuration.
-   `power_`: For power settings, battery, and performance.
-   `settings_`: For general application options (theme, language, etc.).
-   `nav_`: For navigation elements or menus.

### 2. Type (Optional but Recommended)
Helps identify what kind of UI element the key represents.
-   `screen_title`: Title for the entire page.
-   `section_label`: Title for a group or container within the screen.
-   `label`: Labels for fields, sliders, or selectors.
-   `button`: Text inside buttons.
-   `checkbox`: Descriptive text for a checkbox.
-   `option`: Elements within a dropdown or multiple selector.

### 3. Description
A brief description of the element's specific function.

---

## Usage Examples

| Key | Description |
| :--- | :--- |
| `fan_curve_screen_title` | Title for the fan curves screen. |
| `power_button_factory_defaults` | Button to reset power values. |
| `settings_theme_option_dark` | Text for the "Dark" option in the theme selector. |

## General Rules
-   **Lowercase and underscores:** Always use `snake_case`.
-   **Alphabetical Order:** It is recommended to keep variables grouped by their prefix in the `.arb` file.
-   **No Duplicates:** If a variable is purely generic and used across many screens (e.g., "Accept", "Cancel"), you can use a general prefix like `common_`.

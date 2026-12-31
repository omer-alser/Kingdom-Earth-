# Localization Plan

The game is planned to support these ten languages:

| Language | Locale | Direction |
|---|---|---|
| English | en | LTR |
| Arabic | ar | RTL |
| Simplified Chinese | zh_CN | LTR |
| Spanish | es | LTR |
| French | fr | LTR |
| Russian | ru | LTR |
| Portuguese | pt | LTR |
| Hindi | hi | LTR |
| Japanese | ja | LTR |
| German | de | LTR |

## Requirements
- Offer language selection on first launch.
- Detect the device language when possible, while allowing manual selection.
- Keep a language setting that can be changed later.
- Translate menus, settings, missions, notifications, store text, reports, and system messages.
- Keep player-created names unchanged.
- Support Arabic right-to-left layout and suitable fonts.
- Check font coverage and line wrapping for every language.
- Keep translation strings separate from game logic.
- For player chat, preserve the original message and clearly label any machine translation.
- Provide a safe fallback when an optional translation service is unavailable.

Use Godot's TranslationServer and CSV/PO translation resources when implementation begins.

# sls_assistant

Offline, rule-based assistant for Smart Label System (Phase 3). No network, no API keys.

- `DesignAdvisor` — label size sanity, safe margins + auto-fit, text overflow / minimum size /
  Arabic font fallback, thermal contrast, bar-code module width and quiet zones at the printer
  dpi, QR module size. Each finding has a stable code, Arabic + English text and, when safe, an auto-fix.
- `IntentParser` / `AssistantPlanner` — understands Arabic or English requests such as
  «اطبع 100 ملصق من ملف الإكسل بمقاس 50×25 فيه الاسم والسعر والباركود» and returns a step plan
  that always ends in a preview the user confirms.
- `DesignGenerator` — builds a bound label from the request.
- `AssistantProvider` — pluggable interface; only the local provider is active. A cloud/LLM provider
  is a disabled placeholder and needs explicit settings + consent.

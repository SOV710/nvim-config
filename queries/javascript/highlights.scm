; extends
; inherits: (jsx)
; SPDX-FileCopyrightText: 2026 SOV710
; SPDX-License-Identifier: GPL-3.0-or-later

; Parenthesized inheritance keeps JSX nodes out of the TypeScript grammar.

; Svelte 5 runes can also appear in standalone .svelte.js and .svelte.ts.
((call_expression function: (identifier) @function.builtin)
  (#any-of? @function.builtin "$state" "$derived" "$effect" "$props" "$bindable" "$inspect" "$host")
  (#set! priority 105))

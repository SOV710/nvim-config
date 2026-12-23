; SPDX-FileCopyrightText: 2026 SOV710
; SPDX-License-Identifier: GPL-3.0-or-later

; Upstream's blanket raw_text injection also treats styles as JavaScript.
((script_element
  (start_tag) @_tag
  (raw_text) @injection.content)
  (#match? @_tag "\\slang\\s*[=]\\s*['\"]?(ts|typescript)>")
  (#set! injection.language "typescript"))

((script_element
  (start_tag) @_tag
  (raw_text) @injection.content)
  (#not-match? @_tag "\\slang\\s*[=]\\s*['\"]?(ts|typescript)>")
  (#set! injection.language "javascript"))

((style_element
  (start_tag) @_tag
  (raw_text) @injection.content)
  (#match? @_tag "\\slang\\s*[=]\\s*['\"]?scss>")
  (#set! injection.language "scss"))

((style_element
  (start_tag) @_tag
  (raw_text) @injection.content)
  (#not-match? @_tag "\\slang\\s*[=]\\s*['\"]?scss>")
  (#set! injection.language "css"))

((svelte_raw_text) @injection.content
  (#set! injection.language "typescript"))

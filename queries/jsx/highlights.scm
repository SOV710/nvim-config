; SPDX-FileCopyrightText: 2026 SOV710
; SPDX-License-Identifier: GPL-3.0-or-later

; The base JavaScript query also matches these identifiers and operators.
([
  (jsx_opening_element name: (identifier) @tag)
  (jsx_closing_element name: (identifier) @tag)
  (jsx_self_closing_element name: (identifier) @tag)
]
  (#match? @tag "^[a-z]")
  (#set! priority 105))

((jsx_attribute (property_identifier) @tag.attribute)
  (#set! priority 105))

([
  (jsx_opening_element ["<" ">"] @tag.delimiter)
  (jsx_closing_element ["</" ">"] @tag.delimiter)
  (jsx_self_closing_element ["<" "/>"] @tag.delimiter)
]
  (#set! priority 105))

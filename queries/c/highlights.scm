; extends

(call_expression
  function: (parenthesized_expression
    (identifier) @type)
  (#any-of? @type "u8" "u16" "u32" "u64" "i8" "i16" "i32" "i64" "s8" "s16" "s32" "s64" "b8" "b16" "b32" "b64" "f32" "f64")
  (#set! priority 130))

(sizeof_expression
  value: (parenthesized_expression
    (identifier) @type)
  (#any-of? @type "u8" "u16" "u32" "u64" "i8" "i16" "i32" "i64" "s8" "s16" "s32" "s64" "b8" "b16" "b32" "b64" "f32" "f64")
  (#set! priority 130))

(binary_expression
  left: (parenthesized_expression
    (identifier) @type)
  (#any-of? @type "u8" "u16" "u32" "u64" "i8" "i16" "i32" "i64" "s8" "s16" "s32" "s64" "b8" "b16" "b32" "b64" "f32" "f64")
  (#set! priority 130))

(call_expression
  function: (parenthesized_expression
    (identifier) @type)
  (#any-of? @type "sp_u8" "sp_u16" "sp_u32" "sp_u64" "sp_i8" "sp_i16" "sp_i32" "sp_i64" "sp_s8" "sp_s16" "sp_s32" "sp_s64" "sp_b8" "sp_b16" "sp_b32" "sp_b64" "sp_f32" "sp_f64")
  (#set! priority 130))

(sizeof_expression
  value: (parenthesized_expression
    (identifier) @type)
  (#any-of? @type "sp_u8" "sp_u16" "sp_u32" "sp_u64" "sp_i8" "sp_i16" "sp_i32" "sp_i64" "sp_s8" "sp_s16" "sp_s32" "sp_s64" "sp_b8" "sp_b16" "sp_b32" "sp_b64" "sp_f32" "sp_f64")
  (#set! priority 130))

(binary_expression
  left: (parenthesized_expression
    (identifier) @type)
  (#any-of? @type "sp_u8" "sp_u16" "sp_u32" "sp_u64" "sp_i8" "sp_i16" "sp_i32" "sp_i64" "sp_s8" "sp_s16" "sp_s32" "sp_s64" "sp_b8" "sp_b16" "sp_b32" "sp_b64" "sp_f32" "sp_f64")
  (#set! priority 130))

(call_expression
  function: (identifier) @_fn
  arguments: (argument_list
    .
    (identifier) @type
    .)
  (#lua-match? @_fn "_alignof$")
  (#not-any-of? @type "struct" "union" "enum" "unsigned")
  (#set! priority 130))

(call_expression
  function: (identifier) @_fn
  arguments: (argument_list
    .
    (identifier) @keyword.type
    .
    (ERROR (identifier) @type))
  (#lua-match? @_fn "_alignof$")
  (#any-of? @keyword.type "struct" "union" "enum" "unsigned")
  (#set! priority 130))

(call_expression
  function: (identifier) @_fn
  arguments: (argument_list
    .
    (identifier) @type
    .)
  (#lua-match? @_fn "_ALIGNOF$")
  (#not-any-of? @type "struct" "union" "enum" "unsigned")
  (#set! priority 130))

(call_expression
  function: (identifier) @_fn
  arguments: (argument_list
    .
    (identifier) @keyword.type
    .
    (ERROR (identifier) @type))
  (#lua-match? @_fn "_ALIGNOF$")
  (#any-of? @keyword.type "struct" "union" "enum" "unsigned")
  (#set! priority 130))

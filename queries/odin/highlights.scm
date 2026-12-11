; This is from the BradLewis/tree-sitter-odin fork, but modified slightly to work better

; Preprocs

[
  (calling_convention)
  (tag)
] @keyword.directive

; Includes

[
  "import"
  "package"
] @keyword.import

; Keywords

[
  "foreign"
  "using"
  "defer"
  "cast"
  "transmute"
  "auto_cast"
  "map"
  "bit_set"
  "matrix"
] @keyword

[
  "struct"
  "enum"
  "union"
  "bit_field"
] @keyword.type

[
  "proc"
] @keyword.function

[
  "return"
  "or_return"
] @keyword.return

[
  "distinct"
  "dynamic"
] @keyword.modifier

; Conditionals

[
  "if"
  "else"
  "when"
  "switch"
  "case"
  "where"
  "break"
  "or_break"
  "or_continue"
  (fallthrough_statement)
] @keyword.conditional

((ternary_expression
  [
    "?"
    ":"
    "if"
    "else"
    "when"
  ] @keyword.conditional.ternary)
  (#set! "priority" 105))

; Repeats

[
  "for"
  "do"
  "continue"
] @keyword.repeat

; Variables

(identifier) @variable

; Namespaces

(package_declaration (identifier) @module)

(import_declaration alias: (identifier) @module)

(foreign_block (identifier) @module)

(using_statement (identifier) @module)

; Parameters

(parameter (identifier) @variable.parameter ":" "="? (identifier)? @constant)

(default_parameter (identifier) @variable.parameter ":=")

(named_type (identifier) @variable.parameter)

(call_expression argument: (identifier) @variable.parameter "=")

; Functions

;(procedure_declaration (identifier) @type)

(procedure_declaration (identifier) @function (procedure (block)))

(procedure_declaration (identifier) @function (procedure (uninitialized)))

(overloaded_procedure_declaration (identifier) @function)

(call_expression function: (identifier) @function.call)

(call_expression function: (member_expression (identifier) @function.call .))

; Types

(type (identifier) @type)

((type (identifier) @type.builtin)
  (#any-of? @type.builtin
    "bool" "byte" "b8" "b16" "b32" "b64"
    "int" "i8" "i16" "i32" "i64" "i128"
    "uint" "u8" "u16" "u32" "u64" "u128" "uintptr"
    "i16le" "i32le" "i64le" "i128le" "u16le" "u32le" "u64le" "u128le"
    "i16be" "i32be" "i64be" "i128be" "u16be" "u32be" "u64be" "u128be"
    "float" "double" "f16" "f32" "f64" "f16le" "f32le" "f64le" "f16be" "f32be" "f64be"
    "complex32" "complex64" "complex128" "complex_float" "complex_double"
    "quaternion64" "quaternion128" "quaternion256"
    "rune" "string" "cstring" "rawptr" "typeid" "any"))

"..." @type.builtin

(struct_declaration (identifier) @type "::")

(enum_declaration . (attributes)? . name: (identifier) @type)

(union_declaration (identifier) @type "::")

(bit_field_declaration (identifier) @type "::")

(const_declaration (identifier) @type "::" [(array_type) (distinct_type) (bit_set_type) (pointer_type)])

(struct . (identifier) @type)

(struct . (member_expression (identifier) @type .))

(struct . (call_expression function: (identifier) @type))

(struct . (call_expression function: (member_expression (identifier) @type .)))

(field_type . (identifier) @module "." (identifier) @type)

(bit_set_type (identifier) @type ";")

(procedure_type (parameters (parameter (identifier) @type)))

(polymorphic_parameters (identifier) @type)

((identifier) @type
  (#lua-match? @type "^[_A-Z][_a-zA-Z0-9]*$")
  ; Below is an escape hatch, to not match _ on the default behaviour
  (#not-eq? @type "_")
  ; Below member_expression was added to prevent package.CapitalizedFunction from being considered a @type
  ; Also enum_member was added, to prevent it from being considered a @type, it will instead be @constant
  ; Also const_declaration was added, for similar reasons
  ; Also added overloaded_procedure_declaration...
  (#not-has-parent? @type parameter procedure_declaration call_expression member_expression enum_member const_declaration overloaded_procedure_declaration))

; Fields

; Below is the original line, which was changed so that call_expressions for `package.proc_call()` would not be counted as @variable.member
;(member_expression "." (identifier) @variable.member)
((member_expression
  "."
  (identifier) @variable.member) @_m
  (#not-has-parent? @_m call_expression))

(struct_member (identifier) @variable.member)

(struct_field (identifier) @variable.member "="?)

(field (identifier) @variable.member)

; Constants

((identifier) @constant
  (#lua-match? @constant "^_*[A-Z][A-Z0-9_]*$")
  ; Below I added overloaded_procedure_declaration and member_expression
  (#not-has-parent? @constant type parameter overloaded_procedure_declaration member_expression))

(member_expression . "." (identifier) @constant)

; @local: Below I added new member_expression and call_expression rules for constants
((member_expression
  (identifier)
  "."
  (identifier) @constant) @_m
  (#lua-match? @constant "^_*[A-Z][A-Z0-9_]*$")
  (#not-has-parent? @_m call_expression))

(call_expression
  argument: (member_expression
    (identifier)
    "."
    (identifier) @constant)
  (#lua-match? @constant "^_*[A-Z][A-Z0-9_]*$"))

; Match individual members rather than scanning the entire enum body.
(enum_member (identifier) @constant)

; Macros

((call_expression function: (identifier) @function.macro)
  (#lua-match? @function.macro "^_*[A-Z][A-Z0-9_]*$"))

; Attributes

(attribute (identifier) @attribute "="?)

; Labels

(label_statement (identifier) @label ":")

; Literals

(number) @number

(float) @number.float

(string) @string

(character) @character

(escape_sequence) @string.escape

(boolean) @boolean

[
  (uninitialized)
  (nil)
] @constant.builtin

((identifier) @variable.builtin
  (#any-of? @variable.builtin "context" "self"))

; Operators

[
  ":="
  "="
  "+"
  "-"
  "*"
  "**"
  "/"
  "%"
  "%%"
  ">"
  ">="
  "<"
  "<="
  "=="
  "!="
  "~="
  "|"
  "~"
  "&"
  "&~"
  "<<"
  ">>"
  "||"
  "&&"
  "!"
  "^"
  ".."
  "+="
  "-="
  "*="
  "/="
  "%="
  "&="
  "|="
  "^="
  "<<="
  ">>="
  "||="
  "&&="
  "&~="
  "..="
  "..<"
  "?"
] @operator

[
  "or_else"
  "in"
  "not_in"
] @keyword.operator

; Punctuation

[ "{" "}" ] @punctuation.bracket

[ "(" ")" ] @punctuation.bracket

[ "[" "]" ] @punctuation.bracket

[
  "::"
  "->"
  "."
  ","
  ":"
  ";"
] @punctuation.delimiter


[
  "@"
  "$"
] @punctuation.special

; Comments

[
  (comment)
  (block_comment)
] @comment @spell

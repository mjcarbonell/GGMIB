module ModernJava

// Java15 plus the post-Java-8 constructs that ReducedJavaGrammar can generate, so the mutators and Evaluate
// can still parse the generated files. Written to be unambiguous for what the generator emits:
//  - "var x = e;" already parses in Java15, as a local variable of class type "var" (so Type2Mutator must not
//    rename it, see contextualKeywords there).
//  - "yield e;" is yieldStm, except "yield x;" with a plain name, which Java15 parses as a declaration
//    "yield x;" (localVarDecStm is @prefer). Both unparse to the same text; Type2Mutator skips "yield".
extend lang::java::\syntax::Java15;

// Java 14: switch expressions and arrow-labelled switch statements
syntax Expr =
    switchExpr: "switch" "(" Expr ")" "{" SwitchRule+ "}"
;

syntax Stm =
    arrowSwitch: "switch" "(" Expr ")" "{" SwitchRule+ "}"
  | yieldStm: "yield" Expr ";"
;

syntax SwitchRule =
    arrowExpr: ArrowLabel "-\>" Expr ";"
  | arrowBlock: ArrowLabel "-\>" Block
  | arrowThrow: ArrowLabel "-\>" "throw" Expr ";"
;

syntax ArrowLabel =
    arrowCase: "case" {Expr ","}+
  | arrowDefault: "default"
;

// Java 15: text blocks. Only whitespace may follow the opening quotes on the same line.
// Keep this under Expr: adding it to StringLiteral or Literal makes Rascal 0.43.0 generate a parser that
// doesn't compile ("cannot find symbol regular_alt_...").
syntax Expr =
    textBlock: TextBlock
;

lexical TextBlock =
    "\"\"\"" [\ \t]* [\r]? [\n] TextBlockPart* "\"\"\""
;

lexical TextBlockPart =
    ![\" \\]
  | [\\] ![]
  | [\"] !>> "\"\""
;

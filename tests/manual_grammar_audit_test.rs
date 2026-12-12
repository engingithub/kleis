#![allow(warnings)]
#![allow(clippy::all, unreachable_patterns)]
#![allow(dead_code)]
#![allow(unused_variables)]
#![allow(unused_imports)]
///! Tests proving the manual grammar documentation is correct.
///!
///! These tests verify all parser behaviors documented in the grammar appendix.
///! Each section tests both forms (where applicable) to demonstrate correctness.
///!
///! History:
///!   - Initial audit discovered documentation didn't match parser
///!   - Parser was then improved to match mathematical expectations
///!   - These tests now prove the improved parser works correctly
use kleis::kleis_ast::{ImplementsDef, StructureDef, TypeExpr};
use kleis::kleis_parser::{KleisParser, parse_kleis, parse_kleis_program};

// =============================================================================
// TEST 1: Structure definitions accept `extends` and `over` in EITHER order
//
// The parser accepts both orderings for ergonomics.
// =============================================================================

#[test]
fn test_extends_before_over_parses_correctly() {
    let code = r#"
        structure VectorSpace(V) extends AbelianGroup(V) over Field(F) {
            operation scale : V
        }
    "#;

    let mut parser = KleisParser::new(code);
    let result = parser.parse_structure();

    assert!(
        result.is_ok(),
        "extends before over must parse. Got: {:?}",
        result.err()
    );

    let structure = result.unwrap();
    assert_eq!(structure.name, "VectorSpace");
    assert!(
        structure.extends_clause.is_some(),
        "extends clause must be present"
    );
    assert!(
        structure.over_clause.is_some(),
        "over clause must be present"
    );

    match &structure.extends_clause {
        Some(TypeExpr::Parametric(name, args)) => {
            assert_eq!(name, "AbelianGroup");
            assert_eq!(args.len(), 1);
        }
        other => panic!("Expected Parametric extends clause, got: {:?}", other),
    }

    match &structure.over_clause {
        Some(TypeExpr::Parametric(name, args)) => {
            assert_eq!(name, "Field");
            assert_eq!(args.len(), 1);
        }
        other => panic!("Expected Parametric over clause, got: {:?}", other),
    }
}

#[test]
fn test_over_before_extends_also_parses() {
    let code = r#"
        structure VectorSpace(V) over Field(F) extends AbelianGroup(V) {
            operation scale : V
        }
    "#;

    let mut parser = KleisParser::new(code);
    let result = parser.parse_structure();

    assert!(
        result.is_ok(),
        "over before extends must ALSO parse (either order accepted). Got: {:?}",
        result.err()
    );

    let structure = result.unwrap();
    assert_eq!(structure.name, "VectorSpace");
    assert!(
        structure.extends_clause.is_some(),
        "extends clause must be present regardless of order"
    );
    assert!(
        structure.over_clause.is_some(),
        "over clause must be present regardless of order"
    );

    match &structure.extends_clause {
        Some(TypeExpr::Parametric(name, _)) => assert_eq!(name, "AbelianGroup"),
        other => panic!("Expected AbelianGroup, got: {:?}", other),
    }
    match &structure.over_clause {
        Some(TypeExpr::Parametric(name, _)) => assert_eq!(name, "Field"),
        other => panic!("Expected Field, got: {:?}", other),
    }
}

#[test]
fn test_extends_only_without_over() {
    let code = r#"
        structure Monoid(M) extends Semigroup(M) {
            operation e : M
        }
    "#;

    let mut parser = KleisParser::new(code);
    let result = parser.parse_structure();
    assert!(result.is_ok());

    let structure = result.unwrap();
    assert!(structure.extends_clause.is_some());
    assert!(structure.over_clause.is_none());
}

#[test]
fn test_over_only_without_extends() {
    let code = r#"
        structure VectorSpace(V) over Field(F) {
            operation scale : V
        }
    "#;

    let mut parser = KleisParser::new(code);
    let result = parser.parse_structure();
    assert!(result.is_ok());

    let structure = result.unwrap();
    assert!(structure.extends_clause.is_none());
    assert!(structure.over_clause.is_some());
}

// =============================================================================
// TEST 2: Both `ᵀ` (Unicode) and `^T` (ASCII) produce transpose
//
// Unicode ᵀ is a postfix operator (handled in parse_primary_with_postfix).
// ASCII ^T is a special case in parse_factor (when T is not part of longer ident).
// =============================================================================

#[test]
fn test_unicode_transpose_is_postfix_operator() {
    let result = parse_kleis("Aᵀ").unwrap();

    match result {
        kleis::ast::Expression::Operation { name, args, .. } => {
            assert_eq!(
                name, "transpose",
                "Unicode ᵀ must produce transpose operation"
            );
            assert_eq!(args.len(), 1);
            match &args[0] {
                kleis::ast::Expression::Object(n) => assert_eq!(n, "A"),
                other => panic!("Expected Object(A), got: {:?}", other),
            }
        }
        other => panic!("Expected transpose Operation, got: {:?}", other),
    }
}

#[test]
fn test_caret_t_is_also_transpose() {
    let result = parse_kleis("B^T").unwrap();

    match result {
        kleis::ast::Expression::Operation { name, args, .. } => {
            assert_eq!(
                name, "transpose",
                "^T must parse as transpose (ASCII equivalent of ᵀ)"
            );
            assert_eq!(args.len(), 1);
            match &args[0] {
                kleis::ast::Expression::Object(n) => assert_eq!(n, "B"),
                other => panic!("Expected Object(B), got: {:?}", other),
            }
        }
        other => panic!("Expected transpose Operation, got: {:?}", other),
    }
}

#[test]
fn test_caret_longer_ident_is_still_power() {
    // ^Tensor should be power(X, Tensor), not transpose — T is part of longer word
    let result = parse_kleis("X^Tensor").unwrap();

    match result {
        kleis::ast::Expression::Operation { name, args, .. } => {
            assert_eq!(
                name, "power",
                "^Tensor (longer identifier) must parse as power, not transpose"
            );
            assert_eq!(args.len(), 2);
        }
        other => panic!("Expected power Operation, got: {:?}", other),
    }
}

#[test]
fn test_caret_number_is_power() {
    let result = parse_kleis("x^2").unwrap();

    match result {
        kleis::ast::Expression::Operation { name, args, .. } => {
            assert_eq!(name, "power", "^2 must be power");
            assert_eq!(args.len(), 2);
        }
        other => panic!("Expected power Operation, got: {:?}", other),
    }
}

#[test]
fn test_caret_dagger_is_adjoint() {
    let result = parse_kleis("A^†").unwrap();

    match result {
        kleis::ast::Expression::Operation { name, args, .. } => {
            assert_eq!(name, "dagger", "^† must produce dagger (adjoint) operation");
            assert_eq!(args.len(), 1);
        }
        other => panic!("Expected dagger Operation, got: {:?}", other),
    }
}

// =============================================================================
// TEST 3: Set literal syntax with braces: {a, b, c}
//
// Braces now parse as set literals in expression context.
// This enables D(f, {x, n}) to parse (as D applied to f and set(x, n)).
// =============================================================================

#[test]
fn test_braces_parse_as_set_literal() {
    let result = parse_kleis("{x, n}");

    assert!(
        result.is_ok(),
        "Braces must parse as a set literal. Got: {:?}",
        result.err()
    );

    match result.unwrap() {
        kleis::ast::Expression::Operation { name, args, .. } => {
            assert_eq!(name, "set", "Braces must produce a set() operation");
            assert_eq!(args.len(), 2);
        }
        other => panic!("Expected set Operation, got: {:?}", other),
    }
}

#[test]
fn test_d_with_braces_now_parses() {
    let result = parse_kleis("D(f, {x, n})");

    assert!(
        result.is_ok(),
        "D(f, {{x, n}}) must now parse (set literal in argument). Got: {:?}",
        result.err()
    );
}

#[test]
fn test_empty_set_literal() {
    let result = parse_kleis("{}").unwrap();

    match result {
        kleis::ast::Expression::Operation { name, args, .. } => {
            assert_eq!(name, "set");
            assert_eq!(args.len(), 0, "Empty braces must produce empty set");
        }
        other => panic!("Expected empty set Operation, got: {:?}", other),
    }
}

#[test]
fn test_set_literal_with_expressions() {
    let result = parse_kleis("{1, 2, 3}").unwrap();

    match result {
        kleis::ast::Expression::Operation { name, args, .. } => {
            assert_eq!(name, "set");
            assert_eq!(args.len(), 3);
        }
        other => panic!("Expected set with 3 elements, got: {:?}", other),
    }
}

#[test]
fn test_match_still_works_with_set_literals() {
    // match keyword takes priority — braces after match are still match body
    let result = parse_kleis("match x { True => 1 | False => 0 }");
    assert!(
        result.is_ok(),
        "match expression must still work. Got: {:?}",
        result.err()
    );
}

// =============================================================================
// TEST 4: `->` works as implication in expressions (parallel with type arrows)
//
// Both Unicode (→, ⇒, ⟹) and ASCII (->) produce 'implies' in expressions.
// =============================================================================

#[test]
fn test_unicode_arrow_works_as_implication_in_expressions() {
    let result = parse_kleis("P → Q");

    assert!(
        result.is_ok(),
        "Unicode → must work as implication in expressions. Got: {:?}",
        result.err()
    );

    match result.unwrap() {
        kleis::ast::Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies", "→ must produce 'implies' operation");
            assert_eq!(args.len(), 2);
        }
        other => panic!("Expected implies Operation, got: {:?}", other),
    }
}

#[test]
fn test_ascii_arrow_works_as_implication_in_expressions() {
    let result = parse_kleis("P -> Q");

    assert!(
        result.is_ok(),
        "ASCII -> must work as implication in expressions. Got: {:?}",
        result.err()
    );

    match result.unwrap() {
        kleis::ast::Expression::Operation { name, args, .. } => {
            assert_eq!(
                name, "implies",
                "ASCII -> must produce 'implies' operation (parallel with Unicode →)"
            );
            assert_eq!(args.len(), 2);
        }
        other => panic!("Expected implies Operation, got: {:?}", other),
    }
}

#[test]
fn test_ascii_arrow_works_in_type_annotations() {
    let code = "define f(x: ℝ) : ℝ -> ℝ = x";
    let result = parse_kleis_program(code);

    assert!(
        result.is_ok(),
        "ASCII -> must work in type annotations. Got: {:?}",
        result.err()
    );
}

#[test]
fn test_double_arrow_implies() {
    let result = parse_kleis("P ⇒ Q").unwrap();

    match result {
        kleis::ast::Expression::Operation { name, .. } => {
            assert_eq!(name, "implies", "⇒ must produce implies");
        }
        other => panic!("Expected implies, got: {:?}", other),
    }
}

// =============================================================================
// TEST 5: `Int` and `Natural` are valid type aliases (alongside `Integer`/`Nat`)
//
// The parser accepts both forms for ergonomics.
// =============================================================================

#[test]
fn test_int_is_valid_type_name() {
    let code = "define x : Int = 5";
    let result = parse_kleis_program(code);

    assert!(
        result.is_ok(),
        "Int must be a valid type name. Got: {:?}",
        result.err()
    );
}

#[test]
fn test_integer_is_valid_type_name() {
    let code = "define x : Integer = 5";
    let result = parse_kleis_program(code);

    assert!(
        result.is_ok(),
        "Integer must be a valid type name. Got: {:?}",
        result.err()
    );
}

#[test]
fn test_nat_is_valid_type_name() {
    let code = "define x : Nat = 5";
    let result = parse_kleis_program(code);

    assert!(
        result.is_ok(),
        "Nat must be a valid type name. Got: {:?}",
        result.err()
    );
}

#[test]
fn test_natural_is_valid_type_name() {
    let code = "define x : Natural = 5";
    let result = parse_kleis_program(code);

    assert!(
        result.is_ok(),
        "Natural must be a valid type name. Got: {:?}",
        result.err()
    );
}

#[test]
fn test_unicode_integer_symbol_is_valid() {
    let code = "define x : ℤ = 5";
    let result = parse_kleis_program(code);

    assert!(
        result.is_ok(),
        "ℤ must be a valid type name. Got: {:?}",
        result.err()
    );
}

#[test]
fn test_unicode_natural_symbol_is_valid() {
    let code = "define x : ℕ = 5";
    let result = parse_kleis_program(code);

    assert!(
        result.is_ok(),
        "ℕ must be a valid type name. Got: {:?}",
        result.err()
    );
}

// =============================================================================
// TEST 6: `implements` supports `where` clause
// =============================================================================

#[test]
fn test_implements_with_where_clause_parses() {
    let code = r#"
        implements Ring(T) where Ord(T) {
            operation (+)(a, b) = a
            operation (*)(a, b) = b
        }
    "#;

    let mut parser = KleisParser::new(code);
    let result = parser.parse_implements();

    assert!(
        result.is_ok(),
        "implements with where clause must parse. Got: {:?}",
        result.err()
    );

    let impl_def = result.unwrap();
    assert_eq!(impl_def.structure_name, "Ring");
    assert!(
        impl_def.where_clause.is_some(),
        "where clause must be captured in the AST"
    );

    let constraints = impl_def.where_clause.unwrap();
    assert_eq!(constraints.len(), 1);
    assert_eq!(constraints[0].structure_name, "Ord");
}

#[test]
fn test_implements_without_where_clause_still_works() {
    let code = r#"
        implements Numeric(ℝ) {
            operation abs(x) = x
        }
    "#;

    let mut parser = KleisParser::new(code);
    let result = parser.parse_implements();

    assert!(
        result.is_ok(),
        "implements without where clause must still parse. Got: {:?}",
        result.err()
    );

    let impl_def = result.unwrap();
    assert!(
        impl_def.where_clause.is_none(),
        "where clause must be None when not specified"
    );
}

// =============================================================================
// TEST 7: Set operators work as BOTH infix (∈, ⊂, ⊆) AND function calls
//
// Unicode symbols are infix at comparison precedence.
// Function call form (in_set, subset) also works.
// =============================================================================

#[test]
fn test_in_set_function_call_parses() {
    let result = parse_kleis("in_set(x, S)");

    assert!(
        result.is_ok(),
        "in_set(x, S) must parse as a function call. Got: {:?}",
        result.err()
    );

    match result.unwrap() {
        kleis::ast::Expression::Operation { name, args, .. } => {
            assert_eq!(name, "in_set");
            assert_eq!(args.len(), 2);
        }
        other => panic!("Expected in_set Operation, got: {:?}", other),
    }
}

#[test]
fn test_element_of_infix_operator() {
    let result = parse_kleis("x ∈ S");

    assert!(
        result.is_ok(),
        "x ∈ S must parse as infix in_set. Got: {:?}",
        result.err()
    );

    match result.unwrap() {
        kleis::ast::Expression::Operation { name, args, .. } => {
            assert_eq!(
                name, "in_set",
                "∈ infix must produce in_set operation (same as function call form)"
            );
            assert_eq!(args.len(), 2);
            match &args[0] {
                kleis::ast::Expression::Object(n) => assert_eq!(n, "x"),
                other => panic!("Expected Object(x), got: {:?}", other),
            }
            match &args[1] {
                kleis::ast::Expression::Object(n) => assert_eq!(n, "S"),
                other => panic!("Expected Object(S), got: {:?}", other),
            }
        }
        other => panic!("Expected in_set Operation, got: {:?}", other),
    }
}

#[test]
fn test_not_element_of_infix() {
    let result = parse_kleis("x ∉ S");

    assert!(
        result.is_ok(),
        "x ∉ S must parse as infix not_in_set. Got: {:?}",
        result.err()
    );

    match result.unwrap() {
        kleis::ast::Expression::Operation { name, args, .. } => {
            assert_eq!(name, "not_in_set");
            assert_eq!(args.len(), 2);
        }
        other => panic!("Expected not_in_set Operation, got: {:?}", other),
    }
}

#[test]
fn test_subset_infix_operator() {
    let result = parse_kleis("A ⊆ B");

    assert!(
        result.is_ok(),
        "A ⊆ B must parse as infix subset. Got: {:?}",
        result.err()
    );

    match result.unwrap() {
        kleis::ast::Expression::Operation { name, args, .. } => {
            assert_eq!(name, "subset");
            assert_eq!(args.len(), 2);
        }
        other => panic!("Expected subset Operation, got: {:?}", other),
    }
}

#[test]
fn test_proper_subset_infix_operator() {
    let result = parse_kleis("A ⊂ B");

    assert!(
        result.is_ok(),
        "A ⊂ B must parse as infix proper_subset. Got: {:?}",
        result.err()
    );

    match result.unwrap() {
        kleis::ast::Expression::Operation { name, args, .. } => {
            assert_eq!(name, "proper_subset");
            assert_eq!(args.len(), 2);
        }
        other => panic!("Expected proper_subset Operation, got: {:?}", other),
    }
}

#[test]
fn test_superset_infix_operator() {
    let result = parse_kleis("A ⊇ B");

    assert!(
        result.is_ok(),
        "A ⊇ B must parse as infix superset. Got: {:?}",
        result.err()
    );

    match result.unwrap() {
        kleis::ast::Expression::Operation { name, args, .. } => {
            assert_eq!(name, "superset");
            assert_eq!(args.len(), 2);
        }
        other => panic!("Expected superset Operation, got: {:?}", other),
    }
}

#[test]
fn test_subset_function_call_parses() {
    let result = parse_kleis("subset(A, B)");

    assert!(
        result.is_ok(),
        "subset(A, B) must parse as a function call. Got: {:?}",
        result.err()
    );
}

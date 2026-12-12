//! Integration tests for bit-vector support in Kleis
//!
//! Tests parsing, type inference, and Z3 BitVec operations
//! Based on Bourbaki-style formalization: BitVec(n) as x : [0,n-1] → {0,1}

use kleis::kleis_parser::{KleisParser, parse_kleis_program};
use kleis::type_context::TypeContextBuilder;
use kleis::type_inference::{Type, TypeInference};

/// Helper to check if a program parses successfully
fn parses_ok(source: &str) -> bool {
    parse_kleis_program(source).is_ok()
}

/// Helper to get parse error message (for debugging)
#[allow(dead_code)]
fn parse_error(source: &str) -> String {
    match parse_kleis_program(source) {
        Ok(_) => "No error".to_string(),
        Err(e) => e.message,
    }
}

/// Helper: parse and infer type of an expression
fn infer_type(input: &str) -> Type {
    let mut parser = KleisParser::new(input);
    let expr = parser.parse().unwrap();
    let type_context_builder = TypeContextBuilder::new();
    let mut inference = TypeInference::new();
    inference.infer(&expr, Some(&type_context_builder)).unwrap()
}

// ============================================
// PARSING TESTS
// ============================================

#[test]
fn test_parse_bitvector_stdlib() {
    let stdlib = include_str!("../stdlib/bitvector.kleis");
    assert!(
        parses_ok(stdlib),
        "Failed to parse stdlib/bitvector.kleis: {}",
        parse_error(stdlib)
    );
}

#[test]
fn test_parse_bitvector_xor_axioms() {
    let input = r#"
        structure XorAxioms {
            axiom xor_commutative : ∀(n : ℕ)(x y : BitVec(n)).
                bvxor(x, y) = bvxor(y, x)
            
            axiom xor_inverse : ∀(n : ℕ)(x : BitVec(n)).
                bvxor(x, x) = bvzero(n)
        }
    "#;
    assert!(parses_ok(input), "Failed to parse: {}", parse_error(input));
}

#[test]
fn test_parse_bitvector_boolean_algebra() {
    let input = r#"
        structure BooleanAlgebraAxioms {
            axiom demorgan_and : ∀(n : ℕ)(x y : BitVec(n)).
                bvnot(bvand(x, y)) = bvor(bvnot(x), bvnot(y))
            
            axiom demorgan_or : ∀(n : ℕ)(x y : BitVec(n)).
                bvnot(bvor(x, y)) = bvand(bvnot(x), bvnot(y))
        }
    "#;
    assert!(parses_ok(input), "Failed to parse: {}", parse_error(input));
}

#[test]
fn test_parse_bitvector_arithmetic() {
    let input = r#"
        structure ArithmeticAxioms {
            axiom add_commutative : ∀(n : ℕ)(x y : BitVec(n)).
                bvadd(x, y) = bvadd(y, x)
            
            axiom neg_inverse : ∀(n : ℕ)(x : BitVec(n)).
                bvadd(x, bvneg(x)) = bvzero(n)
        }
    "#;
    assert!(parses_ok(input), "Failed to parse: {}", parse_error(input));
}

#[test]
fn test_parse_bitvector_order() {
    let input = r#"
        structure OrderAxioms {
            axiom ult_irreflexive : ∀(n : ℕ)(x : BitVec(n)).
                ¬bvult(x, x)
            
            axiom ult_transitive : ∀(n : ℕ)(x y z : BitVec(n)).
                bvult(x, y) ∧ bvult(y, z) → bvult(x, z)
        }
    "#;
    assert!(parses_ok(input), "Failed to parse: {}", parse_error(input));
}

#[test]
fn test_parse_bitvector_shift() {
    let input = r#"
        structure ShiftAxioms {
            axiom shl_zero : ∀(n : ℕ)(x : BitVec(n)).
                bvshl(x, bvzero(n)) = x
            
            axiom lshr_zero : ∀(n : ℕ)(x : BitVec(n)).
                bvlshr(x, bvzero(n)) = x
        }
    "#;
    assert!(parses_ok(input), "Failed to parse: {}", parse_error(input));
}

// ============================================
// TYPE INFERENCE TESTS
// ============================================

#[test]
fn test_type_bvand() {
    let ty = infer_type("bvand(x, y)");
    assert!(
        matches!(&ty, Type::Data { constructor, .. } if constructor == "BitVec"),
        "Expected bvand to return BitVec, got {:?}",
        ty
    );
}

#[test]
fn test_type_bvor() {
    let ty = infer_type("bvor(x, y)");
    assert!(
        matches!(&ty, Type::Data { constructor, .. } if constructor == "BitVec"),
        "Expected bvor to return BitVec, got {:?}",
        ty
    );
}

#[test]
fn test_type_bvxor() {
    let ty = infer_type("bvxor(x, y)");
    assert!(
        matches!(&ty, Type::Data { constructor, .. } if constructor == "BitVec"),
        "Expected bvxor to return BitVec, got {:?}",
        ty
    );
}

#[test]
fn test_type_bvnot() {
    let ty = infer_type("bvnot(x)");
    assert!(
        matches!(&ty, Type::Data { constructor, .. } if constructor == "BitVec"),
        "Expected bvnot to return BitVec, got {:?}",
        ty
    );
}

#[test]
fn test_type_bvadd() {
    let ty = infer_type("bvadd(x, y)");
    assert!(
        matches!(&ty, Type::Data { constructor, .. } if constructor == "BitVec"),
        "Expected bvadd to return BitVec, got {:?}",
        ty
    );
}

#[test]
fn test_type_bvsub() {
    let ty = infer_type("bvsub(x, y)");
    assert!(
        matches!(&ty, Type::Data { constructor, .. } if constructor == "BitVec"),
        "Expected bvsub to return BitVec, got {:?}",
        ty
    );
}

#[test]
fn test_type_bvmul() {
    let ty = infer_type("bvmul(x, y)");
    assert!(
        matches!(&ty, Type::Data { constructor, .. } if constructor == "BitVec"),
        "Expected bvmul to return BitVec, got {:?}",
        ty
    );
}

#[test]
fn test_type_bvneg() {
    let ty = infer_type("bvneg(x)");
    assert!(
        matches!(&ty, Type::Data { constructor, .. } if constructor == "BitVec"),
        "Expected bvneg to return BitVec, got {:?}",
        ty
    );
}

#[test]
fn test_type_bvshl() {
    let ty = infer_type("bvshl(x, y)");
    assert!(
        matches!(&ty, Type::Data { constructor, .. } if constructor == "BitVec"),
        "Expected bvshl to return BitVec, got {:?}",
        ty
    );
}

#[test]
fn test_type_bvlshr() {
    let ty = infer_type("bvlshr(x, y)");
    assert!(
        matches!(&ty, Type::Data { constructor, .. } if constructor == "BitVec"),
        "Expected bvlshr to return BitVec, got {:?}",
        ty
    );
}

#[test]
fn test_type_bvashr() {
    let ty = infer_type("bvashr(x, y)");
    assert!(
        matches!(&ty, Type::Data { constructor, .. } if constructor == "BitVec"),
        "Expected bvashr to return BitVec, got {:?}",
        ty
    );
}

#[test]
fn test_type_bvult() {
    let ty = infer_type("bvult(x, y)");
    assert!(
        matches!(&ty, Type::Bool),
        "Expected bvult to return Bool, got {:?}",
        ty
    );
}

#[test]
fn test_type_bvule() {
    let ty = infer_type("bvule(x, y)");
    assert!(
        matches!(&ty, Type::Bool),
        "Expected bvule to return Bool, got {:?}",
        ty
    );
}

#[test]
fn test_type_bvslt() {
    let ty = infer_type("bvslt(x, y)");
    assert!(
        matches!(&ty, Type::Bool),
        "Expected bvslt to return Bool, got {:?}",
        ty
    );
}

#[test]
fn test_type_bvsle() {
    let ty = infer_type("bvsle(x, y)");
    assert!(
        matches!(&ty, Type::Bool),
        "Expected bvsle to return Bool, got {:?}",
        ty
    );
}

#[test]
fn test_type_bvzero() {
    let ty = infer_type("bvzero(8)");
    assert!(
        matches!(&ty, Type::Data { constructor, .. } if constructor == "BitVec"),
        "Expected bvzero to return BitVec, got {:?}",
        ty
    );
}

#[test]
fn test_type_bvones() {
    let ty = infer_type("bvones(8)");
    assert!(
        matches!(&ty, Type::Data { constructor, .. } if constructor == "BitVec"),
        "Expected bvones to return BitVec, got {:?}",
        ty
    );
}

// ============================================
// BOURBAKI STRUCTURE TESTS
// ============================================

#[test]
fn test_parse_vector_space_structure() {
    // BitVec(n) as a vector space over 𝔽₂
    let input = r#"
        structure VectorSpaceF2 {
            // XOR is the addition operation
            axiom add_commutative : ∀(n : ℕ)(x y : BitVec(n)).
                bvxor(x, y) = bvxor(y, x)
            
            axiom add_associative : ∀(n : ℕ)(x y z : BitVec(n)).
                bvxor(bvxor(x, y), z) = bvxor(x, bvxor(y, z))
            
            axiom add_identity : ∀(n : ℕ)(x : BitVec(n)).
                bvxor(x, bvzero(n)) = x
            
            // Every element is its own additive inverse
            axiom add_inverse : ∀(n : ℕ)(x : BitVec(n)).
                bvxor(x, x) = bvzero(n)
        }
    "#;
    assert!(
        parses_ok(input),
        "Failed to parse vector space axioms: {}",
        parse_error(input)
    );
}

#[test]
fn test_parse_boolean_algebra_structure() {
    // BitVec(n) as a Boolean algebra
    let input = r#"
        structure BooleanAlgebra {
            // Complement laws
            axiom complement_and : ∀(n : ℕ)(x : BitVec(n)).
                bvand(x, bvnot(x)) = bvzero(n)
            
            axiom complement_or : ∀(n : ℕ)(x : BitVec(n)).
                bvor(x, bvnot(x)) = bvones(n)
            
            // Distributive law
            axiom distribute : ∀(n : ℕ)(x y z : BitVec(n)).
                bvand(x, bvor(y, z)) = bvor(bvand(x, y), bvand(x, z))
        }
    "#;
    assert!(
        parses_ok(input),
        "Failed to parse Boolean algebra axioms: {}",
        parse_error(input)
    );
}

#[test]
fn test_parse_ordered_set_structure() {
    // BitVec(n) as a totally ordered set
    let input = r#"
        structure TotalOrder {
            axiom trichotomy : ∀(n : ℕ)(x y : BitVec(n)).
                bvult(x, y) ∨ x = y ∨ bvult(y, x)
            
            axiom transitivity : ∀(n : ℕ)(x y z : BitVec(n)).
                bvult(x, y) ∧ bvult(y, z) → bvult(x, z)
            
            axiom antisymmetry : ∀(n : ℕ)(x y : BitVec(n)).
                bvule(x, y) ∧ bvule(y, x) → x = y
        }
    "#;
    assert!(
        parses_ok(input),
        "Failed to parse total order axioms: {}",
        parse_error(input)
    );
}

// ============================================
// Z3 BACKEND TESTS - BV Sort Support & Operations
// ============================================

#[cfg(feature = "axiom-verification")]
mod z3_bv_tests {
    use kleis::ast::{Expression, QuantifiedVar, QuantifierKind};
    use kleis::solvers::SolverBackend;
    use kleis::solvers::backend::SatisfiabilityResult;
    use kleis::solvers::z3::backend::Z3Backend;
    use kleis::structure_registry::StructureRegistry;

    fn exists_bv(name: &str, width: &str, body: Expression) -> Expression {
        Expression::Quantifier {
            quantifier: QuantifierKind::Exists,
            variables: vec![QuantifiedVar {
                name: name.to_string(),
                type_annotation: Some(width.to_string()),
            }],
            body: Box::new(body),
            where_clause: None,
        }
    }

    fn forall_bv(name: &str, width: &str, body: Expression) -> Expression {
        Expression::Quantifier {
            quantifier: QuantifierKind::ForAll,
            variables: vec![QuantifiedVar {
                name: name.to_string(),
                type_annotation: Some(width.to_string()),
            }],
            body: Box::new(body),
            where_clause: None,
        }
    }

    fn op(name: &str, args: Vec<Expression>) -> Expression {
        Expression::Operation {
            name: name.to_string(),
            args,
            span: None,
        }
    }

    fn int_const(val: &str) -> Expression {
        Expression::Const(val.to_string())
    }

    fn obj(name: &str) -> Expression {
        Expression::Object(name.to_string())
    }

    /// Test: BV4 sort is recognized (quantified variable with BitVec4 type)
    #[test]
    fn test_bv4_sort_exists_sat() {
        let registry = StructureRegistry::new();
        let mut backend = Z3Backend::new(&registry).unwrap();
        // ∃(x : BitVec4). x = x  — trivially satisfiable
        let expr = exists_bv("x", "BitVec4", op("equals", vec![obj("x"), obj("x")]));
        let result = backend.check_satisfiability(&expr);
        assert!(
            result.is_ok(),
            "BV4 check_satisfiability failed: {:?}",
            result
        );
        let sat = result.unwrap();
        assert!(
            matches!(sat, SatisfiabilityResult::Satisfiable { .. }),
            "Expected Sat for ∃(x:BV4). x=x, got {:?}",
            sat
        );
    }

    /// Test: bvconst creates a BV literal that can be compared
    #[test]
    fn test_bvconst_creates_literal() {
        let registry = StructureRegistry::new();
        let mut backend = Z3Backend::new(&registry).unwrap();
        // ∃(x : BitVec8). x = bvconst(42, 8)
        let expr = exists_bv(
            "x",
            "BitVec8",
            op(
                "equals",
                vec![
                    obj("x"),
                    op("bvconst", vec![int_const("42"), int_const("8")]),
                ],
            ),
        );
        let result = backend.check_satisfiability(&expr);
        assert!(
            result.is_ok(),
            "bvconst satisfiability failed: {:?}",
            result
        );
        let sat = result.unwrap();
        assert!(
            matches!(sat, SatisfiabilityResult::Satisfiable { .. }),
            "Expected Sat, got {:?}",
            sat
        );
    }

    /// Test: Int-to-BV coercion in bvult (comparing BV var to integer literal)
    #[test]
    fn test_int_to_bv_coercion_bvult() {
        let registry = StructureRegistry::new();
        let mut backend = Z3Backend::new(&registry).unwrap();
        // ∃(x : BitVec4). bvult(x, 8)  — 8 is an Int literal, should be coerced to BV4
        let expr = exists_bv("x", "BitVec4", op("bvult", vec![obj("x"), int_const("8")]));
        let result = backend.check_satisfiability(&expr);
        assert!(result.is_ok(), "coercion bvult failed: {:?}", result);
        let sat = result.unwrap();
        assert!(
            matches!(sat, SatisfiabilityResult::Satisfiable { .. }),
            "Expected Sat for ∃(x:BV4). bvult(x,8), got {:?}",
            sat
        );
    }

    /// Test: Int-to-BV coercion in bvadd
    #[test]
    fn test_int_to_bv_coercion_bvadd() {
        let registry = StructureRegistry::new();
        let mut backend = Z3Backend::new(&registry).unwrap();
        // ∃(x : BitVec8). bvadd(x, 1) = bvconst(5, 8) → x should be 4
        let expr = exists_bv(
            "x",
            "BitVec8",
            op(
                "equals",
                vec![
                    op("bvadd", vec![obj("x"), int_const("1")]),
                    op("bvconst", vec![int_const("5"), int_const("8")]),
                ],
            ),
        );
        let result = backend.check_satisfiability(&expr);
        assert!(result.is_ok(), "coercion bvadd failed: {:?}", result);
        let sat = result.unwrap();
        assert!(
            matches!(sat, SatisfiabilityResult::Satisfiable { .. }),
            "Expected Sat, got {:?}",
            sat
        );
    }

    /// Test: Simple ∃∀ over BV4 is DECIDABLE (unlike integers)
    #[test]
    fn test_bv4_forall_exists_decidable() {
        let registry = StructureRegistry::new();
        let mut backend = Z3Backend::new(&registry).unwrap();
        // ∃(x : BitVec4). ∀(y : BitVec4). bvule(x, y)
        // This asks: "is there a smallest BV4?" — yes, 0.
        let expr = exists_bv(
            "x",
            "BitVec4",
            forall_bv("y", "BitVec4", op("bvule", vec![obj("x"), obj("y")])),
        );
        let result = backend.check_satisfiability(&expr);
        assert!(result.is_ok(), "∃∀ BV4 decidability failed: {:?}", result);
        let sat = result.unwrap();
        assert!(
            matches!(sat, SatisfiabilityResult::Satisfiable { .. }),
            "Expected Sat for ∃(x:BV4).∀(y:BV4).bvule(x,y), got {:?}",
            sat
        );
    }

    /// Test: ∃∀∃ over small BV is DECIDABLE — the key POC result
    #[test]
    fn test_bv4_eae_decidable() {
        let registry = StructureRegistry::new();
        let mut backend = Z3Backend::new(&registry).unwrap();
        // ∃(target : BV4). ∀(resp : BV4). ∃(counter : BV4).
        //   bvult(target, 8) ∧
        //   (bvult(resp, 8) ⟹ (counter != target ∧ counter != resp ∧ bvult(counter, 8)))
        let body = op(
            "and",
            vec![
                op("bvult", vec![obj("target"), int_const("8")]),
                op(
                    "implies",
                    vec![
                        op("bvult", vec![obj("resp"), int_const("8")]),
                        op(
                            "and",
                            vec![
                                op(
                                    "and",
                                    vec![
                                        op("not_equals", vec![obj("counter"), obj("target")]),
                                        op("not_equals", vec![obj("counter"), obj("resp")]),
                                    ],
                                ),
                                op("bvult", vec![obj("counter"), int_const("8")]),
                            ],
                        ),
                    ],
                ),
            ],
        );
        let expr = exists_bv(
            "target",
            "BitVec4",
            forall_bv("resp", "BitVec4", exists_bv("counter", "BitVec4", body)),
        );
        let result = backend.check_satisfiability(&expr);
        assert!(result.is_ok(), "∃∀∃ BV4 decidability failed: {:?}", result);
        let sat = result.unwrap();
        assert!(
            matches!(sat, SatisfiabilityResult::Satisfiable { .. }),
            "Expected Sat for ∃∀∃ BV4 formula, got {:?}",
            sat
        );
    }

    /// Test: BV5 sort works for wider quantifiers
    #[test]
    fn test_bv5_sort_quantifier() {
        let registry = StructureRegistry::new();
        let mut backend = Z3Backend::new(&registry).unwrap();
        // ∃(x : BitVec5). bvult(x, 16)  — 16 cells fit in BV5 (0..31)
        let expr = exists_bv("x", "BitVec5", op("bvult", vec![obj("x"), int_const("16")]));
        let result = backend.check_satisfiability(&expr);
        assert!(result.is_ok(), "BV5 sort check failed: {:?}", result);
        let sat = result.unwrap();
        assert!(
            matches!(sat, SatisfiabilityResult::Satisfiable { .. }),
            "Expected Sat for ∃(x:BV5).bvult(x,16), got {:?}",
            sat
        );
    }
}

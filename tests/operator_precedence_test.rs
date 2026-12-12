//! Operator Precedence Tests
//!
//! Tests that operators are parsed with correct precedence:
//!
//! Precedence (lowest to highest):
//! 1. ⟹ (implication)
//! 2. ∨ || (disjunction)
//! 3. ∧ && (conjunction)
//! 4. = < > <= >= != ≤ ≥ ≠ (comparison)
//! 5. + - (additive)
//! 6. * / (multiplicative)
//! 7. ^ (exponentiation)
//! 8. unary - ¬ (prefix operators)
//! 9. function calls, parentheses, atoms

use kleis::ast::{Expression, QuantifierKind};
use kleis::kleis_parser::KleisParser;

// =============================================================================
// ARITHMETIC PRECEDENCE TESTS
// =============================================================================

#[test]
fn test_multiplication_binds_tighter_than_addition() {
    // a + b * c should parse as a + (b * c)
    let input = "a + b * c";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing: {} -> plus(a, times(b, c))", input);

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "plus", "Top-level should be plus");
            assert_eq!(args.len(), 2);

            // Left arg should be 'a'
            match &args[0] {
                Expression::Object(name) => assert_eq!(name, "a"),
                _ => panic!("Left should be object 'a'"),
            }

            // Right arg should be times(b, c)
            match &args[1] {
                Expression::Operation { name, args, .. } => {
                    assert_eq!(name, "times");
                    assert_eq!(args.len(), 2);
                }
                _ => panic!("Right should be times(b, c)"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: * binds tighter than +");
}

#[test]
fn test_multiplication_binds_tighter_than_subtraction() {
    // a - b * c should parse as a - (b * c)
    let input = "a - b * c";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing: {} -> minus(a, times(b, c))", input);

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "minus", "Top-level should be minus");

            // Right arg should be times(b, c)
            match &args[1] {
                Expression::Operation { name, .. } => {
                    assert_eq!(name, "times");
                }
                _ => panic!("Right should be times(b, c)"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: * binds tighter than -");
}

#[test]
fn test_left_to_right_associativity_addition() {
    // a + b + c should parse as (a + b) + c
    let input = "a + b + c";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing: {} -> plus(plus(a, b), c)", input);

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "plus", "Top-level should be plus");

            // Left arg should be plus(a, b)
            match &args[0] {
                Expression::Operation { name, .. } => {
                    assert_eq!(name, "plus", "Left should be plus(a, b)");
                }
                _ => panic!("Left should be plus(a, b)"),
            }

            // Right arg should be 'c'
            match &args[1] {
                Expression::Object(name) => assert_eq!(name, "c"),
                _ => panic!("Right should be 'c'"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: + is left-associative");
}

#[test]
fn test_left_to_right_associativity_multiplication() {
    // a * b * c should parse as (a * b) * c
    let input = "a * b * c";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing: {} -> times(times(a, b), c)", input);

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "times", "Top-level should be times");

            // Left arg should be times(a, b)
            match &args[0] {
                Expression::Operation { name, .. } => {
                    assert_eq!(name, "times", "Left should be times(a, b)");
                }
                _ => panic!("Left should be times(a, b)"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: * is left-associative");
}

#[test]
fn test_division_binds_like_multiplication() {
    // a + b / c should parse as a + (b / c)
    let input = "a + b / c";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing: {} -> plus(a, divide(b, c))", input);

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "plus", "Top-level should be plus");

            // Right arg should be divide(b, c)
            match &args[1] {
                Expression::Operation { name, .. } => {
                    assert_eq!(name, "divide");
                }
                _ => panic!("Right should be divide(b, c)"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: / binds tighter than +");
}

// =============================================================================
// COMPARISON WITH ARITHMETIC TESTS
// =============================================================================

#[test]
fn test_comparison_binds_looser_than_arithmetic() {
    // a * b < c * d should parse as (a * b) < (c * d)
    let input = "a * b < c * d";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing: {} -> lt(times(a,b), times(c,d))", input);

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "less_than", "Top-level should be less_than");
            assert_eq!(args.len(), 2);

            // Left arg should be times(a, b)
            match &args[0] {
                Expression::Operation { name, .. } => {
                    assert_eq!(name, "times");
                }
                _ => panic!("Left should be times(a, b)"),
            }

            // Right arg should be times(c, d)
            match &args[1] {
                Expression::Operation { name, .. } => {
                    assert_eq!(name, "times");
                }
                _ => panic!("Right should be times(c, d)"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: < binds looser than *");
}

#[test]
fn test_geq_with_arithmetic_on_both_sides() {
    // a * 100 >= b * 80 should parse as (a * 100) >= (b * 80)
    let input = "a * 100 >= b * 80";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing: {} -> geq(times(a,100), times(b,80))", input);

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "geq", "Top-level should be geq");
            assert_eq!(args.len(), 2);

            // Both args should be times
            match &args[0] {
                Expression::Operation { name, .. } => {
                    assert_eq!(name, "times", "Left should be times");
                }
                _ => panic!("Left should be times(a, 100)"),
            }

            match &args[1] {
                Expression::Operation { name, .. } => {
                    assert_eq!(name, "times", "Right should be times");
                }
                _ => panic!("Right should be times(b, 80)"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: >= correctly parses arithmetic on both sides");
}

#[test]
fn test_leq_with_arithmetic() {
    // a + b <= c - d
    let input = "a + b <= c - d";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing: {} -> leq(plus(a,b), minus(c,d))", input);

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "leq", "Top-level should be leq");

            match &args[0] {
                Expression::Operation { name, .. } => assert_eq!(name, "plus"),
                _ => panic!("Left should be plus"),
            }

            match &args[1] {
                Expression::Operation { name, .. } => assert_eq!(name, "minus"),
                _ => panic!("Right should be minus"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: <= with arithmetic on both sides");
}

#[test]
fn test_neq_with_arithmetic() {
    // a * 2 != b / 3
    let input = "a * 2 != b / 3";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing: {} -> neq(times(a,2), divide(b,3))", input);

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "neq", "Top-level should be neq");

            match &args[0] {
                Expression::Operation { name, .. } => assert_eq!(name, "times"),
                _ => panic!("Left should be times"),
            }

            match &args[1] {
                Expression::Operation { name, .. } => assert_eq!(name, "divide"),
                _ => panic!("Right should be divide"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: != with arithmetic");
}

// =============================================================================
// LOGICAL OPERATOR PRECEDENCE
// =============================================================================

#[test]
fn test_conjunction_binds_tighter_than_disjunction() {
    // a ∨ b ∧ c should parse as a ∨ (b ∧ c)
    let input = "a ∨ b ∧ c";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing: {} -> or(a, and(b, c))", input);

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "logical_or", "Top-level should be logical_or");

            // Right arg should be logical_and(b, c)
            match &args[1] {
                Expression::Operation { name, .. } => {
                    assert_eq!(name, "logical_and");
                }
                _ => panic!("Right should be logical_and(b, c)"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: ∧ binds tighter than ∨");
}

#[test]
fn test_comparison_binds_tighter_than_conjunction() {
    // a < b ∧ c > d should parse as (a < b) ∧ (c > d)
    let input = "a < b ∧ c > d";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing: {} -> and(lt(a,b), gt(c,d))", input);

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "logical_and", "Top-level should be logical_and");

            match &args[0] {
                Expression::Operation { name, .. } => assert_eq!(name, "less_than"),
                _ => panic!("Left should be less_than"),
            }

            match &args[1] {
                Expression::Operation { name, .. } => assert_eq!(name, "greater_than"),
                _ => panic!("Right should be greater_than"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: comparison binds tighter than ∧");
}

#[test]
fn test_implication_binds_loosest() {
    // a ∧ b ⟹ c ∨ d should parse as (a ∧ b) ⟹ (c ∨ d)
    let input = "a ∧ b ⟹ c ∨ d";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing: {} -> implies(and(a,b), or(c,d))", input);

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies", "Top-level should be implies");

            match &args[0] {
                Expression::Operation { name, .. } => assert_eq!(name, "logical_and"),
                _ => panic!("Left should be logical_and"),
            }

            match &args[1] {
                Expression::Operation { name, .. } => assert_eq!(name, "logical_or"),
                _ => panic!("Right should be logical_or"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: ⟹ binds loosest");
}

#[test]
fn test_implication_right_associativity() {
    // a → b → c should parse as a → (b → c)  [RIGHT-associative]
    // NOT as (a → b) → c  [left-associative]
    //
    // Standard mathematical convention: → is right-associative.
    // This matches the grammar comment on parse_implication().
    let input = "a → b → c";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing: {} -> implies(a, implies(b, c))", input);

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies", "Top-level should be implies");

            // RIGHT-ASSOCIATIVE: left = "a", right = implies(b, c)
            match &args[0] {
                Expression::Object(name) => {
                    assert_eq!(name, "a", "Left should be variable 'a'");
                }
                Expression::Operation { name, .. } => {
                    panic!(
                        "BUG: left arg is '{}' operation — this is LEFT-associative!\n\
                         a → b → c parsed as (a → b) → c instead of a → (b → c)",
                        name
                    );
                }
                _ => panic!("Expected variable 'a' as left arg"),
            }

            match &args[1] {
                Expression::Operation { name, args, .. } => {
                    assert_eq!(name, "implies", "Right should be implies(b, c)");
                    match &args[0] {
                        Expression::Object(n) => assert_eq!(n, "b"),
                        _ => panic!("Expected 'b'"),
                    }
                    match &args[1] {
                        Expression::Object(n) => assert_eq!(n, "c"),
                        _ => panic!("Expected 'c'"),
                    }
                }
                _ => panic!("Right should be implies(b, c)"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: → is right-associative");
}

#[test]
fn test_implication_triple_chain_right_associativity() {
    // a → b → c → d should parse as a → (b → (c → d))
    let input = "a → b → c → d";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!(
        "\n🔍 Testing: {} -> implies(a, implies(b, implies(c, d)))",
        input
    );

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");

            // Left should be 'a'
            match &args[0] {
                Expression::Object(n) => assert_eq!(n, "a"),
                _ => panic!("Left should be 'a', got: {:?}", args[0]),
            }

            // Right should be implies(b, implies(c, d))
            match &args[1] {
                Expression::Operation { name, args, .. } => {
                    assert_eq!(name, "implies");
                    match &args[0] {
                        Expression::Object(n) => assert_eq!(n, "b"),
                        _ => panic!("Expected 'b'"),
                    }
                    match &args[1] {
                        Expression::Operation { name, args, .. } => {
                            assert_eq!(name, "implies");
                            match &args[0] {
                                Expression::Object(n) => assert_eq!(n, "c"),
                                _ => panic!("Expected 'c'"),
                            }
                            match &args[1] {
                                Expression::Object(n) => assert_eq!(n, "d"),
                                _ => panic!("Expected 'd'"),
                            }
                        }
                        _ => panic!("Inner right should be implies(c, d)"),
                    }
                }
                _ => panic!("Right should be implies(b, implies(c, d))"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: → triple chain is right-associative");
}

#[test]
fn test_implication_ascii_arrow_right_associativity() {
    // Same test with ASCII ->
    let input = "a -> b -> c";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing: {} -> implies(a, implies(b, c))", input);

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");
            match &args[0] {
                Expression::Object(n) => assert_eq!(n, "a"),
                _ => panic!("Left should be 'a' (right-associative)"),
            }
            match &args[1] {
                Expression::Operation { name, .. } => {
                    assert_eq!(name, "implies", "Right should be implies(b, c)");
                }
                _ => panic!("Right should be implies(b, c)"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: -> (ASCII) is right-associative");
}

#[test]
fn test_implication_mixed_with_conjunction_chained() {
    // p ∧ q → r → s should parse as (p ∧ q) → (r → s)
    // ∧ binds tighter than →, and → is right-associative
    let input = "p ∧ q → r → s";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!(
        "\n🔍 Testing: {} -> implies(and(p,q), implies(r, s))",
        input
    );

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");
            match &args[0] {
                Expression::Operation { name, .. } => assert_eq!(name, "logical_and"),
                _ => panic!("Left should be logical_and(p, q)"),
            }
            match &args[1] {
                Expression::Operation { name, .. } => {
                    assert_eq!(name, "implies", "Right should be implies(r, s)");
                }
                _ => panic!("Right should be implies(r, s), not a variable"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: ∧ + chained → parsed correctly");
}

// =============================================================================
// MIXED PRECEDENCE TESTS
// =============================================================================

#[test]
fn test_complex_mixed_precedence() {
    // a + b * c >= d - e / f should parse as ((a + (b*c)) >= (d - (e/f)))
    let input = "a + b * c >= d - e / f";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing complex expression: {}", input);

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "geq", "Top-level should be geq");

            // Left: a + (b * c)
            match &args[0] {
                Expression::Operation { name, args, .. } => {
                    assert_eq!(name, "plus");
                    match &args[1] {
                        Expression::Operation { name, .. } => assert_eq!(name, "times"),
                        _ => panic!("Expected times"),
                    }
                }
                _ => panic!("Left should be plus"),
            }

            // Right: d - (e / f)
            match &args[1] {
                Expression::Operation { name, args, .. } => {
                    assert_eq!(name, "minus");
                    match &args[1] {
                        Expression::Operation { name, .. } => assert_eq!(name, "divide"),
                        _ => panic!("Expected divide"),
                    }
                }
                _ => panic!("Right should be minus"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: complex mixed precedence");
}

#[test]
fn test_arithmetic_comparison_logical_combined() {
    // a * 2 > b ∧ c + 1 < d should parse as (a*2 > b) ∧ (c+1 < d)
    // Note: using Unicode ∧ instead of && which is only recognized in conditionals
    let input = "a * 2 > b ∧ c + 1 < d";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing: {}", input);

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "logical_and", "Top-level should be logical_and");

            // Both children should be comparisons
            match &args[0] {
                Expression::Operation { name, .. } => assert_eq!(name, "greater_than"),
                _ => panic!("Left should be greater_than"),
            }

            match &args[1] {
                Expression::Operation { name, .. } => assert_eq!(name, "less_than"),
                _ => panic!("Right should be less_than"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: arithmetic, comparison, logical combined");
}

// =============================================================================
// CONDITIONAL PRECEDENCE TESTS
// =============================================================================

#[test]
fn test_conditional_condition_precedence() {
    // if a * b >= c then 1 else 0
    let input = "if a * b >= c then 1 else 0";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing conditional: {}", input);

    match result {
        Expression::Conditional { condition, .. } => {
            // Condition should be geq(times(a, b), c)
            match condition.as_ref() {
                Expression::Operation { name, args, .. } => {
                    assert_eq!(name, "geq", "Condition should be geq");
                    match &args[0] {
                        Expression::Operation { name, .. } => assert_eq!(name, "times"),
                        _ => panic!("Left of geq should be times"),
                    }
                }
                _ => panic!("Condition should be Operation"),
            }
        }
        _ => panic!("Expected Conditional"),
    }
    println!("✅ Passed: conditional respects precedence in condition");
}

#[test]
fn test_nested_conditional_precedence() {
    // if a >= b then 1 else if c * 2 <= d then 2 else 0
    let input = "if a >= b then 1 else if c * 2 <= d then 2 else 0";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing nested conditional: {}", input);

    match result {
        Expression::Conditional { else_branch, .. } => {
            // Else branch should be another conditional
            match else_branch.as_ref() {
                Expression::Conditional { condition, .. } => {
                    // Inner condition: c * 2 <= d
                    match condition.as_ref() {
                        Expression::Operation { name, args, .. } => {
                            assert_eq!(name, "leq");
                            match &args[0] {
                                Expression::Operation { name, .. } => assert_eq!(name, "times"),
                                _ => panic!("Left of leq should be times"),
                            }
                        }
                        _ => panic!("Inner condition should be Operation"),
                    }
                }
                _ => panic!("Else branch should be Conditional"),
            }
        }
        _ => panic!("Expected Conditional"),
    }
    println!("✅ Passed: nested conditional precedence");
}

// =============================================================================
// PARENTHESES OVERRIDE TESTS
// =============================================================================

#[test]
fn test_parentheses_override_precedence() {
    // (a + b) * c should parse as times(plus(a, b), c)
    let input = "(a + b) * c";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing: {} -> times(plus(a,b), c)", input);

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "times", "Top-level should be times");

            // Left should be plus(a, b)
            match &args[0] {
                Expression::Operation { name, .. } => assert_eq!(name, "plus"),
                _ => panic!("Left should be plus(a, b)"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: parentheses override * over + precedence");
}

#[test]
fn test_parentheses_in_comparison() {
    // a * (b + c) >= d should parse as geq(times(a, plus(b, c)), d)
    let input = "a * (b + c) >= d";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing: {}", input);

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "geq");

            match &args[0] {
                Expression::Operation { name, args, .. } => {
                    assert_eq!(name, "times");
                    match &args[1] {
                        Expression::Operation { name, .. } => assert_eq!(name, "plus"),
                        _ => panic!("Should be plus inside parens"),
                    }
                }
                _ => panic!("Left should be times"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: parentheses in comparison");
}

// =============================================================================
// FUNCTION CALL PRECEDENCE
// =============================================================================

#[test]
fn test_function_call_binds_tightest() {
    // f(x) + g(y) * h(z) should parse as f(x) + (g(y) * h(z))
    let input = "f(x) + g(y) * h(z)";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    println!("\n🔍 Testing: {}", input);

    match result {
        Expression::Operation { name, .. } => {
            assert_eq!(name, "plus", "Top-level should be plus");
            // The structure should be plus(f(x), times(g(y), h(z)))
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: function calls bind tightest");
}

// =============================================================================
// UNICODE VS ASCII OPERATOR EQUIVALENCE
// =============================================================================

#[test]
fn test_unicode_leq_same_as_ascii() {
    let input1 = "a ≤ b";
    let input2 = "a <= b";

    let mut parser1 = KleisParser::new(input1);
    let mut parser2 = KleisParser::new(input2);

    let result1 = parser1.parse().unwrap();
    let result2 = parser2.parse().unwrap();

    match (&result1, &result2) {
        (
            Expression::Operation {
                name: name1,
                args: args1,
                ..
            },
            Expression::Operation {
                name: name2,
                args: args2,
                ..
            },
        ) => {
            assert_eq!(name1, name2, "≤ and <= should produce same operator");
            assert_eq!(args1.len(), args2.len());
        }
        _ => panic!("Both should be Operations"),
    }
    println!("✅ Passed: ≤ and <= are equivalent");
}

#[test]
fn test_unicode_geq_same_as_ascii() {
    let input1 = "a ≥ b";
    let input2 = "a >= b";

    let mut parser1 = KleisParser::new(input1);
    let mut parser2 = KleisParser::new(input2);

    let result1 = parser1.parse().unwrap();
    let result2 = parser2.parse().unwrap();

    match (&result1, &result2) {
        (
            Expression::Operation {
                name: name1,
                args: args1,
                ..
            },
            Expression::Operation {
                name: name2,
                args: args2,
                ..
            },
        ) => {
            assert_eq!(name1, name2, "≥ and >= should produce same operator");
            assert_eq!(args1.len(), args2.len());
        }
        _ => panic!("Both should be Operations"),
    }
    println!("✅ Passed: ≥ and >= are equivalent");
}

// =============================================================================
// IMPLICATION ASSOCIATIVITY — CATEGORY 1: BASIC (additional)
// =============================================================================

#[test]
fn test_implication_five_chain() {
    // a → b → c → d → e should parse as a → (b → (c → (d → e)))
    let input = "a → b → c → d → e";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    // Walk: top = implies(a, implies(b, implies(c, implies(d, e))))
    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");
            match &args[0] {
                Expression::Object(n) => assert_eq!(n, "a"),
                _ => panic!("Top left should be 'a'"),
            }
            // args[1] = implies(b, implies(c, implies(d, e)))
            match &args[1] {
                Expression::Operation { name, args, .. } => {
                    assert_eq!(name, "implies");
                    match &args[0] {
                        Expression::Object(n) => assert_eq!(n, "b"),
                        _ => panic!("Expected 'b'"),
                    }
                    // args[1] = implies(c, implies(d, e))
                    match &args[1] {
                        Expression::Operation { name, args, .. } => {
                            assert_eq!(name, "implies");
                            match &args[0] {
                                Expression::Object(n) => assert_eq!(n, "c"),
                                _ => panic!("Expected 'c'"),
                            }
                            // args[1] = implies(d, e)
                            match &args[1] {
                                Expression::Operation { name, args, .. } => {
                                    assert_eq!(name, "implies");
                                    match &args[0] {
                                        Expression::Object(n) => assert_eq!(n, "d"),
                                        _ => panic!("Expected 'd'"),
                                    }
                                    match &args[1] {
                                        Expression::Object(n) => assert_eq!(n, "e"),
                                        _ => panic!("Expected 'e'"),
                                    }
                                }
                                _ => panic!("Expected implies(d, e)"),
                            }
                        }
                        _ => panic!("Expected implies(c, implies(d, e))"),
                    }
                }
                _ => panic!("Expected implies(b, ...)"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: 5-chain → is right-associative");
}

#[test]
fn test_implication_all_arrow_variants_in_chain() {
    // a → b -> c ⟹ d should all produce implies and right-associate
    let input = "a → b -> c ⟹ d";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    // Should be implies(a, implies(b, implies(c, d)))
    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");
            match &args[0] {
                Expression::Object(n) => assert_eq!(n, "a"),
                _ => panic!("Left should be 'a'"),
            }
            match &args[1] {
                Expression::Operation { name, args, .. } => {
                    assert_eq!(name, "implies");
                    match &args[0] {
                        Expression::Object(n) => assert_eq!(n, "b"),
                        _ => panic!("Expected 'b'"),
                    }
                    match &args[1] {
                        Expression::Operation { name, args, .. } => {
                            assert_eq!(name, "implies");
                            match &args[0] {
                                Expression::Object(n) => assert_eq!(n, "c"),
                                _ => panic!("Expected 'c'"),
                            }
                            match &args[1] {
                                Expression::Object(n) => assert_eq!(n, "d"),
                                _ => panic!("Expected 'd'"),
                            }
                        }
                        _ => panic!("Expected implies(c, d)"),
                    }
                }
                _ => panic!("Expected implies(b, implies(c, d))"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: mixed arrow variants right-associate");
}

// =============================================================================
// IMPLICATION ASSOCIATIVITY — CATEGORY 2: PARENTHESES OVERRIDE
// =============================================================================

#[test]
fn test_explicit_left_parens_override() {
    // (a → b) → c should stay left-grouped even with right-assoc default
    let input = "(a → b) → c";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");
            // Left should be implies(a, b) — inside parens
            match &args[0] {
                Expression::Operation { name, args, .. } => {
                    assert_eq!(name, "implies");
                    match &args[0] {
                        Expression::Object(n) => assert_eq!(n, "a"),
                        _ => panic!("Expected 'a'"),
                    }
                    match &args[1] {
                        Expression::Object(n) => assert_eq!(n, "b"),
                        _ => panic!("Expected 'b'"),
                    }
                }
                _ => panic!("Left should be implies(a, b)"),
            }
            // Right should be 'c'
            match &args[1] {
                Expression::Object(n) => assert_eq!(n, "c"),
                _ => panic!("Right should be 'c'"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: explicit left parens override right-assoc");
}

#[test]
fn test_explicit_right_parens_redundant() {
    // a → (b → c) should match default right-assoc behavior
    let input = "a → (b → c)";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");
            match &args[0] {
                Expression::Object(n) => assert_eq!(n, "a"),
                _ => panic!("Left should be 'a'"),
            }
            match &args[1] {
                Expression::Operation { name, args, .. } => {
                    assert_eq!(name, "implies");
                    match &args[0] {
                        Expression::Object(n) => assert_eq!(n, "b"),
                        _ => panic!("Expected 'b'"),
                    }
                    match &args[1] {
                        Expression::Object(n) => assert_eq!(n, "c"),
                        _ => panic!("Expected 'c'"),
                    }
                }
                _ => panic!("Right should be implies(b, c)"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: explicit right parens match default right-assoc");
}

#[test]
fn test_mixed_parens_in_chain() {
    // (a → b) → (c → d) — both sides in parens
    let input = "(a → b) → (c → d)";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");
            match &args[0] {
                Expression::Operation { name, .. } => {
                    assert_eq!(name, "implies", "Left should be implies(a, b)");
                }
                _ => panic!("Left should be implies(a, b)"),
            }
            match &args[1] {
                Expression::Operation { name, .. } => {
                    assert_eq!(name, "implies", "Right should be implies(c, d)");
                }
                _ => panic!("Right should be implies(c, d)"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: (a→b)→(c→d) groups correctly");
}

// =============================================================================
// IMPLICATION ASSOCIATIVITY — CATEGORY 3: QUANTIFIER INTERACTION
// =============================================================================

#[test]
fn test_implies_then_forall() {
    // P → ∀(x : ℤ). Q(x) → R(x)
    // Should parse as: implies(P, ∀(x:ℤ). implies(Q(x), R(x)))
    // The ∀ on the RHS absorbs everything after it (including the second →)
    let input = "P → ∀(x : ℤ). Q(x) → R(x)";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies", "Top level should be implies");
            match &args[0] {
                Expression::Object(n) => assert_eq!(n, "P"),
                _ => panic!("Left should be 'P'"),
            }
            // Right should be a Quantifier (∀)
            match &args[1] {
                Expression::Quantifier {
                    quantifier, body, ..
                } => {
                    assert_eq!(*quantifier, QuantifierKind::ForAll);
                    // Body should be implies(Q(x), R(x))
                    match body.as_ref() {
                        Expression::Operation { name, .. } => {
                            assert_eq!(name, "implies");
                        }
                        _ => panic!("∀ body should be implies(Q(x), R(x))"),
                    }
                }
                _ => panic!("Right should be ∀ quantifier, got: {:?}", args[1]),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: P → ∀x. Q(x) → R(x) scopes correctly");
}

#[test]
fn test_forall_body_chained_implies() {
    // ∀(x : ℤ). A(x) → B(x) → C(x)
    // The ∀ body parses A(x) → B(x) → C(x) which should right-associate
    // Result: ∀(x:ℤ). implies(A(x), implies(B(x), C(x)))
    let input = "∀(x : ℤ). A(x) → B(x) → C(x)";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    match &result {
        Expression::Quantifier {
            quantifier, body, ..
        } => {
            assert_eq!(*quantifier, QuantifierKind::ForAll);
            // Body: implies(A(x), implies(B(x), C(x)))
            match body.as_ref() {
                Expression::Operation { name, args, .. } => {
                    assert_eq!(name, "implies");
                    // Left of top implies = A(x) (function call)
                    match &args[0] {
                        Expression::Operation { name, .. } => {
                            assert_eq!(name, "A", "Left should be A(x)");
                        }
                        _ => panic!("Left should be A(x)"),
                    }
                    // Right of top implies = implies(B(x), C(x))
                    match &args[1] {
                        Expression::Operation { name, args, .. } => {
                            assert_eq!(name, "implies", "Right should be implies(B(x), C(x))");
                            match &args[0] {
                                Expression::Operation { name, .. } => assert_eq!(name, "B"),
                                _ => panic!("Expected B(x)"),
                            }
                            match &args[1] {
                                Expression::Operation { name, .. } => assert_eq!(name, "C"),
                                _ => panic!("Expected C(x)"),
                            }
                        }
                        _ => panic!("Right should be implies(B(x), C(x))"),
                    }
                }
                _ => panic!("∀ body should be implies"),
            }
        }
        _ => panic!("Expected Quantifier"),
    }
    println!("✅ Passed: ∀x. A(x) → B(x) → C(x) right-associates inside quantifier");
}

#[test]
fn test_implies_with_nested_quantifiers() {
    // ∀(x : ℤ). P(x) → ∃(y : ℤ). Q(x, y) → R(y)
    // Outer ∀ body: implies(P(x), ∃(y:ℤ). implies(Q(x,y), R(y)))
    let input = "∀(x : ℤ). P(x) → ∃(y : ℤ). Q(x, y) → R(y)";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    match &result {
        Expression::Quantifier {
            quantifier, body, ..
        } => {
            assert_eq!(*quantifier, QuantifierKind::ForAll);
            match body.as_ref() {
                Expression::Operation { name, args, .. } => {
                    assert_eq!(name, "implies");
                    // Left = P(x)
                    match &args[0] {
                        Expression::Operation { name, .. } => assert_eq!(name, "P"),
                        _ => panic!("Expected P(x)"),
                    }
                    // Right = ∃(y:ℤ). implies(Q(x,y), R(y))
                    match &args[1] {
                        Expression::Quantifier {
                            quantifier, body, ..
                        } => {
                            assert_eq!(*quantifier, QuantifierKind::Exists);
                            match body.as_ref() {
                                Expression::Operation { name, .. } => {
                                    assert_eq!(name, "implies");
                                }
                                _ => panic!("∃ body should be implies"),
                            }
                        }
                        _ => panic!("Right should be ∃ quantifier"),
                    }
                }
                _ => panic!("∀ body should be implies"),
            }
        }
        _ => panic!("Expected Quantifier"),
    }
    println!("✅ Passed: nested quantifiers with chained → scope correctly");
}

#[test]
fn test_parenthesized_quantifier_premise() {
    // (∀(x : ℤ). P(x)) → Q — single arrow, baseline
    let input = "(∀(x : ℤ). P(x)) → Q";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");
            match &args[0] {
                Expression::Quantifier { quantifier, .. } => {
                    assert_eq!(*quantifier, QuantifierKind::ForAll);
                }
                _ => panic!("Left should be ∀ quantifier (in parens)"),
            }
            match &args[1] {
                Expression::Object(n) => assert_eq!(n, "Q"),
                _ => panic!("Right should be 'Q'"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: (∀x. P(x)) → Q parses correctly");
}

// =============================================================================
// IMPLICATION ASSOCIATIVITY — CATEGORY 4: REAL PATTERNS FROM theories/
// =============================================================================

#[test]
fn test_subgroup_closure_pattern() {
    // in_H(g) → in_H(h) → in_H(compose(g, h))
    // Should be: implies(in_H(g), implies(in_H(h), in_H(compose(g,h))))
    let input = "in_H(g) → in_H(h) → in_H(compose(g, h))";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");
            // Left = in_H(g)
            match &args[0] {
                Expression::Operation { name, .. } => assert_eq!(name, "in_H"),
                _ => panic!("Left should be in_H(g)"),
            }
            // Right = implies(in_H(h), in_H(compose(g,h)))
            match &args[1] {
                Expression::Operation { name, args, .. } => {
                    assert_eq!(name, "implies", "Right should be implies(in_H(h), ...)");
                    match &args[0] {
                        Expression::Operation { name, .. } => assert_eq!(name, "in_H"),
                        _ => panic!("Expected in_H(h)"),
                    }
                    match &args[1] {
                        Expression::Operation { name, .. } => assert_eq!(name, "in_H"),
                        _ => panic!("Expected in_H(compose(g,h))"),
                    }
                }
                _ => panic!("Right should be implies(in_H(h), in_H(compose(g,h)))"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: subgroup closure pattern right-associates");
}

#[test]
fn test_orbit_forward_pattern() {
    // in_H(h) → act(h, x) = y → equiv(x, y)
    // Should be: implies(in_H(h), implies(act(h,x) = y, equiv(x,y)))
    let input = "in_H(h) → act(h, x) = y → equiv(x, y)";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");
            match &args[0] {
                Expression::Operation { name, .. } => assert_eq!(name, "in_H"),
                _ => panic!("Left should be in_H(h)"),
            }
            // Right = implies(equals(act(h,x), y), equiv(x,y))
            match &args[1] {
                Expression::Operation { name, .. } => {
                    assert_eq!(name, "implies", "Right should be implies(eq, equiv)");
                }
                _ => panic!("Right should be implies(...)"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: orbit forward pattern right-associates");
}

#[test]
fn test_antisymmetry_pattern() {
    // R(x, y) → R(y, x) → x = y
    // Should be: implies(R(x,y), implies(R(y,x), x = y))
    let input = "R(x, y) → R(y, x) → x = y";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");
            match &args[0] {
                Expression::Operation { name, .. } => assert_eq!(name, "R"),
                _ => panic!("Left should be R(x,y)"),
            }
            // Right = implies(R(y,x), x = y)
            match &args[1] {
                Expression::Operation { name, args, .. } => {
                    assert_eq!(name, "implies");
                    match &args[0] {
                        Expression::Operation { name, .. } => assert_eq!(name, "R"),
                        _ => panic!("Expected R(y,x)"),
                    }
                    match &args[1] {
                        Expression::Operation { name, .. } => assert_eq!(name, "equals"),
                        _ => panic!("Expected x = y"),
                    }
                }
                _ => panic!("Right should be implies(R(y,x), x=y)"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: antisymmetry pattern right-associates");
}

#[test]
fn test_guard_chain_pattern() {
    // p >= 0 → p < 16 → f(p) >= 0
    // Should be: implies(p>=0, implies(p<16, f(p)>=0))
    let input = "p >= 0 → p < 16 → f(p) >= 0";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");
            // Left = p >= 0
            match &args[0] {
                Expression::Operation { name, .. } => assert_eq!(name, "geq"),
                _ => panic!("Left should be p >= 0"),
            }
            // Right = implies(p < 16, f(p) >= 0)
            match &args[1] {
                Expression::Operation { name, args, .. } => {
                    assert_eq!(name, "implies");
                    match &args[0] {
                        Expression::Operation { name, .. } => assert_eq!(name, "less_than"),
                        _ => panic!("Expected p < 16"),
                    }
                    match &args[1] {
                        Expression::Operation { name, .. } => assert_eq!(name, "geq"),
                        _ => panic!("Expected f(p) >= 0"),
                    }
                }
                _ => panic!("Right should be implies(p<16, f(p)>=0)"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: guard chain pattern right-associates");
}

#[test]
fn test_long_guard_chain() {
    // p >= 0 → p < 16 → d >= 0 → d < 4 → c >= 1 → result >= 0
    // Should right-associate into nested implies
    let input = "p >= 0 → p < 16 → d >= 0 → d < 4 → c >= 1 → result >= 0";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");
            // Left = p >= 0
            match &args[0] {
                Expression::Operation { name, .. } => assert_eq!(name, "geq"),
                _ => panic!("Top left should be geq"),
            }
            // Right = implies(p < 16, implies(d >= 0, implies(d < 4, implies(c >= 1, result >= 0))))
            // Just verify it's an implies chain, not flat
            match &args[1] {
                Expression::Operation { name, args, .. } => {
                    assert_eq!(name, "implies");
                    // Second left = p < 16
                    match &args[0] {
                        Expression::Operation { name, .. } => assert_eq!(name, "less_than"),
                        _ => panic!("Expected less_than"),
                    }
                    // Keep going: right should be implies(...)
                    match &args[1] {
                        Expression::Operation { name, args, .. } => {
                            assert_eq!(name, "implies");
                            match &args[1] {
                                Expression::Operation { name, args, .. } => {
                                    assert_eq!(name, "implies");
                                    match &args[1] {
                                        Expression::Operation { name, .. } => {
                                            assert_eq!(
                                                name, "implies",
                                                "Deepest should still be implies"
                                            );
                                        }
                                        _ => panic!("Expected deepest implies"),
                                    }
                                }
                                _ => panic!("Expected nested implies"),
                            }
                        }
                        _ => panic!("Expected nested implies"),
                    }
                }
                _ => panic!("Expected implies chain"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: long guard chain (6 arrows) right-associates");
}

// =============================================================================
// IMPLICATION ASSOCIATIVITY — CATEGORY 5: CONJUNCTION COMPARISON
// =============================================================================

#[test]
fn test_conjunction_vs_chained_implies() {
    // (A ∧ B) → C  vs  A → B → C  should parse to DIFFERENT trees
    let input_conj = "(A ∧ B) → C";
    let input_chain = "A → B → C";

    let mut p1 = KleisParser::new(input_conj);
    let mut p2 = KleisParser::new(input_chain);

    let r1 = p1.parse().unwrap();
    let r2 = p2.parse().unwrap();

    // r1: implies(logical_and(A, B), C)
    match &r1 {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");
            match &args[0] {
                Expression::Operation { name, .. } => {
                    assert_eq!(name, "logical_and", "(A∧B)→C left should be logical_and");
                }
                _ => panic!("Left should be logical_and"),
            }
        }
        _ => panic!("Expected Operation"),
    }

    // r2: implies(A, implies(B, C))
    match &r2 {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");
            match &args[0] {
                Expression::Object(n) => assert_eq!(n, "A"),
                _ => panic!("A→B→C left should be 'A'"),
            }
            match &args[1] {
                Expression::Operation { name, .. } => {
                    assert_eq!(name, "implies", "A→B→C right should be implies(B,C)");
                }
                _ => panic!("A→B→C right should be implies(B,C)"),
            }
        }
        _ => panic!("Expected Operation"),
    }

    println!("✅ Passed: (A∧B)→C and A→B→C produce different trees");
}

#[test]
fn test_conjunction_with_implies_mixed() {
    // A ∧ B → C → D
    // ∧ binds tighter than →, so: (A ∧ B) → C → D
    // Then → right-associates: (A ∧ B) → (C → D)
    // Result: implies(logical_and(A, B), implies(C, D))
    let input = "A ∧ B → C → D";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");
            match &args[0] {
                Expression::Operation { name, .. } => {
                    assert_eq!(name, "logical_and", "Left should be A ∧ B");
                }
                _ => panic!("Left should be logical_and(A, B)"),
            }
            match &args[1] {
                Expression::Operation { name, .. } => {
                    assert_eq!(name, "implies", "Right should be implies(C, D)");
                }
                _ => panic!("Right should be implies(C, D)"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: A ∧ B → C → D mixes precedence and assoc correctly");
}

// =============================================================================
// IMPLICATION ASSOCIATIVITY — CATEGORY 6: EDGE CASES
// =============================================================================

#[test]
fn test_single_implies_unchanged() {
    // a → b — single implication, must still work
    let input = "a → b";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");
            assert_eq!(args.len(), 2);
            match &args[0] {
                Expression::Object(n) => assert_eq!(n, "a"),
                _ => panic!("Left should be 'a'"),
            }
            match &args[1] {
                Expression::Object(n) => assert_eq!(n, "b"),
                _ => panic!("Right should be 'b'"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: single → unchanged");
}

#[test]
fn test_implies_with_negation() {
    // ¬a → ¬b → c should parse as implies(¬a, implies(¬b, c))
    let input = "¬a → ¬b → c";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");
            // Left = ¬a
            match &args[0] {
                Expression::Operation { name, .. } => assert_eq!(name, "logical_not"),
                _ => panic!("Left should be logical_not(a)"),
            }
            // Right = implies(¬b, c)
            match &args[1] {
                Expression::Operation { name, args, .. } => {
                    assert_eq!(name, "implies");
                    match &args[0] {
                        Expression::Operation { name, .. } => assert_eq!(name, "logical_not"),
                        _ => panic!("Expected logical_not(b)"),
                    }
                    match &args[1] {
                        Expression::Object(n) => assert_eq!(n, "c"),
                        _ => panic!("Expected 'c'"),
                    }
                }
                _ => panic!("Right should be implies(¬b, c)"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: negation + chained → right-associates");
}

#[test]
fn test_implies_with_equality_rhs() {
    // a → b → x = y
    // = binds tighter than →, so: a → b → (x = y)
    // Then → right-associates: a → (b → (x = y))
    let input = "a → b → x = y";
    let mut parser = KleisParser::new(input);
    let result = parser.parse().unwrap();

    match result {
        Expression::Operation { name, args, .. } => {
            assert_eq!(name, "implies");
            match &args[0] {
                Expression::Object(n) => assert_eq!(n, "a"),
                _ => panic!("Left should be 'a'"),
            }
            // Right = implies(b, x=y)
            match &args[1] {
                Expression::Operation { name, args, .. } => {
                    assert_eq!(name, "implies");
                    match &args[0] {
                        Expression::Object(n) => assert_eq!(n, "b"),
                        _ => panic!("Expected 'b'"),
                    }
                    match &args[1] {
                        Expression::Operation { name, .. } => {
                            assert_eq!(name, "equals", "Innermost should be x = y");
                        }
                        _ => panic!("Expected equals(x, y)"),
                    }
                }
                _ => panic!("Right should be implies(b, x=y)"),
            }
        }
        _ => panic!("Expected Operation"),
    }
    println!("✅ Passed: a → b → x = y right-associates with correct precedence");
}

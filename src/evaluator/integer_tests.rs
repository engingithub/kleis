//! Exact integer regression tests for both concrete evaluation and assertions.
use super::{AssertResult, Evaluator, Expression};

fn number(s: &str) -> Expression {
    Expression::Const(s.into())
}

fn binary(op: &str, a: &str, b: &str) -> Expression {
    Expression::Operation {
        name: op.into(),
        args: vec![number(a), number(b)],
        span: None,
    }
}

const LAST: &str = "18446744073709551615";
const PREV: &str = "18446744073709551614";

#[test]
fn neighboring_integers_keep_their_order_in_both_directions() {
    let eval = Evaluator::new();
    for (lo, hi) in [
        ("9007199254740992", "9007199254740993"),
        (PREV, LAST),
        ("-18446744073709551615", "-18446744073709551614"),
        (
            "340282366920938463463374607431768211455",
            "340282366920938463463374607431768211456",
        ),
    ] {
        for (op, forward, reverse, same) in [
            ("lt", true, false, false),
            ("le", true, false, true),
            ("gt", false, true, false),
            ("ge", false, true, true),
            ("eq", false, false, true),
            ("neq", true, true, false),
        ] {
            for (x, y, expected) in [(lo, hi, forward), (hi, lo, reverse), (hi, hi, same)] {
                assert_eq!(
                    eval.eval_concrete(&binary(op, x, y)).unwrap(),
                    Expression::Object(expected.to_string()),
                    "{x} {op} {y}"
                );
            }
        }
    }
}

#[test]
fn integer_equality_uses_neither_absolute_nor_relative_tolerance() {
    let eval = Evaluator::new();
    for (x, y) in [(PREV, LAST), ("1000000000000", "1000000000001")] {
        assert!(!eval.expressions_equal(&number(x), &number(y)));
        assert!(!eval.expressions_equal(&binary("Pair", x, "1"), &binary("Pair", y, "1")));
        assert!(matches!(
            eval.eval_equality_assert(&number(x), &number(y)),
            AssertResult::Failed { .. } | AssertResult::Disproved { .. }
        ));
    }
    for (x, y) in [("007", "7"), ("-0", "0")] {
        assert_eq!(eval.values_equal(&number(x), &number(y)), Some(true));
    }
}

#[test]
fn integer_operations_preserve_comparison_inputs() {
    let eval = Evaluator::new();
    for (op, x, y, expected) in [
        ("plus", PREV, "1", LAST),
        ("minus", LAST, "1", PREV),
        ("times", LAST, "2", "36893488147419103230"),
        ("plus", LAST, "1", "18446744073709551616"),
    ] {
        assert_eq!(
            eval.eval_concrete(&binary(op, x, y)).unwrap(),
            number(expected)
        );
    }
    assert_eq!(
        eval.apply_builtin("negate", &[number(LAST)]).unwrap(),
        Some(number("-18446744073709551615"))
    );
}

#[test]
fn decimal_and_symbolic_behavior_is_preserved() {
    let eval = Evaluator::new();
    assert!(eval.expressions_equal(&number("1.0"), &number("1.00000000001")));
    assert_eq!(
        eval.eval_concrete(&binary("plus", "1.25", "2")).unwrap(),
        number("3.25")
    );
    assert_eq!(
        eval.eval_concrete(&binary("lt", "1.25", "2")).unwrap(),
        Expression::Object("true".into())
    );
    assert_eq!(
        eval.eval_concrete(&binary("divide", "3", "2")).unwrap(),
        number("1.5")
    );
    assert_eq!(
        eval.apply_builtin("lt", &[Expression::Object("x".into()), number(LAST)])
            .unwrap(),
        None
    );
}

#[test]
#[cfg(feature = "axiom-verification")]
fn direct_compound_and_symbolic_assertions_agree_on_the_last_increment() {
    let program = crate::kleis_parser::parse_kleis_program(
        r#"
        define choose(e : ℤ) = if e < 18446744073709551615 then 4 else 6
        example "direct" { assert(choose(18446744073709551614) = 4) }
        example "compound" { assert(choose(18446744073709551614) = 4 ∧ true) }
        example "opposite" { assert(choose(18446744073709551614) = 6) }
        example "compound opposite" { assert(choose(18446744073709551614) = 6 ∧ true) }
        example "limit" { assert(choose(18446744073709551615) = 6) }
        example "above" { assert(choose(18446744073709551616) = 6) }
        example "computed" { assert(choose(18446744073709551615 - 1) = 4) }
        example "symbolic" { assert(∀(e : ℤ). e = 18446744073709551614 → choose(e) = 4) }
        example "wrong increment" { assert(18446744073709551614 + 1 = 18446744073709551614) }
    "#,
    )
    .unwrap();
    let mut eval = Evaluator::new();
    eval.load_program(&program).unwrap();
    let results = eval.run_all_examples(&program);
    let expected = [true, true, false, false, true, true, true, true, false];
    assert_eq!(results.len(), expected.len());
    for (r, want) in results.iter().zip(expected) {
        assert_eq!(r.passed, want, "{}: {:?}", r.name, r.error);
        if !want {
            assert!(
                r.error.as_deref().unwrap().contains("disproved"),
                "{:?}",
                r.error
            );
        }
    }
}

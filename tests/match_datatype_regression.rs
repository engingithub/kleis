#![cfg(feature = "axiom-verification")]

use kleis::evaluator::{AssertResult, Evaluator};
use kleis::kleis_parser::{KleisParser, parse_kleis_program};

const DEFINITIONS: &str = r#"
data ProbeInner = ProbeInner(value : BitVec(8))
data ProbeOuter = ProbeOuter(inner : ProbeInner)
data ProbeChoice = ProbeSome(inner : ProbeInner) | ProbeNone
data ProbePair = ProbePair(left : BitVec(8), right : BitVec(8))
define probe_value(p : ProbeInner) = match p { ProbeInner(v) => v }
define probe_inner(p : ProbeOuter) = match p { ProbeOuter(i) => i }
define probe_fixture() = ProbeOuter(ProbeInner(bvconst(3,8)))
define probe_constant = ProbeOuter(ProbeInner(bvconst(3,8)))
define probe_identity(p) = p
define probe_ok(p : ProbeOuter) = bvult(probe_value(probe_inner(p)),bvconst(4,8))
define probe_direct(p : ProbeOuter) = match p { ProbeOuter(ProbeInner(v)) => bvult(v,bvconst(4,8)) }
define probe_choice() = ProbeSome(ProbeInner(bvconst(3,8)))
define probe_none() = ProbeNone
define probe_choose(p : ProbeChoice) = match p { ProbeSome(ProbeInner(v)) => v | ProbeNone => bvconst(7,8) }
define probe_reverse(p : ProbeChoice) = match p { ProbeNone => bvconst(7,8) | ProbeSome(ProbeInner(v)) => v }
define probe_literal(p : ProbeInner) = match p { ProbeInner(3) => bvconst(1,8) | _ => bvconst(0,8) }
define probe_shadow(p : ProbePair) = match p { ProbePair(p,q) => bvult(p,q) }
"#;

fn verify(claim: &str, expected: bool) {
    let program = parse_kleis_program(DEFINITIONS).unwrap();
    let mut evaluator = Evaluator::new();
    evaluator.load_program(&program).unwrap();
    let expr = KleisParser::new(claim).parse().unwrap();
    let result = evaluator.verify_with_z3(&expr);
    assert!(
        matches!(
            (&result, expected),
            (Some(AssertResult::Verified { .. }), true)
                | (Some(AssertResult::Disproved { .. }), false)
        ),
        "claim: {claim}; expected {expected}; got {result:?}"
    );
}

#[test]
fn helpers_and_composed_accessors_preserve_fields() {
    for value in [
        "ProbeOuter(ProbeInner(bvconst(3,8)))",
        "probe_fixture()",
        "probe_constant",
        "probe_identity(probe_fixture())",
    ] {
        for predicate in ["probe_ok", "probe_direct"] {
            let claim = format!("{predicate}({value})");
            verify(&claim, true);
            verify(&format!("¬({claim})"), false);
        }
    }
    verify("probe_ok(ProbeOuter(ProbeInner(bvconst(5,8))))", false);
}

#[test]
fn variants_select_the_correct_branch_in_both_orders() {
    for function in ["probe_choose", "probe_reverse"] {
        for (input, correct, incorrect) in [("probe_choice()", 3, 7), ("probe_none()", 7, 3)] {
            verify(&format!("{function}({input}) = bvconst({correct},8)"), true);
            verify(
                &format!("{function}({input}) = bvconst({incorrect},8)"),
                false,
            );
        }
    }
}

#[test]
fn nested_constants_and_wildcards_select_correctly() {
    verify(
        "probe_literal(ProbeInner(bvconst(3,8))) = bvconst(1,8)",
        true,
    );
    verify(
        "probe_literal(ProbeInner(bvconst(5,8))) = bvconst(0,8)",
        true,
    );
    verify(
        "probe_literal(ProbeInner(bvconst(5,8))) = bvconst(1,8)",
        false,
    );
}

#[test]
fn pattern_bindings_do_not_change_the_scrutinee() {
    verify("probe_shadow(ProbePair(bvconst(1,8),bvconst(2,8)))", true);
    verify("probe_shadow(ProbePair(bvconst(2,8),bvconst(1,8)))", false);
}

#[test]
fn symbolic_datatype_accessors_preserve_identity() {
    verify("∀(p : ProbeInner). probe_value(p) = probe_value(p)", true);
    verify("∀(p : ProbeInner). probe_value(p) = bvconst(3,8)", false);
}

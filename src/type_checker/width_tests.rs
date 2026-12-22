use super::*;
use crate::kleis_parser::{parse_kleis, parse_kleis_program};

#[test]
fn annotated_return_and_parameter_widths_reach_inference() {
    let mut checker = TypeChecker::new();
    let bad = parse_kleis_program("define bad(y : BitVec(8)) : BitVec256 = y").unwrap();
    assert!(checker.check_function_def(bad.functions()[0]).is_err());
    assert!(checker.inference.context().get("y").is_none());
    let good = parse_kleis_program("define good(y : BitVec(8)) : BitVec8 = y").unwrap();
    let t = checker.check_function_def(good.functions()[0]).unwrap();
    assert!(
        matches!(t,Type::Data {constructor,args,..} if constructor=="BitVec" && args==vec![Type::NatValue(8)])
    );
}

#[test]
fn definition_calls_reject_wrong_width_in_later_checks() {
    let mut checker = TypeChecker::new();
    checker
        .load_kleis("define small(y : BitVec8) : BitVec8 = y")
        .unwrap();
    assert!(matches!(
        checker.check(&parse_kleis("small(bvconst(0,256))").unwrap()),
        TypeCheckResult::Error { .. }
    ));
    assert!(matches!(
        checker.check(&parse_kleis("small(bvconst(0,8))").unwrap()),
        TypeCheckResult::Success(_)
    ));
}

#[test]
fn inference_rejects_binary_and_comparison_width_mismatches() {
    for op in ["bvadd", "bvxor", "bvult", "bvsge"] {
        let mut inference = TypeInference::new();
        let expr = parse_kleis(&format!("{op}(bvnot(bvconst(2,8)),bvconst(3,256))")).unwrap();
        let err = inference.infer_and_solve(&expr, None).unwrap_err();
        assert!(err.contains("8") && err.contains("256"), "{err}");
    }
}

fn check_widths(source: &str) -> Result<(), String> {
    TypeChecker::check_bitvec_widths(
        &parse_kleis_program(source).unwrap_or_else(|e| panic!("{source}: {e}")),
    )
}

#[test]
fn nested_aliases_constructors_and_scopes() {
    for source in [
        "type Bits(n) = BitVec(n)\ntype Same(T) = T\ntype Key = Same(Bits(256))\noperation consume : Set(BitVec8) → BitVec64\ndefine bad(x : Set(Key)) = consume(x)",
        "operation groups : BitVec64 → Set(BitVec256)\ndefine bad(x : BitVec8) = member(x,groups(bvzero(64)))",
        "data Crate(T) = Crate(bits : T)\noperation consume : Crate(BitVec8) → BitVec64\ndefine bad(x : BitVec256) = consume(Crate(x))",
        "data Crate(T) = Crate(bits : T)\ndefine bad(obj : Crate(BitVec256)) : BitVec8 = match obj { Crate(v) => v }",
        "data Frame = Frame(bits : BitVec(8))\ndefine bad(x : BitVec256) = Frame(x)",
        "define bad(x : BitVec256) = if true then x else bvzero(8)",
        "define bad(x : BitVec256) : BitVec8 = let y = x in y",
        "example \"binding\" { let x : BitVec8 = bvconst(0,256) }",
        "example \"equality\" { assert(bvzero(8) = bvzero(256)) }",
    ] {
        let err = check_widths(source).expect_err(source);
        assert!(
            err.contains("BitVec(8)") && err.contains("BitVec(256)"),
            "{source}: {err}"
        );
        check_widths(&source.replace("256", "8")).unwrap_or_else(|e| panic!("{source}: {e}"));
    }
}

#[test]
fn bound_widths_and_shadowing() {
    let mut checker = TypeChecker::new();
    checker.bind("x", &TypeExpr::Named("BitVec256".into()));
    assert!(matches!(
        checker.check(&parse_kleis("bvadd(x,bvzero(8))").unwrap()),
        TypeCheckResult::Error { .. }
    ));
    check_widths("define f(x : BitVec256) : BitVec8 = let x = bvzero(8) in x").unwrap();
    check_widths("define f(x : BitVec(n)) : BitVec8 = x").unwrap();
}

#[test]
fn computed_widths_agree_with_inference() {
    for expr in [
        "bvconcat(bvzero(4),bvone(4))",
        "extract(9,2,bvzero(256))",
        "sext(8,bvzero(4))",
        "zext(8,bvzero(4))",
        "bvmux(bvones(8),bvone(8),bvzero(8))",
    ] {
        let mut inf = TypeInference::new();
        let ty = inf
            .infer_and_solve(&parse_kleis(expr).unwrap(), None)
            .unwrap();
        assert_eq!(ty, Type::bitvec(Type::NatValue(8)), "{expr}");
        check_widths(&format!("define f(x) : BitVec8 = {expr}")).unwrap();
        assert!(
            check_widths(&format!("define f(x) : BitVec256 = {expr}"))
                .unwrap_err()
                .contains("BitVec(8)")
        );
    }
}

#[test]
fn invalid_widths_fail_before_solver_translation() {
    for expr in [
        "extract(8,0,bvzero(8))",
        "extract(3,4,bvzero(8))",
        "zext(4,bvzero(8))",
        "bvmux(bvzero(8),bvzero(8),bvzero(256))",
        "bvzero(0)",
        "bvconst(1,4294967296)",
        "bvconcat(bvzero(4294967295),bvzero(1))",
        "bvadd(bvzero(8))",
    ] {
        let mut inf = TypeInference::new();
        let err = inf
            .infer_and_solve(&parse_kleis(expr).unwrap(), None)
            .unwrap_err();
        assert!(
            check_widths(&format!("define f(x) = {expr}"))
                .unwrap_err()
                .contains(&err),
            "{expr}: {err}"
        );
    }
    for ty in ["BitVec0", "BitVec(0)", "BitVec4294967296", "BV(4294967296)"] {
        assert!(
            check_widths(&format!("type Bad = {ty}"))
                .unwrap_err()
                .contains("width"),
            "{ty}"
        );
    }
}

#[test]
fn local_widths_do_not_escape_on_success_or_failure() {
    for source in [
        "∀ x : BitVec(8) . bvult(x,bvzero(8))",
        "∀ x : BitVec8 . bvult(x,bvzero(256))",
        "let x = bvzero(8) in bvadd(x,bvzero(8))",
        "let x = bvzero(8) in bvadd(x,bvzero(256))",
    ] {
        let mut inf = TypeInference::new();
        let outer = Type::bitvec(Type::NatValue(256));
        inf.bind("x".into(), outer.clone());
        let result = inf.infer_and_solve(&parse_kleis(source).unwrap(), None);
        assert_eq!(
            result.is_err(),
            source.contains("256"),
            "{source} {result:?}"
        );
        assert_eq!(inf.context().get("x"), Some(&outer));
    }
}

#[test]
fn typed_quantifier_restores_outer_width() {
    let mut inf = TypeInference::new();
    let outer = Type::bitvec(Type::NatValue(256));
    inf.bind("x".into(), outer.clone());
    for w in [8, 256] {
        let expr = parse_kleis(&format!("∀ x : BitVec(8) . bvult(x,bvzero({w}))")).unwrap();
        assert_eq!(inf.infer_typed(&expr, None).is_ok(), w == 8);
        assert_eq!(inf.context().get("x"), Some(&outer));
    }
}

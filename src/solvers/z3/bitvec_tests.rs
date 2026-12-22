//! TC145: inspect concrete sorts, not just the truth of f(x) = f(x).
use super::*;
use z3::ast::BV;

fn registry(source: &str) -> StructureRegistry {
    let program = crate::kleis_parser::parse_kleis_program(source).unwrap();
    let mut evaluator = Evaluator::new();
    evaluator.load_program(&program).unwrap();
    evaluator.build_registry_internal()
}

fn prove(source: &str) {
    let program = crate::kleis_parser::parse_kleis_program(source).unwrap();
    let mut evaluator = Evaluator::new();
    evaluator.load_program(&program).unwrap();
    let results = evaluator.run_all_examples(&program);
    assert!(!results.is_empty());
    for result in results {
        assert!(result.passed, "{}: {:?}", result.name, result.error);
    }
}

#[test]
fn direct_and_wrapped_operation_domains() {
    prove(
        r#"
        operation directByte : BitVec(256) × BitVec64 → BitVec64
        data IdentityKey = IdentityKey(bits : BitVec(256))
        operation wrappedByte : IdentityKey × BitVec64 → BitVec64
        example "direct" { assert(∀ x : BitVec(256) . directByte(x,bvconst(0,64))=directByte(x,bvconst(0,64))) }
        example "control" { assert(∀ x : BitVec(256) . wrappedByte(IdentityKey(x),bvconst(0,64))=wrappedByte(IdentityKey(x),bvconst(0,64))) }
    "#,
    );
}

#[test]
fn declaration_preserves_exact_domain_range_and_constant_widths() {
    for width in [8, 64, 256] {
        for ty in [
            format!("BitVec({width})"),
            format!("BitVec{width}"),
            format!("BV({width})"),
        ] {
            let registry = registry(&format!(
                "operation trans : {ty} × BitVec64 → {ty}\noperation valKey : {ty}"
            ));
            let mut backend = Z3Backend::new(&registry).unwrap();
            let key = backend
                .kleis_to_z3(&Expression::Object("valKey".into()), &HashMap::new())
                .unwrap();
            assert_eq!(key.get_sort(), Sort::bitvector(width), "{ty}");
            let value = backend
                .translate_operation("trans", &[key, BV::from_u64(0, 64).into()])
                .unwrap();
            assert_eq!(value.get_sort(), Sort::bitvector(width));
            assert_eq!(
                backend.declared_ops["trans"].0,
                [Sort::bitvector(width), Sort::bitvector(64)]
            );
        }
    }
}

#[test]
fn aliases_and_nested_sets_keep_element_sorts() {
    let registry = registry(
        r#"
        type Bits(n) = BitVec(n)
        type Same(T) = T
        type WideKey = Bits(256)
        type KeyAlias = WideKey
        operation groupFor : Same(KeyAlias) → Set(Same(Bits(256)))
    "#,
    );
    let mut backend = Z3Backend::new(&registry).unwrap();
    let result = backend
        .translate_operation("groupFor", &[BV::from_u64(1, 256).into()])
        .unwrap();
    assert_eq!(result.get_sort(), Sort::set(&Sort::bitvector(256)));
}

#[test]
fn aliased_binders_and_fields() {
    prove(
        r#"
        type Bits(n) = BitVec(n)
        type WideKey = Bits(256)
        type ShortKey = BitVec256
        data Parcel = Parcel(bits : Bits(256))
        operation requireKey : BitVec256 → BitVec64
        operation inspectSet : Set(BitVec(256)) → BitVec64
        example "alias" { assert(∀ x : WideKey . requireKey(x)=requireKey(x)) }
        example "field" { assert(∀ x : ShortKey . Parcel(x)=Parcel(x)) }
        example "set" { assert(∀ x : Set(WideKey) . inspectSet(x)=inspectSet(x)) }
        example "exists" { assert(∃ x : WideKey . x=bvconst(0,256)) }
    "#,
    );
}

#[test]
fn define_preserves_width_and_rejects_wrong_domain_and_range() {
    let registry = registry(
        r#"
        type WideKey = BitVec(256)
        define correct(y : WideKey) : BitVec(256) = y
        define wrongArg(y : BitVec(8)) : BitVec8 = y
        define wrongRet(y : BitVec256) : BitVec(8) = y
        define wrongConst : BitVec(8) = bvconst(0,256)
    "#,
    );
    let mut backend = Z3Backend::new(&registry).unwrap();
    let vars = HashMap::from([("x".to_owned(), BV::from_u64(1, 256).into())]);
    let call = |name: &str| Expression::Operation {
        name: name.into(),
        args: vec![Expression::Object("x".into())],
        span: None,
    };
    assert_eq!(
        backend
            .kleis_to_z3(&call("correct"), &vars)
            .unwrap()
            .get_sort(),
        Sort::bitvector(256)
    );
    for (expr, text) in [
        (call("wrongArg"), "argument 1"),
        (call("wrongRet"), "return"),
        (Expression::Object("wrongConst".into()), "return"),
    ] {
        let error = backend.kleis_to_z3(&expr, &vars).unwrap_err();
        assert!(error.contains(text), "{error}");
    }
}

#[test]
fn mismatched_operation_width_returns_an_error_without_panicking() {
    let registry = registry("operation checkedKey : BitVec256 → BitVec64");
    let mut backend = Z3Backend::new(&registry).unwrap();
    let err = backend
        .translate_operation("checkedKey", &[BV::from_u64(0, 8).into()])
        .unwrap_err();
    assert!(err.contains("256") && err.contains("8"), "{err}");
}

#[test]
fn generic_wrappers_keep_distinct_widths_and_match_fields() {
    prove(
        r#"
        data Crate(T) = Crate(bits : T)
        operation inspectBox : Crate(BitVec(256)) → BitVec64
        operation tinyBox : Crate(BitVec8) → BitVec64
        define unbox(y : Crate(BitVec256)) : BitVec256 = match y { Crate(b) => b }
        example "wide" { assert(∀ x : BitVec(256) . inspectBox(Crate(x))=inspectBox(Crate(x))) }
        example "narrow" { assert(∀ x : BitVec8 . tinyBox(Crate(x))=tinyBox(Crate(x))) }
        example "match" { assert(∀ x : BitVec256 . unbox(Crate(x))=x) }
        example "binder" { assert(∀ x : Crate(BitVec256) . inspectBox(x)=inspectBox(x)) }
    "#,
    );
}

#[test]
fn invalid_widths_and_recursive_aliases_fail_before_declaration() {
    let registry = registry("type FirstKey = SecondKey\ntype SecondKey = FirstKey");
    let backend = Z3Backend::new(&registry).unwrap();
    for ty in [
        "BitVec(0)",
        "BV0",
        "BitVec(4294967296)",
        "BitVec4294967296",
        "BitVec(n)",
        "FirstKey",
    ] {
        let ty = crate::kleis_parser::parse_type_expr(ty).unwrap();
        assert!(backend.type_expr_to_sort(&ty).is_err(), "{ty}");
    }
}

#[test]
fn set_membership_and_repeated_alias_arguments() {
    prove(
        r#"
        type Same(T) = T
        operation groupFor : Same(Same(BitVec256)) → Set(BitVec(256))
        example "member" { assert(∀ x : BitVec256 . member(x,groupFor(x))=member(x,groupFor(x))) }
    "#,
    );
}

#[test]
fn wrong_operation_arity_does_not_reach_z3() {
    let registry = registry("operation unaryKey : BitVec256 → BitVec8");
    let mut backend = Z3Backend::new(&registry).unwrap();
    assert!(
        backend
            .translate_operation("unaryKey", &[])
            .unwrap_err()
            .contains("arity")
    );
}

#[test]
fn quantified_mismatch_keeps_the_translation_diagnostic() {
    let source = r#"
        define small(y : BitVec8) : BitVec8 = y
        example "mismatch" { assert(∀ x : BitVec256 . small(x)=small(x)) }
    "#;
    let program = crate::kleis_parser::parse_kleis_program(source).unwrap();
    let mut evaluator = Evaluator::new();
    evaluator.load_program(&program).unwrap();
    let results = evaluator.run_all_examples(&program);
    let msg = results[0].error.as_deref().unwrap();
    assert!(
        !results[0].passed
            && msg.contains("argument 1")
            && msg.contains("256")
            && msg.contains("8"),
        "{msg}"
    );
}

#[test]
fn lambda_and_structure_elements_preserve_aliased_widths() {
    let registry = registry("type KeyBits = BitVec(256)");
    let mut backend = Z3Backend::new(&registry).unwrap();
    let lambda = Expression::lambda(
        vec![crate::ast::LambdaParam {
            name: "x".into(),
            type_annotation: Some("KeyBits".into()),
        }],
        Expression::Object("x".into()),
    );
    assert_eq!(
        backend
            .kleis_to_z3(&lambda, &HashMap::new())
            .unwrap()
            .get_sort(),
        Sort::bitvector(256)
    );
    let ty = TypeExpr::Named("KeyBits".into());
    backend.load_identity_element("outer", &ty);
    backend.current_structure_scope = Some("Keys".into());
    backend.load_identity_element("inner", &ty);
    assert_eq!(
        backend.identity_elements["outer"].get_sort(),
        Sort::bitvector(256)
    );
    assert_eq!(
        backend.structure_elements["Keys"]["inner"].get_sort(),
        Sort::bitvector(256)
    );
}

#[test]
fn mixed_define_arguments_respect_shadowing() {
    prove(
        r#"
        define choose(y : BitVec256, other) : BitVec256 = let other = y in other
        define relay(y : BitVec(256)) : BitVec256 = choose(choose(y,y),y)
        example "nested calls" { assert(∀ x : BitVec256 . relay(x)=x) }
    "#,
    );
}

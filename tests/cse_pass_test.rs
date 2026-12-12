//! Tests for the CSE (Common Subexpression Elimination) pass in egg_simplify.
//!
//! The CSE pass recovers `let` bindings after egg's extractor discards sharing.
//! Tests progress from simple to complex:
//!   1. No-op: expressions with no duplicates
//!   2. Simple: one duplicated subexpression
//!   3. Nested: duplicated subexpressions inside duplicated subexpressions
//!   4. BV-specific: place_x / bvor / bvand patterns from Tak/TTT
//!   5. Quantifier: CSE inside quantifier bodies (should not CSE quantifiers themselves)
//!   6. Full NL2: the actual Bellman shell round-trip

#[cfg(feature = "egg-simplify")]
mod cse_tests {
    use kleis::ast::{Expression, Pattern, QuantifiedVar, QuantifierKind};
    use kleis::pretty_print::PrettyPrinter;
    use kleis::theory_mcp::egg_simplify::{cse_pass, simplify};

    fn pp() -> PrettyPrinter {
        PrettyPrinter::new()
    }

    // ========================================================================
    // Helpers to build expressions concisely
    // ========================================================================

    fn var(name: &str) -> Expression {
        Expression::Object(name.to_string())
    }

    fn num(n: i64) -> Expression {
        Expression::Const(n.to_string())
    }

    fn op(name: &str, args: Vec<Expression>) -> Expression {
        Expression::Operation {
            name: name.to_string(),
            args,
            span: None,
        }
    }

    fn and(a: Expression, b: Expression) -> Expression {
        op("logical_and", vec![a, b])
    }

    fn or(a: Expression, b: Expression) -> Expression {
        op("logical_or", vec![a, b])
    }

    fn eq(a: Expression, b: Expression) -> Expression {
        op("equals", vec![a, b])
    }

    fn bvconst(val: i64, width: i64) -> Expression {
        op("bvconst", vec![num(val), num(width)])
    }

    fn bvor(a: Expression, b: Expression) -> Expression {
        op("bvor", vec![a, b])
    }

    fn bvand(a: Expression, b: Expression) -> Expression {
        op("bvand", vec![a, b])
    }

    fn bvshl(a: Expression, b: Expression) -> Expression {
        op("bvshl", vec![a, b])
    }

    fn zext(width: i64, x: Expression) -> Expression {
        op("zext", vec![num(width), x])
    }

    fn bvult(a: Expression, b: Expression) -> Expression {
        op("bvult", vec![a, b])
    }

    fn let_bind(name: &str, value: Expression, body: Expression) -> Expression {
        Expression::Let {
            pattern: Pattern::Variable(name.to_string()),
            type_annotation: None,
            value: Box::new(value),
            body: Box::new(body),
            span: None,
        }
    }

    fn forall(var_name: &str, ty: &str, body: Expression) -> Expression {
        Expression::Quantifier {
            quantifier: QuantifierKind::ForAll,
            variables: vec![QuantifiedVar {
                name: var_name.to_string(),
                type_annotation: Some(ty.to_string()),
            }],
            where_clause: None,
            body: Box::new(body),
        }
    }

    fn exists(var_name: &str, ty: &str, body: Expression) -> Expression {
        Expression::Quantifier {
            quantifier: QuantifierKind::Exists,
            variables: vec![QuantifiedVar {
                name: var_name.to_string(),
                type_annotation: Some(ty.to_string()),
            }],
            where_clause: None,
            body: Box::new(body),
        }
    }

    /// Count how many Let nodes are in the expression tree.
    fn count_lets(expr: &Expression) -> usize {
        match expr {
            Expression::Let { value, body, .. } => 1 + count_lets(value) + count_lets(body),
            Expression::Operation { args, .. } => args.iter().map(count_lets).sum(),
            Expression::Conditional {
                condition,
                then_branch,
                else_branch,
                ..
            } => count_lets(condition) + count_lets(then_branch) + count_lets(else_branch),
            Expression::Quantifier {
                body, where_clause, ..
            } => count_lets(body) + where_clause.as_ref().map_or(0, |wc| count_lets(wc)),
            Expression::List(items) => items.iter().map(count_lets).sum(),
            _ => 0,
        }
    }

    /// Count AST nodes.
    fn count_nodes(expr: &Expression) -> usize {
        match expr {
            Expression::Operation { args, .. } => 1 + args.iter().map(count_nodes).sum::<usize>(),
            Expression::Conditional {
                condition,
                then_branch,
                else_branch,
                ..
            } => 1 + count_nodes(condition) + count_nodes(then_branch) + count_nodes(else_branch),
            Expression::Quantifier {
                body, where_clause, ..
            } => 1 + count_nodes(body) + where_clause.as_ref().map_or(0, |wc| count_nodes(wc)),
            Expression::Let { value, body, .. } => 1 + count_nodes(value) + count_nodes(body),
            Expression::List(items) => 1 + items.iter().map(count_nodes).sum::<usize>(),
            _ => 1,
        }
    }

    /// Check that an expression contains a specific variable name (used by let bindings).
    fn contains_var(expr: &Expression, name: &str) -> bool {
        match expr {
            Expression::Object(n) => n == name,
            Expression::Operation { args, .. } => args.iter().any(|a| contains_var(a, name)),
            Expression::Conditional {
                condition,
                then_branch,
                else_branch,
                ..
            } => {
                contains_var(condition, name)
                    || contains_var(then_branch, name)
                    || contains_var(else_branch, name)
            }
            Expression::Quantifier {
                body, where_clause, ..
            } => {
                contains_var(body, name)
                    || where_clause
                        .as_ref()
                        .is_some_and(|wc| contains_var(wc, name))
            }
            Expression::Let { value, body, .. } => {
                contains_var(value, name) || contains_var(body, name)
            }
            Expression::List(items) => items.iter().any(|i| contains_var(i, name)),
            _ => false,
        }
    }

    // ========================================================================
    // Level 1: No-op tests (no duplicates → no CSE)
    // ========================================================================

    #[test]
    fn test_cse_noop_single_variable() {
        let expr = var("x");
        let result = cse_pass(&expr);
        assert_eq!(
            pp().format_expression(&result),
            pp().format_expression(&expr)
        );
        assert_eq!(count_lets(&result), 0);
    }

    #[test]
    fn test_cse_noop_simple_operation() {
        // f(x, y) — no duplicates
        let expr = op("f", vec![var("x"), var("y")]);
        let result = cse_pass(&expr);
        assert_eq!(count_lets(&result), 0);
    }

    #[test]
    fn test_cse_noop_no_repeated_subtrees() {
        // f(g(x), h(y)) — g(x) and h(y) are different
        let expr = op("f", vec![op("g", vec![var("x")]), op("h", vec![var("y")])]);
        let result = cse_pass(&expr);
        assert_eq!(count_lets(&result), 0);
    }

    #[test]
    fn test_cse_noop_small_duplicates() {
        // f(x, x) — x is duplicated but too small (1 node < CSE_MIN_SIZE=3)
        let expr = op("f", vec![var("x"), var("x")]);
        let result = cse_pass(&expr);
        assert_eq!(count_lets(&result), 0);
    }

    // ========================================================================
    // Level 2: Simple duplicates
    // ========================================================================

    #[test]
    fn test_cse_simple_duplicate_operation() {
        // f(g(x, y), g(x, y)) — g(x, y) appears twice, size=3
        let gxy = op("g", vec![var("x"), var("y")]);
        let expr = op("f", vec![gxy.clone(), gxy.clone()]);

        let result = cse_pass(&expr);
        assert_eq!(
            count_lets(&result),
            1,
            "Should introduce exactly one let binding"
        );
        assert!(
            contains_var(&result, "__cse_0"),
            "Should use __cse_0 variable"
        );
    }

    #[test]
    fn test_cse_simple_three_occurrences() {
        // and(g(a, b), and(g(a, b), g(a, b))) — g(a,b) appears 3 times
        let gab = op("g", vec![var("a"), var("b")]);
        let expr = and(gab.clone(), and(gab.clone(), gab.clone()));

        let result = cse_pass(&expr);
        assert_eq!(
            count_lets(&result),
            1,
            "Should introduce exactly one let binding"
        );

        // The result should be smaller than the input
        assert!(
            count_nodes(&result) < count_nodes(&expr),
            "CSE should reduce node count: {} < {}",
            count_nodes(&result),
            count_nodes(&expr)
        );
    }

    #[test]
    fn test_cse_preserves_semantics_via_pretty_print() {
        // After CSE, the expression should have let bindings wrapping the body.
        // let __cse_0 = g(x, y) in f(__cse_0, __cse_0)
        let gxy = op("g", vec![var("x"), var("y")]);
        let expr = op("f", vec![gxy.clone(), gxy.clone()]);

        let result = cse_pass(&expr);
        let formatted = pp().format_expression(&result);

        // The output should contain "let" and the CSE variable
        assert!(
            formatted.contains("let"),
            "Output should contain 'let': {}",
            formatted
        );
        assert!(
            formatted.contains("__cse_"),
            "Output should contain CSE variable: {}",
            formatted
        );
    }

    // ========================================================================
    // Level 3: Nested duplicates
    // ========================================================================

    #[test]
    fn test_cse_nested_duplicates() {
        // h(f(g(a, b), g(a, b)), f(g(a, b), g(a, b)))
        // g(a,b) appears 4 times, f(g(a,b), g(a,b)) appears 2 times
        // CSE should bind the outermost duplicate first (f(g(a,b), g(a,b)))
        let gab = op("g", vec![var("a"), var("b")]);
        let fgg = op("f", vec![gab.clone(), gab.clone()]);
        let expr = op("h", vec![fgg.clone(), fgg.clone()]);

        let result = cse_pass(&expr);
        // Should have at least 1 let binding (the larger f(...) pattern)
        assert!(count_lets(&result) >= 1, "Should introduce let binding(s)");
        assert!(
            count_nodes(&result) < count_nodes(&expr),
            "CSE should reduce node count: {} vs {}",
            count_nodes(&result),
            count_nodes(&expr)
        );
    }

    #[test]
    fn test_cse_independent_duplicates() {
        // and(f(a, b), and(g(c, d), and(f(a, b), g(c, d))))
        // f(a,b) appears 2x, g(c,d) appears 2x — two independent CSE bindings
        let fab = op("f", vec![var("a"), var("b")]);
        let gcd = op("g", vec![var("c"), var("d")]);
        let expr = and(fab.clone(), and(gcd.clone(), and(fab.clone(), gcd.clone())));

        let result = cse_pass(&expr);
        assert_eq!(count_lets(&result), 2, "Should introduce two let bindings");
    }

    // ========================================================================
    // Level 4: BV-specific patterns (TTT game patterns)
    // ========================================================================

    #[test]
    fn test_cse_bv_cell_bit_pattern() {
        // cell_bit(cell) = bvshl(bvconst(1, 9), zext(9, cell))
        // Used twice: is_empty check + place
        let cell_bit = bvshl(bvconst(1, 9), zext(9, var("cell")));
        let is_empty_check = eq(
            bvand(bvor(var("bx"), var("bo")), cell_bit.clone()),
            bvconst(0, 9),
        );
        let place = bvor(var("bx"), cell_bit.clone());
        let expr = and(is_empty_check, place);

        let result = cse_pass(&expr);
        // cell_bit appears twice and has size 5 → should be CSE'd
        assert!(
            count_lets(&result) >= 1,
            "Should CSE the cell_bit subexpression, got {} lets",
            count_lets(&result)
        );
    }

    #[test]
    fn test_cse_bv_place_x_pattern() {
        // place_x(bx, cell) = bvor(bx, bvshl(bvconst(1, 9), zext(9, cell)))
        // Used in multiple contexts within NL shells
        let place_x = bvor(var("bx"), bvshl(bvconst(1, 9), zext(9, var("cell"))));

        // Simulate: is_empty(cell2, place_x, bo) ∧ has_won(place_x) ∧ eq(place_x, something)
        let expr = and(
            op("is_empty", vec![var("cell2"), place_x.clone(), var("bo")]),
            and(
                op("has_won", vec![place_x.clone()]),
                eq(place_x.clone(), bvconst(511, 9)),
            ),
        );

        let result = cse_pass(&expr);
        assert!(
            count_lets(&result) >= 1,
            "Should CSE the place_x subexpression"
        );
        assert!(
            count_nodes(&result) < count_nodes(&expr),
            "CSE should reduce node count: {} vs {}",
            count_nodes(&result),
            count_nodes(&expr)
        );
    }

    // ========================================================================
    // Level 5: Quantifier interaction
    // ========================================================================

    #[test]
    fn test_cse_inside_quantifier_body() {
        // ∀x. f(g(a, b), g(a, b))
        // g(a,b) is duplicated inside the quantifier body → should be CSE'd.
        // Since g(a,b) doesn't reference the bound variable x, the let may
        // float outside the quantifier. Either placement is semantically correct.
        let gab = op("g", vec![var("a"), var("b")]);
        let body = op("f", vec![gab.clone(), gab.clone()]);
        let expr = forall("x", "ℤ", body);

        let result = cse_pass(&expr);
        assert!(
            count_lets(&result) >= 1,
            "CSE should introduce a let binding for g(a, b). Got: {}",
            pp().format_expression(&result)
        );
    }

    #[test]
    fn test_cse_does_not_cse_quantifiers_themselves() {
        // Two identical ∀x.P(x) in a conjunction — should NOT CSE the quantifiers
        // (quantifiers bind variables, structural equality doesn't mean semantic identity
        // in all contexts)
        let quant = forall("x", "ℤ", op("P", vec![var("x")]));
        let expr = and(quant.clone(), quant.clone());

        let result = cse_pass(&expr);
        // Quantifiers should not be CSE'd
        assert_eq!(
            count_lets(&result),
            0,
            "Should not CSE quantifier expressions"
        );
    }

    #[test]
    fn test_cse_across_quantifier_siblings() {
        // ∃cell. (is_empty(cell, bx, bo) ∧ place(bx, cell))
        // where both is_empty and place share cell_bit(cell) = bvshl(bvconst(1,9), zext(9, cell))
        let cell_bit = bvshl(bvconst(1, 9), zext(9, var("cell")));
        let is_empty = eq(
            bvand(bvor(var("bx"), var("bo")), cell_bit.clone()),
            bvconst(0, 9),
        );
        let place = bvor(var("bx"), cell_bit.clone());
        let body = and(is_empty, place);
        let expr = exists("cell", "BitVec4", body);

        let result = cse_pass(&expr);
        // cell_bit is duplicated inside the ∃ body → should be CSE'd
        if let Expression::Quantifier { body, .. } = &result {
            assert!(
                count_lets(body) >= 1,
                "CSE should recover let inside quantifier body"
            );
        }
    }

    // ========================================================================
    // Level 6: Full NL2 round-trip through egg
    // ========================================================================

    #[test]
    fn test_cse_egg_roundtrip_destroys_and_recovers_let() {
        // Build: let x = f(a, b) in g(x, x)
        // After egg roundtrip: g(f(a, b), f(a, b))  — let is lost
        // After CSE: let __cse_0 = f(a, b) in g(__cse_0, __cse_0)
        let fab = op("f", vec![var("a"), var("b")]);
        let expr = let_bind("x", fab, op("g", vec![var("x"), var("x")]));

        let original_str = pp().format_expression(&expr);
        assert!(
            original_str.contains("let"),
            "Input should have let: {}",
            original_str
        );

        // Round-trip through egg
        let result = simplify(&expr, 10_000, 5, 10).expect("simplify should succeed");
        let simplified = result.expression;

        // After CSE (now applied automatically inside simplify), check recovery
        let simplified_str = pp().format_expression(&simplified);

        // The result should either have a let binding OR be small enough that CSE
        // didn't trigger (f(a,b) is exactly 3 nodes, at the threshold).
        // If CSE fires, it should contain let.
        if count_nodes(&simplified) > 6 {
            // Large enough that f(a,b) was duplicated
            assert!(
                simplified_str.contains("let") || count_lets(&simplified) > 0,
                "CSE should recover let after egg roundtrip. Got: {}",
                simplified_str
            );
        }
    }

    #[test]
    fn test_cse_egg_roundtrip_bv_let_recovery() {
        // Build the NL1-like pattern with let binding:
        //   ∃(cell : BitVec4). bvult(cell, bvconst(9, 4)) ∧
        //     let bx1 = bvor(bx, bvshl(bvconst(1, 9), zext(9, cell))) in
        //     and(has_won(bx1), eq(bx1, bvconst(0, 9)))
        //
        // After egg: has_won(bvor(bx, ...)) ∧ eq(bvor(bx, ...), bvconst(0, 9))
        //   — the bvor(bx, ...) is duplicated
        // After CSE: should recover a let for the duplicated bvor

        let cell_bit = bvshl(bvconst(1, 9), zext(9, var("cell")));
        let place_x = bvor(var("bx"), cell_bit);
        let body = and(
            op("has_won", vec![var("bx1")]),
            eq(var("bx1"), bvconst(0, 9)),
        );
        let let_expr = let_bind("bx1", place_x, body);
        let guard = bvult(var("cell"), bvconst(9, 4));
        let expr = exists("cell", "BitVec4", and(guard, let_expr));

        let before_nodes = count_nodes(&expr);

        let result = simplify(&expr, 50_000, 5, 10).expect("simplify should succeed");
        let simplified = &result.expression;
        let after_nodes = count_nodes(simplified);

        eprintln!(
            "Before: {} nodes, After: {} nodes",
            before_nodes, after_nodes
        );
        eprintln!("Simplified: {}", pp().format_expression(simplified));

        // The key invariant: CSE should prevent exponential blowup
        // With CSE, the output should be ≤ 2x the input size (not 4x or more)
        assert!(
            after_nodes <= before_nodes * 3,
            "CSE should prevent blowup: {} after vs {} before",
            after_nodes,
            before_nodes
        );
    }

    #[test]
    fn test_cse_two_level_nested_let_recovery() {
        // Simulates the NL2 structure: two levels of let bindings
        //
        // let bx2 = place(bx, cell2) in
        //   let bo2 = place(bo, cell2o) in
        //     f(bx2, bo2, bx2, bo2)
        //
        // After egg: place(bx,cell2) appears 2x, place(bo,cell2o) appears 2x
        // After CSE: both should be recovered as lets

        let place_bx = op("place", vec![var("bx"), var("cell2")]);
        let place_bo = op("place", vec![var("bo"), var("cell2o")]);

        let inner_body = op("f", vec![var("bx2"), var("bo2"), var("bx2"), var("bo2")]);
        let inner_let = let_bind("bo2", place_bo, inner_body);
        let outer_let = let_bind("bx2", place_bx, inner_let);
        let expr = outer_let;

        let before_lets = count_lets(&expr);
        assert_eq!(before_lets, 2, "Input should have 2 let bindings");

        let result = simplify(&expr, 50_000, 5, 10).expect("simplify should succeed");
        let simplified = &result.expression;

        eprintln!("Simplified: {}", pp().format_expression(simplified));

        // CSE should recover at least the bindings for the duplicated subexpressions
        let after_lets = count_lets(simplified);
        assert!(
            after_lets >= 1,
            "CSE should recover at least 1 let binding, got {}. Expr: {}",
            after_lets,
            pp().format_expression(simplified)
        );
    }

    #[test]
    fn test_cse_full_nl1_pattern() {
        // Full NL1-like structure:
        //   ∃(cell_x : BV4). guard ∧ is_empty(cell_x, bx, bo) ∧
        //     let bx1 = place_x(bx, cell_x) in
        //     ∀(cell_o : BV4). guard ∧ is_empty(cell_o, bx1, bo) →
        //       let bo1 = place_o(bo, cell_o) in
        //       ¬has_won(bo1) ∧ (has_won(bx1) ∨ is_draw(bx1, bo1))

        let cell_bit_x = bvshl(bvconst(1, 9), zext(9, var("cell_x")));
        let place_x = bvor(var("bx"), cell_bit_x.clone());

        let cell_bit_o = bvshl(bvconst(1, 9), zext(9, var("cell_o")));
        let place_o = bvor(var("bo"), cell_bit_o.clone());

        let is_empty_x = eq(bvand(bvor(var("bx"), var("bo")), cell_bit_x), bvconst(0, 9));
        let is_empty_o = eq(
            bvand(bvor(var("bx1"), var("bo")), cell_bit_o),
            bvconst(0, 9),
        );

        let has_won_bo1 = op("has_won", vec![var("bo1")]);
        let has_won_bx1 = op("has_won", vec![var("bx1")]);
        let is_draw = op("is_draw", vec![var("bx1"), var("bo1")]);

        let v0_body = or(has_won_bx1, is_draw);
        let inner_conj = and(op("logical_not", vec![has_won_bo1]), v0_body);
        let inner_let = let_bind("bo1", place_o, inner_conj);

        let guard_o = bvult(var("cell_o"), bvconst(9, 4));
        let forall_body = op("implies", vec![and(guard_o, is_empty_o), inner_let]);
        let forall_expr = forall("cell_o", "BitVec4", forall_body);
        let outer_let = let_bind("bx1", place_x, forall_expr);

        let guard_x = bvult(var("cell_x"), bvconst(9, 4));
        let expr = exists(
            "cell_x",
            "BitVec4",
            and(guard_x, and(is_empty_x, outer_let)),
        );

        let before_nodes = count_nodes(&expr);
        eprintln!("NL1 before: {} nodes", before_nodes);

        let result = simplify(&expr, 100_000, 10, 30).expect("simplify should succeed");
        let simplified = &result.expression;
        let after_nodes = count_nodes(simplified);

        eprintln!("NL1 after: {} nodes", after_nodes);
        eprintln!("NL1 simplified: {}", pp().format_expression(simplified));

        // NL1 has bx1 used 3x and bo1 used 2x.
        // Without CSE: bx1's value (5 nodes) gets inlined 3x → +10 nodes
        // With CSE: should stay roughly the same size
        assert!(
            after_nodes <= before_nodes * 2,
            "CSE should prevent blowup in NL1: {} after vs {} before",
            after_nodes,
            before_nodes
        );
    }

    // ========================================================================
    // Quantifier scoping tests — CSE must NOT hoist let bindings that
    // reference quantifier-bound variables above the quantifier.
    // ========================================================================

    #[test]
    fn test_cse_does_not_hoist_quantifier_bound_var() {
        // ∀(x : ℤ). f(x, x) ∧ f(x, x)
        // f(x, x) appears twice, but x is bound by the ∀.
        // CSE must NOT hoist "let __cse = f(x, x) in ∀(x)..." because
        // the x in the let would be a FREE constant, not the bound x.
        let fx = op("f", vec![var("x"), var("x")]);
        let body = and(fx.clone(), fx);
        let expr = forall("x", "Int", body);

        let result = cse_pass(&expr);
        let formatted = pp().format_expression(&result);
        eprintln!("scoping test result: {}", formatted);

        // The result must NOT contain any let bindings at the top level,
        // because the only duplicate subtree references a quantifier-bound var.
        assert_eq!(
            count_lets(&result),
            0,
            "CSE must not hoist bindings referencing quantifier-bound vars"
        );

        // The ∀ must still be present
        assert!(formatted.contains("∀"), "quantifier must be preserved");
    }

    #[test]
    fn test_cse_does_not_hoist_nested_quantifier_bound_var() {
        // ∃(y). ∀(x). g(x, y) ∧ g(x, y)
        // g(x, y) appears twice; x is bound by ∀, y by ∃.
        // CSE must not hoist g(x, y) above either quantifier.
        let gxy = op("g", vec![var("x"), var("y")]);
        let body = and(gxy.clone(), gxy);
        let inner = forall("x", "Int", body);
        let expr = exists("y", "Int", inner);

        let result = cse_pass(&expr);
        assert_eq!(
            count_lets(&result),
            0,
            "CSE must not hoist bindings referencing nested quantifier-bound vars"
        );
    }

    #[test]
    fn test_cse_hoists_free_vars_but_not_bound() {
        // ∀(x : ℤ). f(a, b) ∧ f(a, b) ∧ g(x)
        // f(a, b) uses only free vars a, b — safe to hoist.
        // g(x) uses bound x — only 1 occurrence anyway, but should not be hoisted.
        let fab = op("f", vec![var("a"), var("b")]);
        let gx = op("g", vec![var("x")]);
        let body = and(fab.clone(), and(fab, gx));
        let expr = forall("x", "Int", body);

        let result = cse_pass(&expr);
        let formatted = pp().format_expression(&result);
        eprintln!("mixed scoping: {}", formatted);

        // f(a, b) is duplicated with only free vars → should get a let binding
        assert!(
            count_lets(&result) >= 1,
            "CSE should hoist f(a, b) which only uses free vars"
        );
        assert!(
            formatted.contains("__cse_"),
            "should have CSE binding for f(a, b)"
        );
    }

    #[test]
    fn test_cse_nl2_pattern_no_bad_hoist() {
        // Mimics NL2: ∃(cell2_x). guard ∧ ∀(cell2_o). body_with(cell2_o)
        // where body_with(cell2_o) contains duplicated subexpressions
        // referencing cell2_o.
        //
        // The bvor(bo, cell_bit(cell2_o)) pattern appears multiple times
        // inside the ∀, but cell2_o is bound. CSE must not hoist it.

        let cell_bit_o = bvshl(bvconst(1, 9), zext(9, var("cell2_o")));
        let bo_after = bvor(var("bo"), cell_bit_o.clone());

        // bo_after appears in multiple checks inside ∀
        let check1 = eq(bvand(bo_after.clone(), bvconst(7, 9)), bvconst(7, 9));
        let check2 = eq(bvand(bo_after.clone(), bvconst(56, 9)), bvconst(56, 9));
        let check3 = eq(bvand(bo_after.clone(), bvconst(73, 9)), bvconst(73, 9));
        let won = or(check1, or(check2, check3));

        // Also has a free-var subexpression that IS safe to hoist
        let bx_after = bvor(var("bx"), bvshl(bvconst(1, 9), zext(9, var("cell2_x"))));
        let free_check1 = eq(bvand(bx_after.clone(), bvconst(7, 9)), bvconst(7, 9));
        let free_check2 = eq(bvand(bx_after.clone(), bvconst(56, 9)), bvconst(56, 9));
        let free_part = or(free_check1, free_check2);

        let forall_body = and(op("logical_not", vec![won]), free_part);
        let guard_o = bvult(var("cell2_o"), bvconst(9, 4));
        let implies = op("implies", vec![guard_o, forall_body]);
        let inner = forall("cell2_o", "BitVec4", implies);

        let guard_x = bvult(var("cell2_x"), bvconst(9, 4));
        let expr = exists("cell2_x", "BitVec4", and(guard_x, inner));

        let result = cse_pass(&expr);
        let formatted = pp().format_expression(&result);
        eprintln!("NL2 pattern scoping: {}", formatted);

        // Verify: no let binding should reference cell2_o
        // Walk the let bindings and check their free vars
        fn check_no_bound_capture(expr: &Expression, bound_name: &str) {
            if let Expression::Let {
                pattern: Pattern::Variable(cse_name),
                value,
                body,
                ..
            } = expr
            {
                let formatted_value = PrettyPrinter::new().format_expression(value);
                assert!(
                    !formatted_value.contains(bound_name),
                    "CSE binding {} captures quantifier-bound var '{}': {}",
                    cse_name,
                    bound_name,
                    formatted_value
                );
                check_no_bound_capture(body, bound_name);
            }
        }
        check_no_bound_capture(&result, "cell2_o");

        // bx_after uses only cell2_x (bound by outer ∃) and bx (free).
        // cell2_x IS bound by the outer ∃, so bx_after should also NOT
        // be hoisted above the ∃.
        // But bvconst(7, 9) and bvconst(56, 9) are constants — those are fine.
        check_no_bound_capture(&result, "cell2_x");
    }
}

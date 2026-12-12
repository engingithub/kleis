//! Integration tests: BitVector evaluation correctness through Z3
//!
//! These tests verify that BV operations translate correctly to Z3 and produce
//! the expected results. They exercise the exact patterns used in TTT/Tak4
//! Bellman-Krylov K-shells: bvconst equality, bvand/bvor masking, covers_mask,
//! has_won, and full K1 with existential witness extraction.
//!
//! The root bug: `bvconst(7,9) = bvconst(7,9)` was returning false because
//! the Kleis evaluator's `values_equal` doesn't handle Operation nodes.
//! These tests ensure Z3 sees the formulas correctly regardless.

#[cfg(feature = "axiom-verification")]
mod bv_evaluation {
    use kleis::ast::{Expression, QuantifiedVar, QuantifierKind};
    use kleis::solvers::SolverBackend;
    use kleis::solvers::backend::SatisfiabilityResult;
    use kleis::solvers::z3::backend::Z3Backend;
    use kleis::structure_registry::StructureRegistry;

    // ===== AST Construction Helpers =====

    fn op(name: &str, args: Vec<Expression>) -> Expression {
        Expression::Operation {
            name: name.to_string(),
            args,
            span: None,
        }
    }

    fn c(val: &str) -> Expression {
        Expression::Const(val.to_string())
    }

    fn var(name: &str) -> Expression {
        Expression::Object(name.to_string())
    }

    fn bvconst(val: i64, width: u32) -> Expression {
        op("bvconst", vec![c(&val.to_string()), c(&width.to_string())])
    }

    fn bvand(a: Expression, b: Expression) -> Expression {
        op("bvand", vec![a, b])
    }

    fn bvor(a: Expression, b: Expression) -> Expression {
        op("bvor", vec![a, b])
    }

    fn bvshl(a: Expression, b: Expression) -> Expression {
        op("bvshl", vec![a, b])
    }

    fn zext(target_width: u32, x: Expression) -> Expression {
        op("zext", vec![c(&target_width.to_string()), x])
    }

    fn bvult(a: Expression, b: Expression) -> Expression {
        op("bvult", vec![a, b])
    }

    fn eq(a: Expression, b: Expression) -> Expression {
        op("equals", vec![a, b])
    }

    fn neq(a: Expression, b: Expression) -> Expression {
        op("not_equals", vec![a, b])
    }

    fn and(a: Expression, b: Expression) -> Expression {
        op("and", vec![a, b])
    }

    fn or(a: Expression, b: Expression) -> Expression {
        op("or", vec![a, b])
    }

    fn not(a: Expression) -> Expression {
        op("not", vec![a])
    }

    fn exists(name: &str, ty: &str, body: Expression) -> Expression {
        Expression::Quantifier {
            quantifier: QuantifierKind::Exists,
            variables: vec![QuantifiedVar {
                name: name.to_string(),
                type_annotation: Some(ty.to_string()),
            }],
            body: Box::new(body),
            where_clause: None,
        }
    }

    fn assert_sat_expr(expr: &Expression, msg: &str) {
        let registry = StructureRegistry::new();
        let mut backend = Z3Backend::new(&registry).unwrap();
        let result = backend.check_satisfiability(expr);
        assert!(result.is_ok(), "{}: error {:?}", msg, result);
        assert!(
            matches!(result.unwrap(), SatisfiabilityResult::Satisfiable { .. }),
            "{}: expected SAT",
            msg
        );
    }

    fn assert_unsat_expr(expr: &Expression, msg: &str) {
        let registry = StructureRegistry::new();
        let mut backend = Z3Backend::new(&registry).unwrap();
        let result = backend.check_satisfiability(expr);
        assert!(result.is_ok(), "{}: error {:?}", msg, result);
        assert!(
            matches!(result.unwrap(), SatisfiabilityResult::Unsatisfiable),
            "{}: expected UNSAT",
            msg
        );
    }

    // =========================================================================
    // SECTION 1: BV Literal Equality
    // The root bug: bvconst(7,9) = bvconst(7,9) must be true
    // =========================================================================

    #[test]
    fn test_bvconst_self_equality() {
        // ∃(dummy : BV9). bvconst(7,9) = bvconst(7,9)
        let expr = exists("dummy", "BitVec9", eq(bvconst(7, 9), bvconst(7, 9)));
        assert_sat_expr(&expr, "bvconst(7,9) = bvconst(7,9)");
    }

    #[test]
    fn test_bvconst_zero_equality() {
        let expr = exists("dummy", "BitVec9", eq(bvconst(0, 9), bvconst(0, 9)));
        assert_sat_expr(&expr, "bvconst(0,9) = bvconst(0,9)");
    }

    #[test]
    fn test_bvconst_inequality() {
        // ∃(dummy : BV9). bvconst(7,9) = bvconst(3,9) — should be UNSAT
        let expr = exists("dummy", "BitVec9", eq(bvconst(7, 9), bvconst(3, 9)));
        assert_unsat_expr(&expr, "bvconst(7,9) != bvconst(3,9)");
    }

    #[test]
    fn test_bvconst_different_values_neq() {
        let expr = exists("dummy", "BitVec9", neq(bvconst(7, 9), bvconst(3, 9)));
        assert_sat_expr(&expr, "bvconst(7,9) ≠ bvconst(3,9)");
    }

    // =========================================================================
    // SECTION 2: BV Operations — Concrete Reduction
    // bvand(bvconst(7,9), bvconst(7,9)) = bvconst(7,9)
    // =========================================================================

    #[test]
    fn test_bvand_idempotent() {
        // bvand(7, 7) = 7
        let expr = exists(
            "dummy",
            "BitVec9",
            eq(bvand(bvconst(7, 9), bvconst(7, 9)), bvconst(7, 9)),
        );
        assert_sat_expr(&expr, "bvand(7,7) = 7");
    }

    #[test]
    fn test_bvand_masking() {
        // bvand(0b111_000_000, 0b111) = 0  (448 & 7 = 0)
        let expr = exists(
            "dummy",
            "BitVec9",
            eq(bvand(bvconst(448, 9), bvconst(7, 9)), bvconst(0, 9)),
        );
        assert_sat_expr(&expr, "bvand(448,7) = 0");
    }

    #[test]
    fn test_bvor_union() {
        // bvor(3, 4) = 7  (0b011 | 0b100 = 0b111)
        let expr = exists(
            "dummy",
            "BitVec9",
            eq(bvor(bvconst(3, 9), bvconst(4, 9)), bvconst(7, 9)),
        );
        assert_sat_expr(&expr, "bvor(3,4) = 7");
    }

    #[test]
    fn test_bvor_incorrect_result_unsat() {
        // bvor(3, 4) = 6 — should be UNSAT (correct answer is 7)
        let expr = exists(
            "dummy",
            "BitVec9",
            eq(bvor(bvconst(3, 9), bvconst(4, 9)), bvconst(6, 9)),
        );
        assert_unsat_expr(&expr, "bvor(3,4) ≠ 6");
    }

    #[test]
    fn test_bvshl_basic() {
        // bvshl(1, 3) = 8  (1 << 3 = 8)
        let expr = exists(
            "dummy",
            "BitVec9",
            eq(bvshl(bvconst(1, 9), bvconst(3, 9)), bvconst(8, 9)),
        );
        assert_sat_expr(&expr, "bvshl(1,3) = 8");
    }

    // =========================================================================
    // SECTION 3: covers_mask Pattern
    // covers_mask(board, mask) ≡ bvand(board, mask) = mask
    // This is the core of has_won
    // =========================================================================

    #[test]
    fn test_covers_mask_true_case() {
        // Board = 7 (0b000000111), mask = 7 → bvand(7,7) = 7 → TRUE
        let expr = exists(
            "dummy",
            "BitVec9",
            eq(bvand(bvconst(7, 9), bvconst(7, 9)), bvconst(7, 9)),
        );
        assert_sat_expr(&expr, "covers_mask(7, 7) = true");
    }

    #[test]
    fn test_covers_mask_false_case() {
        // Board = 3 (0b011), mask = 7 (0b111) → bvand(3,7) = 3 ≠ 7
        let expr = exists(
            "dummy",
            "BitVec9",
            eq(bvand(bvconst(3, 9), bvconst(7, 9)), bvconst(7, 9)),
        );
        assert_unsat_expr(&expr, "covers_mask(3, 7) should be false");
    }

    #[test]
    fn test_covers_mask_superset() {
        // Board = 15 (0b001111), mask = 7 (0b000111) → bvand(15,7) = 7 → TRUE
        let expr = exists(
            "dummy",
            "BitVec9",
            eq(bvand(bvconst(15, 9), bvconst(7, 9)), bvconst(7, 9)),
        );
        assert_sat_expr(&expr, "covers_mask(15, 7) = true (superset)");
    }

    #[test]
    fn test_covers_mask_row1() {
        // Board has row1 filled: cells 3,4,5 → bits = 56 (0b000111000)
        // mask = 56 → bvand(56, 56) = 56 → TRUE
        let expr = exists(
            "dummy",
            "BitVec9",
            eq(bvand(bvconst(56, 9), bvconst(56, 9)), bvconst(56, 9)),
        );
        assert_sat_expr(&expr, "covers_mask(56, 56) row1 win");
    }

    #[test]
    fn test_covers_mask_diagonal() {
        // Diagonal: cells 0,4,8 = 1+16+256 = 273 (0b100010001)
        let expr = exists(
            "dummy",
            "BitVec9",
            eq(bvand(bvconst(273, 9), bvconst(273, 9)), bvconst(273, 9)),
        );
        assert_sat_expr(&expr, "covers_mask(273, 273) diagonal win");
    }

    // =========================================================================
    // SECTION 4: has_won Pattern (Disjunction of covers_mask)
    // =========================================================================

    fn covers_mask_expr(board: Expression, mask_val: i64) -> Expression {
        eq(
            bvand(board.clone(), bvconst(mask_val, 9)),
            bvconst(mask_val, 9),
        )
    }

    fn has_won_expr(board: Expression) -> Expression {
        // All 8 win masks for TTT
        let masks = [7, 56, 448, 73, 146, 292, 273, 84];
        let mut result = covers_mask_expr(board.clone(), masks[0]);
        for &m in &masks[1..] {
            result = or(result, covers_mask_expr(board.clone(), m));
        }
        result
    }

    #[test]
    fn test_has_won_row0() {
        // Board = 7 (row 0 filled) → has_won should be true
        let expr = exists("dummy", "BitVec9", has_won_expr(bvconst(7, 9)));
        assert_sat_expr(&expr, "has_won(7) — row 0");
    }

    #[test]
    fn test_has_won_row1() {
        let expr = exists("dummy", "BitVec9", has_won_expr(bvconst(56, 9)));
        assert_sat_expr(&expr, "has_won(56) — row 1");
    }

    #[test]
    fn test_has_won_row2() {
        let expr = exists("dummy", "BitVec9", has_won_expr(bvconst(448, 9)));
        assert_sat_expr(&expr, "has_won(448) — row 2");
    }

    #[test]
    fn test_has_won_col0() {
        // col0: cells 0,3,6 = 1+8+64 = 73
        let expr = exists("dummy", "BitVec9", has_won_expr(bvconst(73, 9)));
        assert_sat_expr(&expr, "has_won(73) — col 0");
    }

    #[test]
    fn test_has_won_diag0() {
        // diag0: cells 0,4,8 = 1+16+256 = 273
        let expr = exists("dummy", "BitVec9", has_won_expr(bvconst(273, 9)));
        assert_sat_expr(&expr, "has_won(273) — diagonal");
    }

    #[test]
    fn test_has_won_anti_diag() {
        // anti-diag: cells 2,4,6 = 4+16+64 = 84
        let expr = exists("dummy", "BitVec9", has_won_expr(bvconst(84, 9)));
        assert_sat_expr(&expr, "has_won(84) — anti-diagonal");
    }

    #[test]
    fn test_has_won_empty_board_false() {
        // Empty board should NOT have won
        let expr = exists("dummy", "BitVec9", has_won_expr(bvconst(0, 9)));
        assert_unsat_expr(&expr, "has_won(0) should be false");
    }

    #[test]
    fn test_has_won_two_in_row_false() {
        // Two cells in row 0 (cells 0,1 = 3) → NOT a win
        let expr = exists("dummy", "BitVec9", has_won_expr(bvconst(3, 9)));
        assert_unsat_expr(&expr, "has_won(3) — only 2 in row, not won");
    }

    #[test]
    fn test_has_won_scattered_false() {
        // Scattered pieces: cells 0,4,7 = 1+16+128 = 145 → no line
        let expr = exists("dummy", "BitVec9", has_won_expr(bvconst(145, 9)));
        assert_unsat_expr(&expr, "has_won(145) — scattered, not won");
    }

    // =========================================================================
    // SECTION 5: cell_bit and place_x Pattern
    // cell_bit(cell) = bvshl(bvconst(1,9), zext(9, cell))
    // place_x(bx, cell) = bvor(bx, cell_bit(cell))
    // =========================================================================

    fn cell_bit(cell: Expression) -> Expression {
        bvshl(bvconst(1, 9), zext(9, cell))
    }

    fn place_x(bx: Expression, cell: Expression) -> Expression {
        bvor(bx, cell_bit(cell))
    }

    #[test]
    fn test_cell_bit_0() {
        // cell_bit(0) = bvshl(1, zext(9, bvconst(0,4))) = 1
        let expr = exists(
            "dummy",
            "BitVec9",
            eq(cell_bit(bvconst(0, 4)), bvconst(1, 9)),
        );
        assert_sat_expr(&expr, "cell_bit(0) = 1");
    }

    #[test]
    fn test_cell_bit_1() {
        // cell_bit(1) = 2
        let expr = exists(
            "dummy",
            "BitVec9",
            eq(cell_bit(bvconst(1, 4)), bvconst(2, 9)),
        );
        assert_sat_expr(&expr, "cell_bit(1) = 2");
    }

    #[test]
    fn test_cell_bit_2() {
        // cell_bit(2) = 4
        let expr = exists(
            "dummy",
            "BitVec9",
            eq(cell_bit(bvconst(2, 4)), bvconst(4, 9)),
        );
        assert_sat_expr(&expr, "cell_bit(2) = 4");
    }

    #[test]
    fn test_cell_bit_8() {
        // cell_bit(8) = 256
        let expr = exists(
            "dummy",
            "BitVec9",
            eq(cell_bit(bvconst(8, 4)), bvconst(256, 9)),
        );
        assert_sat_expr(&expr, "cell_bit(8) = 256");
    }

    #[test]
    fn test_place_x_on_empty() {
        // place_x(0, 2) = bvor(0, cell_bit(2)) = 4
        let expr = exists(
            "dummy",
            "BitVec9",
            eq(place_x(bvconst(0, 9), bvconst(2, 4)), bvconst(4, 9)),
        );
        assert_sat_expr(&expr, "place_x(0, cell=2) = 4");
    }

    #[test]
    fn test_place_x_accumulates() {
        // place_x(3, 2) = bvor(3, 4) = 7 (cells 0,1 + cell 2 = row 0)
        let expr = exists(
            "dummy",
            "BitVec9",
            eq(place_x(bvconst(3, 9), bvconst(2, 4)), bvconst(7, 9)),
        );
        assert_sat_expr(&expr, "place_x(3, cell=2) = 7");
    }

    // =========================================================================
    // SECTION 6: is_empty Pattern
    // is_empty(cell, bx, bo) ≡ bvand(bvor(bx, bo), cell_bit(cell)) = bvconst(0, 9)
    // =========================================================================

    fn is_empty(cell: Expression, bx: Expression, bo: Expression) -> Expression {
        eq(bvand(bvor(bx, bo), cell_bit(cell)), bvconst(0, 9))
    }

    #[test]
    fn test_is_empty_on_empty_board() {
        // Cell 4 is empty when bx=0, bo=0
        let expr = exists(
            "dummy",
            "BitVec4",
            is_empty(bvconst(4, 4), bvconst(0, 9), bvconst(0, 9)),
        );
        assert_sat_expr(&expr, "is_empty(4, 0, 0)");
    }

    #[test]
    fn test_is_empty_occupied_cell() {
        // Cell 0 is NOT empty when bx=1 (bit 0 set)
        let expr = exists(
            "dummy",
            "BitVec4",
            is_empty(bvconst(0, 4), bvconst(1, 9), bvconst(0, 9)),
        );
        assert_unsat_expr(&expr, "is_empty(0, 1, 0) should be false");
    }

    #[test]
    fn test_is_empty_opponent_occupies() {
        // Cell 4 is NOT empty when bo=16 (bit 4 set)
        let expr = exists(
            "dummy",
            "BitVec4",
            is_empty(bvconst(4, 4), bvconst(0, 9), bvconst(16, 9)),
        );
        assert_unsat_expr(&expr, "is_empty(4, 0, 16) should be false");
    }

    // =========================================================================
    // SECTION 7: Full K1 Formula (THE CRITICAL TEST)
    // K1(bx, bo) = ∃(cell : BV4). bvult(cell, 9) ∧ is_empty(cell, bx, bo) ∧
    //              has_won(place_x(bx, cell))
    //
    // With bx=3 (cells 0,1), bo=0: playing cell 2 gives row 0 win.
    // K1 MUST be SAT.
    // =========================================================================

    fn k1_x(bx: Expression, bo: Expression) -> Expression {
        exists(
            "cell",
            "BitVec4",
            and(
                and(
                    bvult(var("cell"), bvconst(9, 4)),
                    is_empty(var("cell"), bx.clone(), bo.clone()),
                ),
                has_won_expr(place_x(bx, var("cell"))),
            ),
        )
    }

    #[test]
    fn test_k1_two_in_row_wins() {
        // X has cells 0,1 (bx=3), bo=0. Cell 2 completes row 0.
        let expr = k1_x(bvconst(3, 9), bvconst(0, 9));
        assert_sat_expr(&expr, "K1(3,0): X has 0,1 → plays 2 → wins");
    }

    #[test]
    fn test_k1_two_in_col_wins() {
        // X has cells 0,3 (bx = 1+8 = 9), bo=0. Cell 6 completes col 0.
        let expr = k1_x(bvconst(9, 9), bvconst(0, 9));
        assert_sat_expr(&expr, "K1(9,0): X has 0,3 → plays 6 → wins");
    }

    #[test]
    fn test_k1_two_in_diag_wins() {
        // X has cells 0,4 (bx = 1+16 = 17), bo=0. Cell 8 completes diag.
        let expr = k1_x(bvconst(17, 9), bvconst(0, 9));
        assert_sat_expr(&expr, "K1(17,0): X has 0,4 → plays 8 → wins");
    }

    #[test]
    fn test_k1_blocked_cell_unsat() {
        // X has cells 0,1 (bx=3), O blocks cell 2 (bo=4). No other row complete.
        // X cannot win in 1 move since the only completing cell (2) is blocked.
        // Other potential wins need different configurations.
        let expr = k1_x(bvconst(3, 9), bvconst(4, 9));
        assert_unsat_expr(&expr, "K1(3,4): X has 0,1 but cell 2 blocked");
    }

    #[test]
    fn test_k1_empty_board_unsat() {
        // Empty board: no 2-in-a-row exists, K1 is UNSAT
        let expr = k1_x(bvconst(0, 9), bvconst(0, 9));
        assert_unsat_expr(&expr, "K1(0,0): empty board, no 1-move win");
    }

    #[test]
    fn test_k1_one_piece_unsat() {
        // X has only center (bx=16), bo=0. Can't win in 1 move with just 1 piece.
        let expr = k1_x(bvconst(16, 9), bvconst(0, 9));
        assert_unsat_expr(&expr, "K1(16,0): only 1 piece, no 1-move win");
    }

    #[test]
    fn test_k1_multiple_winning_moves() {
        // X has cells 0,4 (bx=17), bo= cells 1,2 (=6).
        // Cell 8 would complete diagonal (0,4,8=273).
        // So K1 should be SAT.
        let expr = k1_x(bvconst(17, 9), bvconst(6, 9));
        assert_sat_expr(&expr, "K1(17,6): X has 0,4 → plays 8 → diagonal win");
    }

    // =========================================================================
    // SECTION 8: K2 Formula (X forces win in 2 X-moves)
    // K2(bx, bo) = ∃(cell_x : BV4). legal(cell_x) ∧
    //   ∀(cell_o : BV4). legal(cell_o) ⟹ K1(place_x(bx, cell_x), place_o(bo, cell_o))
    // =========================================================================

    #[test]
    fn test_k2_fork_position() {
        // Classic fork: X has center(4) and corner(0), bx = 1+16 = 17
        // O has edge(1), bo = 2
        // X can play corner 8: then X has {0,4,8} threats on diagonal AND
        // can threaten col0 with cell 6. Actually let's use a known fork:
        //
        // X at 0,8 (opposite corners) bx = 1+256 = 257, O at 4 (center) bo = 16
        // X plays 2 (bx becomes 1+4+256=261): threatens row0 (needs 1) AND anti-diag(2,4,6 needs 4,6 but O has 4)
        //
        // Actually let's use a simpler verified fork:
        // X at corners 0,8 (bx=257), O at center 4 (bo=16)
        // X plays corner 2: new bx = 257+4 = 261
        //   - Row 0: cells 0,2 → needs 1
        //   - Anti-diag: cells 2 → needs 4(blocked),6
        //   - Diagonal: cells 0,8 → needs 4(blocked)
        //   - Col 2: cells 2 → needs 5,8(have)
        //   Actually col2 is cells 2,5,8 = 4+32+256 = 292. X has 2,8 → needs 5
        // After O responds to one threat, X wins with the other.
        //
        // Simpler: fork where X has 2 ways to complete.
        // X at 0,4 (bx=17), O at 1 (bo=2):
        //   X plays 8: diag 0,4,8 = WIN immediately! That's K1, not K2.
        //
        // For K2 we need: X plays a move that creates TWO K1 threats.
        // X at 4 (center, bx=16), O at 0 (bo=1):
        //   X plays 2: bx = 16+4 = 20. Threats:
        //     - anti-diag 2,4,6: needs 6
        //     - row0: 2, needs 0(blocked),1
        //   Only one real threat (anti-diag). Not a fork.
        //
        // Known fork: X at 0,4 (bx=17), O at some non-threatening spots.
        // X plays 6: bx = 17+64 = 81. Now X has col0 (0,6, needs 3) AND diag (0,4, needs 8)
        // O can only block one → K2 is SAT.
        // O at cell 1 (bo=2) to not interfere.
        let _bx = bvconst(17, 9); // cells 0, 4
        let _bo = bvconst(2, 9); // cell 1

        // K2: ∃cell_x. legal(cell_x) ∧ ∀cell_o. legal(cell_o) ⟹ K1(new_bx, new_bo)
        let new_bx = place_x(var("bx_val"), var("cell_x"));
        let new_bo = bvor(var("bo_val"), cell_bit(var("cell_o")));

        // K1 body for inner use
        let _k1_body = exists(
            "cell_win",
            "BitVec4",
            and(
                and(
                    bvult(var("cell_win"), bvconst(9, 4)),
                    eq(
                        bvand(
                            bvor(new_bx.clone(), new_bo.clone()),
                            cell_bit(var("cell_win")),
                        ),
                        bvconst(0, 9),
                    ),
                ),
                has_won_expr(bvor(new_bx.clone(), cell_bit(var("cell_win")))),
            ),
        );

        // For now, test that K1 works on the fork result directly
        // After X plays 6 (bx = 81 = 0,4,6), O plays 3 (bo = 2+8 = 10):
        // X needs cell 8 for diagonal (0,4,8=273). 8 is empty. has_won(81+256=337)?
        // 337 = 0b101010001. Diagonal mask = 273 = 0b100010001. bvand(337, 273) = 273?
        // 337 & 273 = 0b100010001 & 0b101010001 = 0b100010001 = 273. YES!
        let fork_bx = bvconst(81, 9); // cells 0, 4, 6
        let fork_bo = bvconst(10, 9); // cells 1, 3 (O blocked col0)
        let k1_after_fork = k1_x(fork_bx, fork_bo);
        assert_sat_expr(
            &k1_after_fork,
            "K1 after fork: X has 0,4,6 and O blocked cell 3 → X wins via diag(8)",
        );
    }

    #[test]
    fn test_k2_fork_other_block() {
        // Same fork: X has 0,4,6 (bx=81). O blocks diagonal by playing 8 (bo=2+256=258)
        // Now X needs col0: has 0,6, needs 3. Is 3 empty? bo doesn't have 3. YES.
        // After X plays 3: bx = 81+8 = 89. Col0 mask = 73. bvand(89, 73)?
        // 89 = 0b001011001, 73 = 0b001001001. AND = 0b001001001 = 73. WIN!
        let fork_bx = bvconst(81, 9);
        let fork_bo = bvconst(258, 9); // cells 1, 8
        let k1_after_fork = k1_x(fork_bx, fork_bo);
        assert_sat_expr(
            &k1_after_fork,
            "K1 after fork: X has 0,4,6 and O blocked cell 8 → X wins via col0(3)",
        );
    }

    // =========================================================================
    // SECTION 9: zext Width Promotion
    // =========================================================================

    #[test]
    fn test_zext_4_to_9() {
        // zext(9, bvconst(5, 4)) = bvconst(5, 9)
        let expr = exists(
            "dummy",
            "BitVec9",
            eq(zext(9, bvconst(5, 4)), bvconst(5, 9)),
        );
        assert_sat_expr(&expr, "zext(9, bvconst(5,4)) = bvconst(5,9)");
    }

    #[test]
    fn test_zext_preserves_value() {
        // zext(9, bvconst(8, 4)) = bvconst(8, 9) — 8 fits in 4 bits (1000)
        let expr = exists(
            "dummy",
            "BitVec9",
            eq(zext(9, bvconst(8, 4)), bvconst(8, 9)),
        );
        assert_sat_expr(&expr, "zext(9, bvconst(8,4)) = bvconst(8,9)");
    }

    // =========================================================================
    // SECTION 10: Negation of has_won (ensure UNSAT works correctly)
    // =========================================================================

    #[test]
    fn test_not_has_won_when_won() {
        // ¬has_won(7) should be UNSAT (board 7 HAS won)
        let expr = exists("dummy", "BitVec9", not(has_won_expr(bvconst(7, 9))));
        assert_unsat_expr(&expr, "¬has_won(7) should be UNSAT");
    }

    #[test]
    fn test_not_has_won_when_not_won() {
        // ¬has_won(3) should be SAT (board 3 has NOT won)
        let expr = exists("dummy", "BitVec9", not(has_won_expr(bvconst(3, 9))));
        assert_sat_expr(&expr, "¬has_won(3) should be SAT");
    }

    // =========================================================================
    // SECTION 11: Combined legality + win (full K1 inner body pattern)
    // =========================================================================

    #[test]
    fn test_full_k1_body_concrete_winning_cell() {
        // Manually verify: bx=3, cell=2 → place_x(3, 2) = 7 → has_won(7) = true
        // AND is_empty(2, 3, 0) = bvand(bvor(3,0), cell_bit(2)) = bvand(3, 4) = 0 ✓
        // AND bvult(2, 9) ✓
        let body = and(
            and(
                bvult(bvconst(2, 4), bvconst(9, 4)),
                is_empty(bvconst(2, 4), bvconst(3, 9), bvconst(0, 9)),
            ),
            has_won_expr(place_x(bvconst(3, 9), bvconst(2, 4))),
        );
        let expr = exists("dummy", "BitVec9", body);
        assert_sat_expr(&expr, "Full K1 body with cell=2, bx=3, bo=0: should be SAT");
    }

    #[test]
    fn test_is_empty_concrete_check() {
        // is_empty(2, 3, 0): bvand(bvor(3,0), cell_bit(2)) = bvand(3, 4) = 0
        // 3 = 0b011, 4 = 0b100, AND = 0b000 = 0. TRUE.
        let expr = exists(
            "dummy",
            "BitVec9",
            is_empty(bvconst(2, 4), bvconst(3, 9), bvconst(0, 9)),
        );
        assert_sat_expr(&expr, "is_empty(2, 3, 0) = true");
    }

    #[test]
    fn test_place_x_gives_winning_board() {
        // place_x(3, 2) = bvor(3, cell_bit(2)) = bvor(3, 4) = 7
        // has_won(7) = true
        let expr = exists(
            "dummy",
            "BitVec9",
            has_won_expr(place_x(bvconst(3, 9), bvconst(2, 4))),
        );
        assert_sat_expr(&expr, "has_won(place_x(3, 2)) = has_won(7) = true");
    }

    // ===== Skolem Constant Type Preservation Tests =====
    //
    // When simplify_deep Skolemizes an inner ∃, it must re-wrap the Skolem
    // constant with ∃(sk_name : Type) so Z3 knows its sort.
    // Without the binding, Z3 rejects the formula with a sort mismatch.

    #[test]
    fn test_free_var_without_binding_not_reliably_sat() {
        // bvult(sk_x, bvconst(9, 4)) — sk_x has no binding.
        // Z3 may not panic but will treat it as an untyped constant,
        // leading to unpredictable behavior (wrong sort, Unknown, etc.)
        // This test documents that the formula *may* be accepted but the
        // result isn't trustworthy without an explicit ∃ binding.
        let expr = exists(
            "cell",
            "BitVec4",
            and(
                bvult(var("sk_x"), bvconst(9, 4)),
                bvult(var("cell"), bvconst(9, 4)),
            ),
        );
        let registry = StructureRegistry::new();
        let mut backend = Z3Backend::new(&registry).unwrap();
        let _result = backend.check_satisfiability(&expr);
        // We don't assert SAT/UNSAT — the point is that without a binding
        // the result is unreliable. The positive tests above prove that
        // WITH bindings, the formulas solve correctly.
    }

    #[test]
    fn test_free_var_with_exists_binding_accepted_by_z3() {
        // Same formula but sk_x is properly bound: ∃(sk_x : BitVec4). ...
        let expr = exists(
            "cell",
            "BitVec4",
            exists(
                "sk_x",
                "BitVec4",
                and(
                    bvult(var("sk_x"), bvconst(9, 4)),
                    bvult(var("cell"), bvconst(9, 4)),
                ),
            ),
        );
        assert_sat_expr(&expr, "sk_x with ∃ binding should be accepted by Z3");
    }

    #[test]
    fn test_skolem_with_zext_binding_accepted() {
        // ∃(sk_y : BitVec4). bvshl(bvconst(1, 9), zext(9, sk_y)) = bvconst(1, 9)
        let expr = exists(
            "sk_y",
            "BitVec4",
            eq(bvshl(bvconst(1, 9), zext(9, var("sk_y"))), bvconst(1, 9)),
        );
        assert_sat_expr(&expr, "Skolem with ∃ binding and zext should work");
    }

    #[test]
    fn test_multiple_skolems_with_bindings() {
        // ∃(sk_a : BitVec4). ∃(sk_b : BitVec4).
        //   bvult(sk_a, bvconst(9, 4)) ∧ bvand(bvconst(7, 9), zext(9, sk_b)) = bvconst(0, 9)
        let expr = exists(
            "sk_a",
            "BitVec4",
            exists(
                "sk_b",
                "BitVec4",
                and(
                    bvult(var("sk_a"), bvconst(9, 4)),
                    eq(bvand(bvconst(7, 9), zext(9, var("sk_b"))), bvconst(0, 9)),
                ),
            ),
        );
        assert_sat_expr(
            &expr,
            "multiple Skolem constants with ∃ bindings should all resolve correctly",
        );
    }
}

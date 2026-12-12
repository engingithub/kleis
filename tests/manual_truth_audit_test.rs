#![allow(warnings)]
//! Tests verifying the manual's claims against actual evaluator and Z3 output.
//!
//! These tests prove that what the manual says matches what the binary produces.
//! Run with: cargo test --test manual_truth_audit_test

use kleis::evaluator::Evaluator;
use kleis::kleis_parser::KleisParser;
use kleis::pretty_print::PrettyPrinter;

fn eval_concrete(input: &str) -> String {
    let mut parser = KleisParser::new(input);
    let expr = parser.parse().expect("parse failed");
    let evaluator = Evaluator::new();
    let pp = PrettyPrinter::new();
    match evaluator.eval_concrete(&expr) {
        Ok(result) => pp.format_expression(&result),
        Err(e) => format!("ERROR: {}", e),
    }
}

// =============================================================================
// Ch14: Complex number evaluation
// =============================================================================

#[test]
fn ch14_complex_add_concrete() {
    let result = eval_concrete("complex_add(complex(1, 2), complex(3, 4))");
    assert_eq!(result, "complex(4, 6)");
}

#[test]
fn ch14_complex_sub_concrete() {
    let result = eval_concrete("complex_sub(complex(10, 20), complex(3, 4))");
    assert_eq!(result, "complex(7, 16)");
}

#[test]
fn ch14_complex_mul_concrete() {
    let result = eval_concrete("complex_mul(complex(1, 2), complex(3, 4))");
    assert_eq!(result, "complex(-5, 10)");
}

#[test]
fn ch14_complex_conj_concrete() {
    let result = eval_concrete("complex_conj(complex(3, 4))");
    assert_eq!(result, "complex(3, -4)");
}

#[test]
fn ch14_complex_abs_squared() {
    let result = eval_concrete("complex_abs_squared(complex(3, 4))");
    assert_eq!(result, "25");
}

#[test]
fn ch14_complex_real_part() {
    let result = eval_concrete("real(complex(5, 7))");
    assert_eq!(result, "5");
}

#[test]
fn ch14_complex_imag_part() {
    let result = eval_concrete("imag(complex(5, 7))");
    assert_eq!(result, "7");
}

#[test]
fn ch14_complex_abs() {
    let result = eval_concrete("abs(complex(3, 4))");
    assert_eq!(result, "5");
}

// =============================================================================
// Ch19: Matrix evaluation
// =============================================================================

#[test]
fn ch19_matrix_add() {
    let result =
        eval_concrete("matrix_add(Matrix(2, 2, [1, 2, 3, 4]), Matrix(2, 2, [5, 6, 7, 8]))");
    assert_eq!(result, "matrix([[6, 8], [10, 12]])");
}

#[test]
fn ch19_matrix_multiply() {
    let result = eval_concrete("multiply(Matrix(2, 2, [1, 2, 3, 4]), Matrix(2, 2, [5, 6, 7, 8]))");
    assert_eq!(result, "matrix([[19, 22], [43, 50]])");
}

#[test]
fn ch19_matrix_scalar_mul() {
    let result = eval_concrete("scalar_matrix_mul(3, Matrix(2, 2, [1, 2, 3, 4]))");
    assert_eq!(result, "matrix([[3, 6], [9, 12]])");
}

#[test]
fn ch19_matrix_transpose() {
    let result = eval_concrete("transpose(Matrix(2, 3, [1, 2, 3, 4, 5, 6]))");
    assert_eq!(result, "matrix([[1, 4], [2, 5], [3, 6]])");
}

#[test]
fn ch19_matrix_det_2x2() {
    let result = eval_concrete("det(Matrix(2, 2, [4, 3, 6, 8]))");
    assert_eq!(result, "14");
}

#[test]
fn ch19_matrix_det_3x3() {
    let result = eval_concrete("det(Matrix(3, 3, [1, 2, 3, 0, 1, 4, 5, 6, 0]))");
    assert_eq!(result, "1");
}

#[test]
fn ch19_matrix_trace() {
    let result = eval_concrete("trace(Matrix(3, 3, [1, 0, 0, 0, 2, 0, 0, 0, 3]))");
    assert_eq!(result, "6");
}

#[test]
fn ch19_matrix_get() {
    let result = eval_concrete("matrix_get(Matrix(2, 3, [1, 2, 3, 4, 5, 6]), 0, 2)");
    assert_eq!(result, "3");
    let result2 = eval_concrete("matrix_get(Matrix(2, 3, [1, 2, 3, 4, 5, 6]), 1, 1)");
    assert_eq!(result2, "5");
}

// =============================================================================
// Ch12: :eval arithmetic (what the REPL :eval produces)
// =============================================================================

#[test]
fn ch12_eval_arithmetic() {
    assert_eq!(eval_concrete("2 + 3"), "5");
    assert_eq!(eval_concrete("10 - 4"), "6");
    assert_eq!(eval_concrete("3 * 7"), "21");
}

#[test]
fn ch12_eval_let_binding() {
    assert_eq!(eval_concrete("let x = 5 in x * x"), "25");
}

// =============================================================================
// Ch12: Symbolic bare REPL (by design)
// =============================================================================

#[test]
fn ch12_symbolic_bare_expressions() {
    let mut parser = KleisParser::new("2 + 2");
    let expr = parser.parse().expect("parse failed");
    let evaluator = Evaluator::new();
    // Symbolic eval returns the expression unchanged (by design)
    let result = evaluator.eval(&expr);
    assert!(result.is_ok());
    let pp = PrettyPrinter::new();
    let rendered = pp.format_expression(&result.unwrap());
    assert_eq!(rendered, "2 + 2");
}

#[test]
fn ch12_concrete_eval_computes() {
    // :eval uses eval_concrete which actually computes
    assert_eq!(eval_concrete("2 + 2"), "4");
    assert_eq!(eval_concrete("let x = 5 in x * x"), "25");
}

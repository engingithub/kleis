//! Theory Engine — session file management and evaluator lifecycle
//!
//! The TheoryEngine wraps a Kleis Evaluator with file-based state management.
//! The session file (`session.kleis`) is the source of truth; the evaluator
//! is a disposable view rebuilt from files on each commit.

use crate::ast::Expression;
use crate::config::TheoryConfig;
use crate::evaluator::{AssertResult, Evaluator};
use crate::kleis_ast::{Program, StructureMember, TopLevel};
use crate::kleis_parser::{KleisParser, parse_kleis_program, parse_kleis_program_with_file};
use crate::pretty_print::PrettyPrinter;
use crate::solvers::backend::Witness;
use serde_json::Value;
use std::collections::hash_map::DefaultHasher;
use std::collections::{HashMap, HashSet};
use std::hash::{Hash, Hasher};
use std::path::{Path, PathBuf};

/// Result of evaluating a Kleis expression via the theory MCP.
#[derive(Debug, Clone)]
pub struct EvalResult {
    pub value: Option<String>,
    pub verified: Option<bool>,
    pub witness: Option<Witness>,
    pub error: Option<String>,
}

/// Result of submitting Kleis code to the theory.
#[derive(Debug, Clone)]
pub struct SubmitResult {
    pub accepted: bool,
    pub structures_added: Vec<String>,
    pub functions_added: Vec<String>,
    pub data_types_added: Vec<String>,
    pub error: Option<String>,
}

/// The Kleis Theory Engine
///
/// Manages an evolving theory session where agents can submit structures,
/// definitions, and data types. The file system is the source of truth;
/// the evaluator is rebuilt from files on each commit.
pub struct TheoryEngine {
    evaluator: Evaluator,
    session_file: PathBuf,
    scratch_file: PathBuf,
    save_dir: PathBuf,
    session_history: Vec<String>,
}

impl TheoryEngine {
    /// Create a new theory engine with default prelude loaded.
    pub fn new(config: &TheoryConfig) -> Result<Self, String> {
        let workspace_dir = PathBuf::from(&config.workspace_dir);
        let save_dir = PathBuf::from(&config.save_dir);

        std::fs::create_dir_all(&workspace_dir).map_err(|e| {
            format!(
                "Cannot create workspace dir '{}': {}",
                workspace_dir.display(),
                e
            )
        })?;
        std::fs::create_dir_all(&save_dir)
            .map_err(|e| format!("Cannot create save dir '{}': {}", save_dir.display(), e))?;

        let session_file = workspace_dir.join("session.kleis");
        let scratch_file = workspace_dir.join("scratch.kleis");

        let initial_content = "import \"stdlib/prelude.kleis\"\n";
        std::fs::write(&session_file, initial_content).map_err(|e| {
            format!(
                "Cannot write session file '{}': {}",
                session_file.display(),
                e
            )
        })?;

        let mut engine = Self {
            evaluator: Evaluator::new(),
            session_file,
            scratch_file,
            save_dir,
            session_history: Vec::new(),
        };

        engine.rebuild_evaluator()?;

        eprintln!(
            "[kleis-theory] Session started with prelude ({} functions loaded)",
            engine.evaluator.list_functions().len()
        );

        Ok(engine)
    }

    /// Rebuild the evaluator from the session file.
    ///
    /// Drops the current evaluator, creates a fresh one, parses the session
    /// file (which transitively loads all imports), and loads everything.
    fn rebuild_evaluator(&mut self) -> Result<(), String> {
        self.rebuild_evaluator_from(&self.session_file.clone())
    }

    /// Rebuild the evaluator from an arbitrary file (session or scratch).
    fn rebuild_evaluator_from(&mut self, file_path: &Path) -> Result<(), String> {
        let source = std::fs::read_to_string(file_path)
            .map_err(|e| format!("Cannot read '{}': {}", file_path.display(), e))?;

        let file_path_str = file_path.to_string_lossy().to_string();
        let parse_result = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| {
            parse_kleis_program_with_file(&source, &file_path_str)
        }));
        let program = match parse_result {
            Ok(Ok(prog)) => prog,
            Ok(Err(e)) => return Err(format!("Parse error: {}", e.message)),
            Err(panic_info) => {
                let msg = if let Some(s) = panic_info.downcast_ref::<String>() {
                    s.clone()
                } else if let Some(s) = panic_info.downcast_ref::<&str>() {
                    s.to_string()
                } else {
                    "Unknown panic".to_string()
                };
                return Err(format!("Parser panic: {}", msg));
            }
        };

        let canonical = file_path
            .canonicalize()
            .unwrap_or_else(|_| file_path.to_path_buf());

        // Z3 axiom verification can panic on unsupported operations (e.g.,
        // transcendental functions causing sort mismatches in Z3_mk_app).
        // Wrap the entire load path so the MCP server stays alive.
        let load_result = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| {
            let mut evaluator = Evaluator::new();
            let mut loaded_files = HashSet::new();
            loaded_files.insert(canonical.clone());
            load_imports_recursive(&program, &canonical, &mut evaluator, &mut loaded_files)?;
            evaluator.load_program_with_file(&program, Some(canonical))?;
            Ok(evaluator)
        }));

        match load_result {
            Ok(Ok(evaluator)) => {
                self.evaluator = evaluator;
                Ok(())
            }
            Ok(Err(e)) => Err(e),
            Err(panic_info) => {
                let msg = if let Some(s) = panic_info.downcast_ref::<String>() {
                    s.clone()
                } else if let Some(s) = panic_info.downcast_ref::<&str>() {
                    s.to_string()
                } else {
                    "Unknown panic in Z3 backend".to_string()
                };
                Err(format!(
                    "Z3 backend error (axiom verification failed): {}",
                    msg
                ))
            }
        }
    }

    /// Submit Kleis source code to the theory (structure, define, or data).
    ///
    /// Appends the source to a scratch copy, rebuilds an evaluator from it,
    /// and if successful, updates the session file and keeps the new evaluator.
    pub fn submit_kleis(&mut self, kleis_source: &str) -> SubmitResult {
        let current_content = match std::fs::read_to_string(&self.session_file) {
            Ok(c) => c,
            Err(e) => {
                return SubmitResult {
                    accepted: false,
                    structures_added: vec![],
                    functions_added: vec![],
                    data_types_added: vec![],
                    error: Some(format!("Cannot read session file: {}", e)),
                };
            }
        };

        let scratch_content = format!("{}\n{}\n", current_content, kleis_source);

        if let Err(e) = std::fs::write(&self.scratch_file, &scratch_content) {
            return SubmitResult {
                accepted: false,
                structures_added: vec![],
                functions_added: vec![],
                data_types_added: vec![],
                error: Some(format!("Cannot write scratch file: {}", e)),
            };
        }

        // Clone scratch path to avoid borrow conflict with &mut self
        let scratch = self.scratch_file.clone();

        // Stage 1+2+3: Parse, load, verify on scratch evaluator
        match self.rebuild_evaluator_from(&scratch) {
            Ok(()) => {
                // Success — commit: update session file
                if let Err(e) = std::fs::write(&self.session_file, &scratch_content) {
                    return SubmitResult {
                        accepted: false,
                        structures_added: vec![],
                        functions_added: vec![],
                        data_types_added: vec![],
                        error: Some(format!("Cannot update session file: {}", e)),
                    };
                }

                let added = extract_names_from_source(kleis_source);
                self.session_history.push(kleis_source.to_string());

                let _ = std::fs::remove_file(&self.scratch_file);

                SubmitResult {
                    accepted: true,
                    structures_added: added.structures,
                    functions_added: added.functions,
                    data_types_added: added.data_types,
                    error: None,
                }
            }
            Err(e) => {
                // Failed — rollback: restore evaluator from session file
                let _ = self.rebuild_evaluator();
                let _ = std::fs::remove_file(&self.scratch_file);

                SubmitResult {
                    accepted: false,
                    structures_added: vec![],
                    functions_added: vec![],
                    data_types_added: vec![],
                    error: Some(e),
                }
            }
        }
    }

    /// Try submitting Kleis source without committing (dry run).
    ///
    /// Checks whether the source would be accepted without modifying
    /// the session file or the live evaluator.
    pub fn try_kleis(&self, kleis_source: &str) -> SubmitResult {
        let current_content = match std::fs::read_to_string(&self.session_file) {
            Ok(c) => c,
            Err(e) => {
                return SubmitResult {
                    accepted: false,
                    structures_added: vec![],
                    functions_added: vec![],
                    data_types_added: vec![],
                    error: Some(format!("Cannot read session file: {}", e)),
                };
            }
        };

        let scratch_content = format!("{}\n{}\n", current_content, kleis_source);

        if let Err(e) = std::fs::write(&self.scratch_file, &scratch_content) {
            return SubmitResult {
                accepted: false,
                structures_added: vec![],
                functions_added: vec![],
                data_types_added: vec![],
                error: Some(format!("Cannot write scratch file: {}", e)),
            };
        }

        let source = match std::fs::read_to_string(&self.scratch_file) {
            Ok(s) => s,
            Err(e) => {
                let _ = std::fs::remove_file(&self.scratch_file);
                return SubmitResult {
                    accepted: false,
                    structures_added: vec![],
                    functions_added: vec![],
                    data_types_added: vec![],
                    error: Some(format!("Cannot read scratch file: {}", e)),
                };
            }
        };

        let file_path_str = self.scratch_file.to_string_lossy().to_string();
        let result = match parse_kleis_program_with_file(&source, &file_path_str) {
            Ok(program) => {
                let mut eval = Evaluator::new();
                let mut loaded = HashSet::new();
                let canonical = self
                    .scratch_file
                    .canonicalize()
                    .unwrap_or_else(|_| self.scratch_file.clone());
                loaded.insert(canonical.clone());

                match load_imports_recursive(&program, &canonical, &mut eval, &mut loaded) {
                    Ok(()) => match eval.load_program_with_file(&program, Some(canonical)) {
                        Ok(()) => {
                            let added = extract_names_from_source(kleis_source);
                            SubmitResult {
                                accepted: true,
                                structures_added: added.structures,
                                functions_added: added.functions,
                                data_types_added: added.data_types,
                                error: None,
                            }
                        }
                        Err(e) => SubmitResult {
                            accepted: false,
                            structures_added: vec![],
                            functions_added: vec![],
                            data_types_added: vec![],
                            error: Some(format!("Load error: {}", e)),
                        },
                    },
                    Err(e) => SubmitResult {
                        accepted: false,
                        structures_added: vec![],
                        functions_added: vec![],
                        data_types_added: vec![],
                        error: Some(e),
                    },
                }
            }
            Err(e) => SubmitResult {
                accepted: false,
                structures_added: vec![],
                functions_added: vec![],
                data_types_added: vec![],
                error: Some(format!("Parse error: {}", e.message)),
            },
        };

        let _ = std::fs::remove_file(&self.scratch_file);
        result
    }

    /// Evaluate a Kleis expression or verify a proposition.
    pub fn evaluate_expression(&self, expr_str: &str) -> EvalResult {
        let mut parser = KleisParser::new(expr_str);
        let expr = match parser.parse_proposition() {
            Ok(e) => e,
            Err(e) => {
                return EvalResult {
                    value: None,
                    verified: None,
                    witness: None,
                    error: Some(format!("Parse error: {}", e.message)),
                };
            }
        };

        if is_proposition(&expr) {
            let verify_result = std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| {
                self.evaluator.verify_proposition(&expr)
            }));
            return match verify_result {
                Ok(r) => proposition_result(&r),
                Err(panic_info) => {
                    let msg = if let Some(s) = panic_info.downcast_ref::<String>() {
                        s.clone()
                    } else if let Some(s) = panic_info.downcast_ref::<&str>() {
                        s.to_string()
                    } else {
                        "Unknown panic in Z3 backend".to_string()
                    };
                    EvalResult {
                        value: None,
                        verified: None,
                        witness: None,
                        error: Some(format!("Z3 backend error: {}", msg)),
                    }
                }
            };
        }

        match self.evaluator.eval_concrete(&expr) {
            Ok(result) => {
                if is_proposition(&result) {
                    let verify_result =
                        std::panic::catch_unwind(std::panic::AssertUnwindSafe(|| {
                            self.evaluator.verify_proposition(&result)
                        }));
                    return match verify_result {
                        Ok(r) => proposition_result(&r),
                        Err(panic_info) => {
                            let msg = if let Some(s) = panic_info.downcast_ref::<String>() {
                                s.clone()
                            } else if let Some(s) = panic_info.downcast_ref::<&str>() {
                                s.to_string()
                            } else {
                                "Unknown panic in Z3 backend".to_string()
                            };
                            EvalResult {
                                value: None,
                                verified: None,
                                witness: None,
                                error: Some(format!("Z3 backend error: {}", msg)),
                            }
                        }
                    };
                }
                EvalResult {
                    value: Some(expression_to_string(&result)),
                    verified: None,
                    witness: None,
                    error: None,
                }
            }
            Err(e) => EvalResult {
                value: None,
                verified: None,
                witness: None,
                error: Some(format!("Evaluation error: {}", e)),
            },
        }
    }

    /// Expand defines in an expression (macro expansion, not evaluation).
    /// Substitutes define bodies recursively but does NOT evaluate arithmetic
    /// or comparisons. Leaves uninterpreted operations intact.
    #[cfg(feature = "egg-simplify")]
    pub fn expand_expression(&self, expr: &Expression) -> Expression {
        let mut node_count: usize = 0;
        self.expand_defines_recursive(
            expr,
            0,
            &std::collections::HashSet::new(),
            &mut node_count,
            500_000,
        )
    }

    /// Like expand_expression but keeps certain function names unexpanded (opaque).
    #[cfg(feature = "egg-simplify")]
    pub fn expand_expression_with_opaque(
        &self,
        expr: &Expression,
        keep_opaque: &std::collections::HashSet<String>,
    ) -> Expression {
        let mut node_count: usize = 0;
        self.expand_defines_recursive(expr, 0, keep_opaque, &mut node_count, 500_000)
    }

    #[cfg(feature = "egg-simplify")]
    fn expand_defines_recursive(
        &self,
        expr: &Expression,
        depth: usize,
        keep_opaque: &std::collections::HashSet<String>,
        node_count: &mut usize,
        node_budget: usize,
    ) -> Expression {
        if depth > 50 || *node_count >= node_budget {
            if *node_count == node_budget {
                eprintln!(
                    "[expand] node budget reached ({} nodes), stopping expansion",
                    node_budget
                );
            }
            return expr.clone();
        }
        *node_count += 1;

        match expr {
            Expression::Operation { name, args, span } => {
                if !keep_opaque.contains(name.as_str())
                    && let Some(closure) = self.evaluator.get_function(name)
                    && closure.params.len() == args.len()
                {
                    let mut body = closure.body.clone();
                    for (param, arg) in closure.params.iter().zip(args.iter()) {
                        body = self.substitute_in_expr(&body, param, arg);
                    }
                    return self.expand_defines_recursive(
                        &body,
                        depth + 1,
                        keep_opaque,
                        node_count,
                        node_budget,
                    );
                }
                let expanded_args: Vec<Expression> = args
                    .iter()
                    .map(|a| {
                        self.expand_defines_recursive(
                            a,
                            depth + 1,
                            keep_opaque,
                            node_count,
                            node_budget,
                        )
                    })
                    .collect();
                // Constant-fold arithmetic/BV on literals
                if let Some(folded) = Self::try_const_fold(name, &expanded_args) {
                    return folded;
                }
                // Boolean constant folding
                if let Some(folded) = Self::try_bool_fold(name, &expanded_args) {
                    return folded;
                }
                Expression::Operation {
                    name: name.clone(),
                    args: expanded_args,
                    span: span.clone(),
                }
            }
            Expression::Conditional {
                condition,
                then_branch,
                else_branch,
                ..
            } => {
                let cond = self.expand_defines_recursive(
                    condition,
                    depth + 1,
                    keep_opaque,
                    node_count,
                    node_budget,
                );
                match &cond {
                    Expression::Object(s) if s == "true" => self.expand_defines_recursive(
                        then_branch,
                        depth + 1,
                        keep_opaque,
                        node_count,
                        node_budget,
                    ),
                    Expression::Object(s) if s == "false" => self.expand_defines_recursive(
                        else_branch,
                        depth + 1,
                        keep_opaque,
                        node_count,
                        node_budget,
                    ),
                    _ => Expression::Conditional {
                        condition: Box::new(cond),
                        then_branch: Box::new(self.expand_defines_recursive(
                            then_branch,
                            depth + 1,
                            keep_opaque,
                            node_count,
                            node_budget,
                        )),
                        else_branch: Box::new(self.expand_defines_recursive(
                            else_branch,
                            depth + 1,
                            keep_opaque,
                            node_count,
                            node_budget,
                        )),
                        span: None,
                    },
                }
            }
            Expression::Quantifier {
                quantifier,
                variables,
                body,
                where_clause,
            } => Expression::Quantifier {
                quantifier: quantifier.clone(),
                variables: variables.clone(),
                body: Box::new(self.expand_defines_recursive(
                    body,
                    depth + 1,
                    keep_opaque,
                    node_count,
                    node_budget,
                )),
                where_clause: where_clause.as_ref().map(|wc| {
                    Box::new(self.expand_defines_recursive(
                        wc,
                        depth + 1,
                        keep_opaque,
                        node_count,
                        node_budget,
                    ))
                }),
            },
            Expression::Object(name) => {
                if !keep_opaque.contains(name.as_str())
                    && let Some(closure) = self.evaluator.get_function(name)
                    && closure.params.is_empty()
                {
                    return self.expand_defines_recursive(
                        &closure.body,
                        depth + 1,
                        keep_opaque,
                        node_count,
                        node_budget,
                    );
                }
                expr.clone()
            }
            Expression::Let {
                pattern,
                type_annotation,
                value,
                body,
                ..
            } => {
                let expanded_value = self.expand_defines_recursive(
                    value,
                    depth + 1,
                    keep_opaque,
                    node_count,
                    node_budget,
                );
                let expanded_body = self.expand_defines_recursive(
                    body,
                    depth + 1,
                    keep_opaque,
                    node_count,
                    node_budget,
                );
                Expression::Let {
                    pattern: pattern.clone(),
                    type_annotation: type_annotation.clone(),
                    value: Box::new(expanded_value),
                    body: Box::new(expanded_body),
                    span: None,
                }
            }
            _ => expr.clone(),
        }
    }

    #[cfg(feature = "egg-simplify")]
    fn try_const_fold(op: &str, args: &[Expression]) -> Option<Expression> {
        let as_int = |e: &Expression| -> Option<i64> {
            if let Expression::Const(s) = e {
                s.parse::<i64>().ok()
            } else {
                None
            }
        };
        let as_bvconst = |e: &Expression| -> Option<(i64, i64)> {
            if let Expression::Operation { name, args, .. } = e
                && name == "bvconst"
                && args.len() == 2
            {
                let val = as_int(&args[0])?;
                let width = as_int(&args[1])?;
                return Some((val, width));
            }
            None
        };
        let true_expr = || Expression::Object("true".to_string());
        let false_expr = || Expression::Object("false".to_string());

        if args.len() == 2 {
            // BV constant equality: bvconst(a,w) = bvconst(b,w) → true/false
            if matches!(op, "equals" | "eq" | "=")
                && let (Some((va, wa)), Some((vb, wb))) =
                    (as_bvconst(&args[0]), as_bvconst(&args[1]))
                && wa == wb
            {
                return Some(if va == vb { true_expr() } else { false_expr() });
            }
            if matches!(op, "not_equals" | "neq" | "≠" | "!=")
                && let (Some((va, wa)), Some((vb, wb))) =
                    (as_bvconst(&args[0]), as_bvconst(&args[1]))
                && wa == wb
            {
                return Some(if va != vb { true_expr() } else { false_expr() });
            }
            // BV unsigned comparison: bvult, bvuge, etc.
            if let (Some((va, wa)), Some((vb, wb))) = (as_bvconst(&args[0]), as_bvconst(&args[1]))
                && wa == wb
            {
                let result = match op {
                    "bvult" => Some(va < vb),
                    "bvule" => Some(va <= vb),
                    "bvugt" => Some(va > vb),
                    "bvuge" => Some(va >= vb),
                    _ => None,
                };
                if let Some(r) = result {
                    return Some(if r { true_expr() } else { false_expr() });
                }
            }
            // BV arithmetic on constants
            if let (Some((va, wa)), Some((vb, wb))) = (as_bvconst(&args[0]), as_bvconst(&args[1]))
                && wa == wb
            {
                let mask = (1i64 << wa) - 1;
                let result = match op {
                    "bvadd" => Some((va.wrapping_add(vb)) & mask),
                    "bvsub" => Some((va.wrapping_sub(vb)) & mask),
                    "bvmul" => Some((va.wrapping_mul(vb)) & mask),
                    "bvand" => Some(va & vb),
                    "bvor" => Some(va | vb),
                    "bvxor" => Some(va ^ vb),
                    _ => None,
                };
                if let Some(r) = result {
                    return Some(Expression::Operation {
                        name: "bvconst".to_string(),
                        args: vec![
                            Expression::Const(r.to_string()),
                            Expression::Const(wa.to_string()),
                        ],
                        span: None,
                    });
                }
            }
            // Integer arithmetic
            if let (Some(a), Some(b)) = (as_int(&args[0]), as_int(&args[1])) {
                let result = match op {
                    "plus" | "+" => a.checked_add(b)?,
                    "minus" | "-" => a.checked_sub(b)?,
                    "times" | "*" => a.checked_mul(b)?,
                    "divide" | "/" if b != 0 => a.checked_div(b)?,
                    _ => return None,
                };
                return Some(Expression::Const(result.to_string()));
            }
        }
        if args.len() == 1
            && op == "bvnot"
            && let Some((v, w)) = as_bvconst(&args[0])
        {
            let mask = (1i64 << w) - 1;
            return Some(Expression::Operation {
                name: "bvconst".to_string(),
                args: vec![
                    Expression::Const((!v & mask).to_string()),
                    Expression::Const(w.to_string()),
                ],
                span: None,
            });
        }
        None
    }

    #[cfg(feature = "egg-simplify")]
    fn try_bool_fold(op: &str, args: &[Expression]) -> Option<Expression> {
        let as_bool = |e: &Expression| -> Option<bool> {
            if let Expression::Object(s) = e {
                match s.as_str() {
                    "true" => Some(true),
                    "false" => Some(false),
                    _ => None,
                }
            } else {
                None
            }
        };
        let true_expr = || Expression::Object("true".to_string());
        let false_expr = || Expression::Object("false".to_string());

        match (op, args.len()) {
            ("logical_and" | "and" | "∧", 2) => match (as_bool(&args[0]), as_bool(&args[1])) {
                (Some(false), _) | (_, Some(false)) => Some(false_expr()),
                (Some(true), _) => Some(args[1].clone()),
                (_, Some(true)) => Some(args[0].clone()),
                _ => None,
            },
            ("logical_or" | "or" | "∨", 2) => match (as_bool(&args[0]), as_bool(&args[1])) {
                (Some(true), _) | (_, Some(true)) => Some(true_expr()),
                (Some(false), _) => Some(args[1].clone()),
                (_, Some(false)) => Some(args[0].clone()),
                _ => None,
            },
            ("logical_not" | "not" | "¬", 1) => match as_bool(&args[0]) {
                Some(true) => Some(false_expr()),
                Some(false) => Some(true_expr()),
                _ => None,
            },
            ("implies" | "→", 2) => match (as_bool(&args[0]), as_bool(&args[1])) {
                (Some(false), _) => Some(true_expr()),
                (Some(true), _) => Some(args[1].clone()),
                (_, Some(true)) => Some(true_expr()),
                _ => None,
            },
            _ => None,
        }
    }

    #[cfg(feature = "egg-simplify")]
    fn substitute_in_expr(
        &self,
        expr: &Expression,
        var: &str,
        replacement: &Expression,
    ) -> Expression {
        match expr {
            Expression::Object(name) if name == var => replacement.clone(),
            Expression::Object(_) | Expression::Const(_) | Expression::String(_) => expr.clone(),
            Expression::Operation { name, args, span } => {
                let new_args: Vec<Expression> = args
                    .iter()
                    .map(|a| self.substitute_in_expr(a, var, replacement))
                    .collect();
                Expression::Operation {
                    name: name.clone(),
                    args: new_args,
                    span: span.clone(),
                }
            }
            Expression::Conditional {
                condition,
                then_branch,
                else_branch,
                span,
            } => Expression::Conditional {
                condition: Box::new(self.substitute_in_expr(condition, var, replacement)),
                then_branch: Box::new(self.substitute_in_expr(then_branch, var, replacement)),
                else_branch: Box::new(self.substitute_in_expr(else_branch, var, replacement)),
                span: span.clone(),
            },
            Expression::Quantifier {
                quantifier,
                variables,
                where_clause,
                body,
            } => {
                if variables.iter().any(|v| v.name == var) {
                    return expr.clone();
                }
                Expression::Quantifier {
                    quantifier: quantifier.clone(),
                    variables: variables.clone(),
                    where_clause: where_clause
                        .as_ref()
                        .map(|w| Box::new(self.substitute_in_expr(w, var, replacement))),
                    body: Box::new(self.substitute_in_expr(body, var, replacement)),
                }
            }
            Expression::List(items) => Expression::List(
                items
                    .iter()
                    .map(|i| self.substitute_in_expr(i, var, replacement))
                    .collect(),
            ),
            Expression::Let {
                pattern,
                type_annotation,
                value,
                body,
                span,
            } => {
                let new_value = Box::new(self.substitute_in_expr(value, var, replacement));
                if self.pattern_binds_var(pattern, var) {
                    Expression::Let {
                        pattern: pattern.clone(),
                        type_annotation: type_annotation.clone(),
                        value: new_value,
                        body: body.clone(),
                        span: span.clone(),
                    }
                } else {
                    Expression::Let {
                        pattern: pattern.clone(),
                        type_annotation: type_annotation.clone(),
                        value: new_value,
                        body: Box::new(self.substitute_in_expr(body, var, replacement)),
                        span: span.clone(),
                    }
                }
            }
            Expression::Match {
                scrutinee,
                cases,
                span,
            } => {
                let new_scrutinee = Box::new(self.substitute_in_expr(scrutinee, var, replacement));
                let new_cases = cases
                    .iter()
                    .map(|case| {
                        if self.pattern_binds_var(&case.pattern, var) {
                            case.clone()
                        } else {
                            crate::ast::MatchCase {
                                pattern: case.pattern.clone(),
                                guard: case
                                    .guard
                                    .as_ref()
                                    .map(|g| self.substitute_in_expr(g, var, replacement)),
                                body: self.substitute_in_expr(&case.body, var, replacement),
                            }
                        }
                    })
                    .collect();
                Expression::Match {
                    scrutinee: new_scrutinee,
                    cases: new_cases,
                    span: span.clone(),
                }
            }
            Expression::Ascription {
                expr: inner,
                type_annotation,
            } => Expression::Ascription {
                expr: Box::new(self.substitute_in_expr(inner, var, replacement)),
                type_annotation: type_annotation.clone(),
            },
            Expression::Lambda { params, body, span } => {
                if params.iter().any(|p| p.name == var) {
                    expr.clone()
                } else {
                    Expression::Lambda {
                        params: params.clone(),
                        body: Box::new(self.substitute_in_expr(body, var, replacement)),
                        span: span.clone(),
                    }
                }
            }
            _ => expr.clone(),
        }
    }

    #[cfg(feature = "egg-simplify")]
    fn pattern_binds_var(&self, pattern: &crate::ast::Pattern, var: &str) -> bool {
        use crate::ast::Pattern;
        match pattern {
            Pattern::Variable(name) => name == var,
            Pattern::Constructor { args, .. } => {
                args.iter().any(|p| self.pattern_binds_var(p, var))
            }
            Pattern::As { pattern, binding } => {
                binding == var || self.pattern_binds_var(pattern, var)
            }
            Pattern::Wildcard | Pattern::Constant(_) => false,
        }
    }

    /// Describe the full loaded schema: structures, data types, functions, axioms.
    pub fn describe_schema(&self) -> Value {
        let pp = PrettyPrinter::new();

        let structures: Vec<Value> = self
            .evaluator
            .get_structures()
            .iter()
            .map(|s| {
                let axioms: Vec<Value> = s
                    .members
                    .iter()
                    .filter_map(|m| {
                        if let StructureMember::Axiom { name, proposition } = m {
                            Some(serde_json::json!({
                                "name": name,
                                "kleis": pp.format_expression(proposition),
                            }))
                        } else {
                            None
                        }
                    })
                    .collect();

                let operations: Vec<Value> = s
                    .members
                    .iter()
                    .filter_map(|m| {
                        if let StructureMember::Operation {
                            name,
                            type_signature,
                        } = m
                        {
                            Some(serde_json::json!({
                                "name": name,
                                "type": format!("{}", type_signature),
                            }))
                        } else {
                            None
                        }
                    })
                    .collect();

                let fields: Vec<Value> = s
                    .members
                    .iter()
                    .filter_map(|m| {
                        if let StructureMember::Field { name, type_expr } = m {
                            Some(serde_json::json!({
                                "name": name,
                                "type": format!("{}", type_expr),
                            }))
                        } else {
                            None
                        }
                    })
                    .collect();

                let type_params: Vec<String> = s
                    .type_params
                    .iter()
                    .map(|tp| {
                        if let Some(ref kind) = tp.kind {
                            format!("{} : {}", tp.name, kind)
                        } else {
                            tp.name.clone()
                        }
                    })
                    .collect();

                serde_json::json!({
                    "name": s.name,
                    "type_params": type_params,
                    "axioms": axioms,
                    "operations": operations,
                    "fields": fields,
                    "extends": s.extends_clause.as_ref().map(|e| format!("{}", e)),
                })
            })
            .collect();

        let data_types: Vec<Value> = self
            .evaluator
            .get_data_types()
            .iter()
            .map(|d| {
                let variants: Vec<Value> = d
                    .variants
                    .iter()
                    .map(|v| {
                        let fields: Vec<String> = v
                            .fields
                            .iter()
                            .map(|f| {
                                if let Some(ref name) = f.name {
                                    format!("{}: {}", name, f.type_expr)
                                } else {
                                    format!("{}", f.type_expr)
                                }
                            })
                            .collect();

                        if fields.is_empty() {
                            serde_json::json!({ "name": v.name })
                        } else {
                            serde_json::json!({ "name": v.name, "fields": fields })
                        }
                    })
                    .collect();

                let type_params: Vec<String> = d
                    .type_params
                    .iter()
                    .map(|tp| {
                        if let Some(ref kind) = tp.kind {
                            format!("{} : {}", tp.name, kind)
                        } else {
                            tp.name.clone()
                        }
                    })
                    .collect();

                serde_json::json!({
                    "name": d.name,
                    "type_params": type_params,
                    "variants": variants,
                })
            })
            .collect();

        let functions: Vec<Value> = self
            .evaluator
            .list_functions()
            .iter()
            .map(|name| {
                if let Some(closure) = self.evaluator.get_function(name) {
                    serde_json::json!({
                        "name": name,
                        "params": closure.params,
                        "kleis": pp.format_function(name, closure),
                    })
                } else {
                    serde_json::json!({ "name": name })
                }
            })
            .collect();

        let mut stats = HashMap::new();
        stats.insert("structures", structures.len());
        stats.insert("data_types", data_types.len());
        stats.insert("functions", functions.len());
        let axiom_count: usize = self
            .evaluator
            .get_structures()
            .iter()
            .map(|s| {
                s.members
                    .iter()
                    .filter(|m| matches!(m, StructureMember::Axiom { .. }))
                    .count()
            })
            .sum();
        stats.insert("axioms", axiom_count);

        serde_json::json!({
            "session_file": self.session_file.to_string_lossy(),
            "structures": structures,
            "data_types": data_types,
            "functions": functions,
            "session_history_count": self.session_history.len(),
            "stats": stats,
        })
    }

    /// Load a new theory session with the specified imports.
    ///
    /// Replaces the current session entirely: writes a new session.kleis
    /// with the specified imports, drops the old evaluator, rebuilds.
    pub fn load_theory(&mut self, imports: Vec<String>) -> Result<(), String> {
        let mut content = String::new();
        for import_path in &imports {
            content.push_str(&format!("import \"{}\"\n", import_path));
        }

        std::fs::write(&self.session_file, &content).map_err(|e| {
            format!(
                "Cannot write session file '{}': {}",
                self.session_file.display(),
                e
            )
        })?;

        self.session_history.clear();
        self.rebuild_evaluator()?;

        eprintln!(
            "[kleis-theory] New session with {} imports ({} functions loaded)",
            imports.len(),
            self.evaluator.list_functions().len()
        );

        Ok(())
    }

    /// Save the current session to a named file in the save directory.
    pub fn save_theory(&self, name: &str) -> Result<PathBuf, String> {
        let save_name = if name.ends_with(".kleis") {
            name.to_string()
        } else {
            format!("{}.kleis", name)
        };

        if save_name.contains("..") || save_name.contains('/') || save_name.contains('\\') {
            return Err(format!(
                "Invalid theory name '{}': must be a plain filename (no path separators or '..')",
                name
            ));
        }

        if save_name.contains('\0') {
            return Err(format!(
                "Invalid theory name '{}': contains null byte",
                name
            ));
        }

        let save_path = self.save_dir.join(&save_name);

        // Defense-in-depth: after joining, verify the canonical path is still
        // inside save_dir. Catches anything the string checks above might miss
        // (Unicode normalization tricks, symlink escapes, platform quirks).
        let canonical_dir = self
            .save_dir
            .canonicalize()
            .map_err(|e| format!("Cannot resolve save directory: {}", e))?;
        let canonical_path = save_path
            .parent()
            .unwrap_or(&save_path)
            .canonicalize()
            .map_err(|e| format!("Cannot resolve save path: {}", e))?;
        if !canonical_path.starts_with(&canonical_dir) {
            return Err(format!(
                "Invalid theory name '{}': resolved path escapes save directory",
                name
            ));
        }

        let content = std::fs::read_to_string(&self.session_file)
            .map_err(|e| format!("Cannot read session file: {}", e))?;

        std::fs::write(&save_path, &content)
            .map_err(|e| format!("Cannot write '{}': {}", save_path.display(), e))?;

        eprintln!("[kleis-theory] Theory saved to {}", save_path.display());

        Ok(save_path)
    }

    /// Return the session history (what the agent has submitted, in order).
    pub fn list_session(&self) -> &[String] {
        &self.session_history
    }

    /// Get summary stats.
    pub fn stats(&self) -> HashMap<String, usize> {
        let mut stats = HashMap::new();
        stats.insert(
            "functions".to_string(),
            self.evaluator.list_functions().len(),
        );
        stats.insert(
            "structures".to_string(),
            self.evaluator.get_structures().len(),
        );
        stats.insert(
            "data_types".to_string(),
            self.evaluator.get_data_types().len(),
        );
        stats.insert("session_items".to_string(), self.session_history.len());
        stats
    }

    /// Deep branch-aware simplification (ADR-038).
    ///
    /// Fused expand-decompose-simplify walker: expands functions on demand,
    /// auto-classifies by inspecting the result (logical structure = decompose,
    /// arithmetic = send to egg). Opaque functions are never expanded.
    ///
    /// Post-order depth-first: completes one branch fully before siblings.
    /// Peak memory ~ tree_depth * leaf_chunk_size.
    #[cfg(feature = "egg-simplify")]
    pub fn simplify_deep(
        &self,
        expr: &Expression,
        opaque: &HashSet<String>,
        node_limit: usize,
        iter_limit: usize,
        time_limit_secs: u64,
    ) -> Result<SimplifyDeepResult, String> {
        let initial_nodes = Self::count_expr_nodes(expr);
        let mut stats = DeepStats::default();
        let limits = (node_limit, iter_limit, time_limit_secs);
        let result = self.simplify_deep_walk(expr, opaque, limits, 0, &mut stats)?;
        // Post-processing: hoist Skolem ∃ out of ∀ bodies (∀(o).∃(sk).B → ∃(sk).∀(o).B)
        let result = Self::hoist_skolems_post(&result);
        let final_nodes = Self::count_expr_nodes(&result);
        Ok(SimplifyDeepResult {
            expression: result,
            initial_nodes,
            final_nodes,
            egg_calls: stats.egg_calls,
            expansions: stats.expansions,
            max_depth: stats.max_depth,
            cache_hits: stats.cache_hits,
            nodes_visited: stats.nodes_visited,
        })
    }

    #[cfg(feature = "egg-simplify")]
    fn simplify_deep_walk(
        &self,
        expr: &Expression,
        opaque: &HashSet<String>,
        limits: (usize, usize, u64),
        depth: usize,
        stats: &mut DeepStats,
    ) -> Result<Expression, String> {
        let (node_limit, iter_limit, time_limit_secs) = limits;
        if depth > stats.max_depth {
            stats.max_depth = depth;
        }
        if depth > 200 {
            return Err(format!(
                "simplify_deep: recursion depth exceeded ({})",
                depth
            ));
        }
        stats.nodes_visited += 1;
        stats.maybe_report_progress();

        // Cache check: if we've already simplified this exact subtree, return it
        let subtree_hash = Self::hash_expr(expr);
        let subtree_key = format!("__sub_{}", subtree_hash);
        if let Some(cached) = stats.cache.get(&subtree_key) {
            stats.cache_hits += 1;
            return Ok(cached.clone());
        }

        let result = match expr {
            // STRUCTURAL: logical connectives — decompose, recurse into branches, then run egg on reassembled result
            Expression::Operation { name, args, span }
                if name == "logical_or" && args.len() == 2 =>
            {
                let a = self.simplify_deep_walk(&args[0], opaque, limits, depth + 1, stats)?;
                let b = self.simplify_deep_walk(&args[1], opaque, limits, depth + 1, stats)?;
                let reassembled = Expression::Operation {
                    name: name.clone(),
                    args: vec![a, b],
                    span: span.clone(),
                };
                self.simplify_leaf(
                    &reassembled,
                    opaque,
                    node_limit,
                    iter_limit,
                    time_limit_secs,
                    stats,
                )
            }
            Expression::Operation { name, args, span }
                if name == "logical_and" && args.len() == 2 =>
            {
                let a = self.simplify_deep_walk(&args[0], opaque, limits, depth + 1, stats)?;
                let b = self.simplify_deep_walk(&args[1], opaque, limits, depth + 1, stats)?;
                let reassembled = Expression::Operation {
                    name: name.clone(),
                    args: vec![a, b],
                    span: span.clone(),
                };
                self.simplify_leaf(
                    &reassembled,
                    opaque,
                    node_limit,
                    iter_limit,
                    time_limit_secs,
                    stats,
                )
            }
            Expression::Operation { name, args, span }
                if name == "logical_not" && args.len() == 1 =>
            {
                let a = self.simplify_deep_walk(&args[0], opaque, limits, depth + 1, stats)?;
                Ok(Expression::Operation {
                    name: name.clone(),
                    args: vec![a],
                    span: span.clone(),
                })
            }
            Expression::Operation { name, args, span } if name == "implies" && args.len() == 2 => {
                let a = self.simplify_deep_walk(&args[0], opaque, limits, depth + 1, stats)?;
                let b = self.simplify_deep_walk(&args[1], opaque, limits, depth + 1, stats)?;
                Ok(Expression::Operation {
                    name: name.clone(),
                    args: vec![a, b],
                    span: span.clone(),
                })
            }

            // STRUCTURAL: quantifiers — recurse into body (and where_clause)
            Expression::Quantifier {
                quantifier,
                variables,
                body,
                where_clause,
            } => {
                for var in variables {
                    if let Some(ref ty) = var.type_annotation {
                        stats.type_context.insert(var.name.clone(), ty.clone());
                    }
                }
                let new_body = self.simplify_deep_walk(body, opaque, limits, depth + 1, stats)?;
                let new_wc = match where_clause {
                    Some(wc) => Some(Box::new(self.simplify_deep_walk(
                        wc,
                        opaque,
                        limits,
                        depth + 1,
                        stats,
                    )?)),
                    None => None,
                };
                Ok(Expression::Quantifier {
                    quantifier: quantifier.clone(),
                    variables: variables.clone(),
                    body: Box::new(new_body),
                    where_clause: new_wc,
                })
            }

            // STRUCTURAL: conditionals — recurse into each branch
            Expression::Conditional {
                condition,
                then_branch,
                else_branch,
                span,
            } => {
                let c = self.simplify_deep_walk(condition, opaque, limits, depth + 1, stats)?;
                let t = self.simplify_deep_walk(then_branch, opaque, limits, depth + 1, stats)?;
                let e = self.simplify_deep_walk(else_branch, opaque, limits, depth + 1, stats)?;
                Ok(Expression::Conditional {
                    condition: Box::new(c),
                    then_branch: Box::new(t),
                    else_branch: Box::new(e),
                    span: span.clone(),
                })
            }

            // STRUCTURAL: let bindings — recurse into value and body
            Expression::Let {
                pattern,
                type_annotation,
                value,
                body,
                span,
            } => {
                let new_value = self.simplify_deep_walk(value, opaque, limits, depth + 1, stats)?;
                let new_body = self.simplify_deep_walk(body, opaque, limits, depth + 1, stats)?;
                Ok(Expression::Let {
                    pattern: pattern.clone(),
                    type_annotation: type_annotation.clone(),
                    value: Box::new(new_value),
                    body: Box::new(new_body),
                    span: span.clone(),
                })
            }

            // OPAQUE: function call in opaque set — leave as-is
            Expression::Operation {
                name,
                args: _,
                span: _,
            } if opaque.contains(name.as_str()) => Ok(expr.clone()),

            // OPAQUE: zero-arg object in opaque set — leave as-is
            Expression::Object(name) if opaque.contains(name.as_str()) => Ok(expr.clone()),

            // EXPANDABLE: function call with body in evaluator — expand ONE level, then recurse
            Expression::Operation {
                name,
                args,
                span: _,
            } if self.evaluator.has_function(name) => {
                if let Some(closure) = self.evaluator.get_function(name) {
                    if closure.params.len() == args.len() {
                        stats.expansions += 1;
                        let mut body = closure.body.clone();
                        for (param, arg) in closure.params.iter().zip(args.iter()) {
                            body = self.substitute_in_expr(&body, param, arg);
                        }
                        let body_nodes = Self::count_expr_nodes(&body);
                        if body_nodes > 10_000 {
                            eprintln!(
                                "[simplify_deep] WARNING: {}() expanded to {} nodes at depth {}",
                                name, body_nodes, depth
                            );
                        }
                        Ok(self.simplify_deep_walk(&body, opaque, limits, depth + 1, stats)?)
                    } else {
                        self.simplify_leaf(
                            expr,
                            opaque,
                            node_limit,
                            iter_limit,
                            time_limit_secs,
                            stats,
                        )
                    }
                } else {
                    self.simplify_leaf(expr, opaque, node_limit, iter_limit, time_limit_secs, stats)
                }
            }

            // EXPANDABLE: zero-arg define — expand and recurse
            Expression::Object(name) if self.evaluator.has_function(name) => {
                if let Some(closure) = self.evaluator.get_function(name) {
                    if closure.params.is_empty() {
                        stats.expansions += 1;
                        Ok(self.simplify_deep_walk(
                            &closure.body,
                            opaque,
                            limits,
                            depth + 1,
                            stats,
                        )?)
                    } else {
                        self.simplify_leaf(
                            expr,
                            opaque,
                            node_limit,
                            iter_limit,
                            time_limit_secs,
                            stats,
                        )
                    }
                } else {
                    self.simplify_leaf(expr, opaque, node_limit, iter_limit, time_limit_secs, stats)
                }
            }

            // LEAF: everything else (pure arithmetic, comparisons, constants, BV ops)
            // Recursively process children first (expand any nested expandable calls),
            // then send the result to egg for simplification.
            Expression::Operation { name, args, span } => {
                let new_args: Vec<Expression> = args
                    .iter()
                    .map(|a| self.simplify_deep_walk(a, opaque, limits, depth + 1, stats))
                    .collect::<Result<Vec<_>, _>>()?;
                let rebuilt = Expression::Operation {
                    name: name.clone(),
                    args: new_args,
                    span: span.clone(),
                };
                self.simplify_leaf(
                    &rebuilt,
                    opaque,
                    node_limit,
                    iter_limit,
                    time_limit_secs,
                    stats,
                )
            }
            _ => self.simplify_leaf(expr, opaque, node_limit, iter_limit, time_limit_secs, stats),
        }?;

        stats.cache.insert(subtree_key, result.clone());
        Ok(result)
    }

    /// Send a leaf expression to egg for simplification.
    /// If egg fails (e.g., unsupported node type), return the expression unchanged.
    /// Re-wraps Skolem constants with ∃ bindings to preserve type information.
    #[cfg(feature = "egg-simplify")]
    fn simplify_leaf(
        &self,
        expr: &Expression,
        _opaque: &HashSet<String>,
        node_limit: usize,
        iter_limit: usize,
        time_limit_secs: u64,
        stats: &mut DeepStats,
    ) -> Result<Expression, String> {
        stats.egg_calls += 1;
        match super::egg_simplify::simplify_with_types(
            expr,
            node_limit,
            iter_limit,
            time_limit_secs,
            &stats.type_context,
        ) {
            Ok(result) => {
                let mut expr_out = result.expression;
                for (_orig, sk_name, type_ann) in result.skolem_witnesses.into_iter().rev() {
                    if let Some(ref ty) = type_ann {
                        stats.type_context.insert(sk_name.clone(), ty.clone());
                    }
                    expr_out = Expression::Quantifier {
                        quantifier: crate::ast::QuantifierKind::Exists,
                        variables: vec![crate::ast::QuantifiedVar {
                            name: sk_name,
                            type_annotation: type_ann,
                        }],
                        body: Box::new(expr_out),
                        where_clause: None,
                    };
                }
                Ok(expr_out)
            }
            Err(_) => Ok(expr.clone()),
        }
    }

    /// Post-processing pass: recursively hoist Skolem ∃ out of ∀ bodies.
    /// Traverses the entire expression tree; for each ∀, extracts Skolem ∃
    /// from its body and places them before the ∀.
    #[cfg(feature = "egg-simplify")]
    fn hoist_skolems_post(expr: &Expression) -> Expression {
        match expr {
            Expression::Quantifier {
                quantifier,
                variables,
                body,
                where_clause,
            } => {
                let new_body = Box::new(Self::hoist_skolems_post(body));
                let new_wc = where_clause
                    .as_ref()
                    .map(|wc| Box::new(Self::hoist_skolems_post(wc)));
                if matches!(quantifier, crate::ast::QuantifierKind::ForAll) {
                    let mut hoisted = Vec::new();
                    let inner = Self::hoist_skolem_exists(&new_body, &mut hoisted);
                    if !hoisted.is_empty() {
                        let forall = Expression::Quantifier {
                            quantifier: quantifier.clone(),
                            variables: variables.clone(),
                            body: Box::new(inner),
                            where_clause: new_wc,
                        };
                        let mut result = forall;
                        for var in hoisted.into_iter().rev() {
                            result = Expression::Quantifier {
                                quantifier: crate::ast::QuantifierKind::Exists,
                                variables: vec![var],
                                body: Box::new(result),
                                where_clause: None,
                            };
                        }
                        return result;
                    }
                }
                Expression::Quantifier {
                    quantifier: quantifier.clone(),
                    variables: variables.clone(),
                    body: new_body,
                    where_clause: new_wc,
                }
            }
            Expression::Operation { name, args, span } => Expression::Operation {
                name: name.clone(),
                args: args.iter().map(Self::hoist_skolems_post).collect(),
                span: span.clone(),
            },
            Expression::Conditional {
                condition,
                then_branch,
                else_branch,
                span,
            } => Expression::Conditional {
                condition: Box::new(Self::hoist_skolems_post(condition)),
                then_branch: Box::new(Self::hoist_skolems_post(then_branch)),
                else_branch: Box::new(Self::hoist_skolems_post(else_branch)),
                span: span.clone(),
            },
            _ => expr.clone(),
        }
    }

    /// Recursively hoist Skolem ∃ through logical connectives.
    /// Only hoists variables whose names start with "sk_" (Skolem constants).
    #[cfg(feature = "egg-simplify")]
    fn hoist_skolem_exists(
        expr: &Expression,
        vars: &mut Vec<crate::ast::QuantifiedVar>,
    ) -> Expression {
        match expr {
            // Direct ∃(sk_...) at the top → hoist
            Expression::Quantifier {
                quantifier: crate::ast::QuantifierKind::Exists,
                variables,
                body,
                where_clause: None,
            } if variables.iter().all(|v| v.name.starts_with("sk_")) => {
                vars.extend(variables.clone());
                Self::hoist_skolem_exists(body, vars)
            }
            // implies(cond, ∃(sk_...). body) → hoist the ∃, keep implies
            Expression::Operation { name, args, span } if name == "implies" && args.len() == 2 => {
                let new_consequent = Self::hoist_skolem_exists(&args[1], vars);
                Expression::Operation {
                    name: name.clone(),
                    args: vec![args[0].clone(), new_consequent],
                    span: span.clone(),
                }
            }
            // logical_and(A, ∃(sk_...). B) or logical_and(∃(sk_...). A, B)
            Expression::Operation { name, args, span }
                if name == "logical_and" && args.len() == 2 =>
            {
                let a = Self::hoist_skolem_exists(&args[0], vars);
                let b = Self::hoist_skolem_exists(&args[1], vars);
                Expression::Operation {
                    name: name.clone(),
                    args: vec![a, b],
                    span: span.clone(),
                }
            }
            // logical_or(A, ∃(sk_...). B) or logical_or(∃(sk_...). A, B)
            Expression::Operation { name, args, span }
                if name == "logical_or" && args.len() == 2 =>
            {
                let a = Self::hoist_skolem_exists(&args[0], vars);
                let b = Self::hoist_skolem_exists(&args[1], vars);
                Expression::Operation {
                    name: name.clone(),
                    args: vec![a, b],
                    span: span.clone(),
                }
            }
            _ => expr.clone(),
        }
    }

    /// Compute a structural hash of an expression without allocating strings.
    /// Walks the AST feeding discriminants and leaf values into the hasher.
    #[cfg(feature = "egg-simplify")]
    fn hash_expr(expr: &Expression) -> u64 {
        let mut hasher = DefaultHasher::new();
        Self::hash_expr_into(expr, &mut hasher);
        hasher.finish()
    }

    #[cfg(feature = "egg-simplify")]
    fn hash_expr_into(expr: &Expression, hasher: &mut DefaultHasher) {
        std::mem::discriminant(expr).hash(hasher);
        match expr {
            Expression::Const(s) | Expression::String(s) | Expression::Object(s) => {
                s.hash(hasher);
            }
            Expression::Operation { name, args, .. } => {
                name.hash(hasher);
                args.len().hash(hasher);
                for a in args {
                    Self::hash_expr_into(a, hasher);
                }
            }
            Expression::Quantifier {
                quantifier,
                variables,
                body,
                where_clause,
            } => {
                std::mem::discriminant(quantifier).hash(hasher);
                variables.len().hash(hasher);
                for v in variables {
                    v.name.hash(hasher);
                    v.type_annotation.hash(hasher);
                }
                Self::hash_expr_into(body, hasher);
                if let Some(wc) = where_clause {
                    Self::hash_expr_into(wc, hasher);
                }
            }
            Expression::Conditional {
                condition,
                then_branch,
                else_branch,
                ..
            } => {
                Self::hash_expr_into(condition, hasher);
                Self::hash_expr_into(then_branch, hasher);
                Self::hash_expr_into(else_branch, hasher);
            }
            Expression::Let {
                pattern,
                type_annotation,
                value,
                body,
                ..
            } => {
                format!("{:?}", pattern).hash(hasher);
                type_annotation.hash(hasher);
                Self::hash_expr_into(value, hasher);
                Self::hash_expr_into(body, hasher);
            }
            Expression::List(items) => {
                items.len().hash(hasher);
                for item in items {
                    Self::hash_expr_into(item, hasher);
                }
            }
            Expression::Placeholder { id, hint } => {
                id.hash(hasher);
                hint.hash(hasher);
            }
            Expression::Match {
                scrutinee, cases, ..
            } => {
                Self::hash_expr_into(scrutinee, hasher);
                cases.len().hash(hasher);
                for case in cases {
                    format!("{:?}", case.pattern).hash(hasher);
                    Self::hash_expr_into(&case.body, hasher);
                }
            }
            Expression::Ascription {
                expr: e,
                type_annotation,
            } => {
                Self::hash_expr_into(e, hasher);
                type_annotation.hash(hasher);
            }
            Expression::Lambda { params, body, .. } => {
                params.len().hash(hasher);
                for p in params {
                    p.name.hash(hasher);
                }
                Self::hash_expr_into(body, hasher);
            }
        }
    }

    /// Count AST nodes in an expression (for stats reporting).
    #[cfg(feature = "egg-simplify")]
    fn count_expr_nodes(expr: &Expression) -> usize {
        match expr {
            Expression::Operation { args, .. } => {
                1 + args.iter().map(Self::count_expr_nodes).sum::<usize>()
            }
            Expression::Conditional {
                condition,
                then_branch,
                else_branch,
                ..
            } => {
                1 + Self::count_expr_nodes(condition)
                    + Self::count_expr_nodes(then_branch)
                    + Self::count_expr_nodes(else_branch)
            }
            Expression::Quantifier {
                body, where_clause, ..
            } => {
                1 + Self::count_expr_nodes(body)
                    + where_clause
                        .as_ref()
                        .map_or(0, |wc| Self::count_expr_nodes(wc))
            }
            Expression::Let { value, body, .. } => {
                1 + Self::count_expr_nodes(value) + Self::count_expr_nodes(body)
            }
            Expression::List(items) => 1 + items.iter().map(Self::count_expr_nodes).sum::<usize>(),
            _ => 1,
        }
    }
}

/// Result of `simplify_deep`.
#[cfg(feature = "egg-simplify")]
#[derive(Debug, Clone)]
pub struct SimplifyDeepResult {
    pub expression: Expression,
    pub initial_nodes: usize,
    pub final_nodes: usize,
    pub egg_calls: usize,
    pub expansions: usize,
    pub max_depth: usize,
    pub cache_hits: usize,
    pub nodes_visited: usize,
}

/// Internal stats tracker for the deep simplification walk.
#[cfg(feature = "egg-simplify")]
#[derive(Default)]
struct DeepStats {
    egg_calls: usize,
    expansions: usize,
    max_depth: usize,
    cache_hits: usize,
    nodes_visited: usize,
    cache: HashMap<String, Expression>,
    last_report: Option<std::time::Instant>,
    /// Accumulated type annotations from quantifiers encountered during the walk.
    type_context: HashMap<String, String>,
}

#[cfg(feature = "egg-simplify")]
impl DeepStats {
    fn maybe_report_progress(&mut self) {
        let now = std::time::Instant::now();
        let should_report = match self.last_report {
            None => {
                self.last_report = Some(now);
                false
            }
            Some(last) => now.duration_since(last).as_secs() >= 10,
        };
        if should_report {
            self.last_report = Some(now);
            eprintln!(
                "[simplify_deep] progress: {} nodes visited, {} expansions, {} egg calls, \
                 {} cache hits ({} cached), depth {}",
                self.nodes_visited,
                self.expansions,
                self.egg_calls,
                self.cache_hits,
                self.cache.len(),
                self.max_depth,
            );
        }
    }
}

/// Recursively load imports for a program (adapted from src/bin/kleis.rs).
fn load_imports_recursive(
    program: &Program,
    file_path: &Path,
    evaluator: &mut Evaluator,
    loaded_files: &mut HashSet<PathBuf>,
) -> Result<(), String> {
    let base_dir = file_path.parent().unwrap_or(Path::new("."));

    for item in &program.items {
        if let TopLevel::Import(import_path_str) = item {
            let import_path = Path::new(import_path_str);
            let resolved = if import_path.is_absolute() {
                import_path.to_path_buf()
            } else if import_path_str.starts_with("stdlib/") {
                if let Ok(kleis_root) = std::env::var("KLEIS_ROOT") {
                    let candidate = PathBuf::from(&kleis_root).join(import_path_str);
                    if candidate.exists() {
                        candidate
                    } else {
                        PathBuf::from(import_path_str)
                    }
                } else {
                    PathBuf::from(import_path_str)
                }
            } else {
                base_dir.join(import_path)
            };

            let canonical = resolved
                .canonicalize()
                .map_err(|e| format!("Cannot resolve import '{}': {}", import_path_str, e))?;

            if loaded_files.contains(&canonical) {
                continue;
            }
            loaded_files.insert(canonical.clone());

            let source = std::fs::read_to_string(&canonical)
                .map_err(|e| format!("Cannot read import '{}': {}", import_path_str, e))?;
            let fpath_str = canonical.to_string_lossy().to_string();
            let import_program = parse_kleis_program_with_file(&source, &fpath_str)
                .map_err(|e| format!("Parse error in '{}': {}", import_path_str, e))?;

            load_imports_recursive(&import_program, &canonical, evaluator, loaded_files)?;
            evaluator.load_program_with_file(&import_program, Some(canonical))?;
        }
    }

    Ok(())
}

/// Check if an expression looks like a proposition.
fn is_proposition(expr: &Expression) -> bool {
    match expr {
        Expression::Quantifier { .. } => true,
        Expression::Operation { name, .. } if name == "implies" || name == "→" || name == "⟹" => {
            true
        }
        Expression::Operation { name, .. }
            if name == "and"
                || name == "or"
                || name == "logical_and"
                || name == "logical_or"
                || name == "∧"
                || name == "∨"
                || name == "not"
                || name == "logical_not"
                || name == "¬"
                || name == "iff"
                || name == "⟺"
                || name == "equals"
                || name == "eq"
                || name == "="
                || name == "neq"
                || name == "not_equals"
                || name == "!="
                || name == "≠" =>
        {
            true
        }
        _ => false,
    }
}

/// Convert an AssertResult into an EvalResult.
fn proposition_result(assert_result: &AssertResult) -> EvalResult {
    match assert_result {
        AssertResult::Passed => EvalResult {
            value: Some("true".to_string()),
            verified: Some(true),
            witness: None,
            error: None,
        },
        AssertResult::Verified { witness } => EvalResult {
            value: Some("true (proved by Z3)".to_string()),
            verified: Some(true),
            witness: witness.clone(),
            error: None,
        },
        AssertResult::Failed {
            expected: _,
            actual,
        } => EvalResult {
            value: Some(format!("false (got {})", expression_to_string(actual))),
            verified: Some(false),
            witness: None,
            error: None,
        },
        AssertResult::Disproved { witness } => EvalResult {
            value: Some("false (disproved by Z3)".to_string()),
            verified: Some(false),
            witness: Some(witness.clone()),
            error: None,
        },
        AssertResult::Unknown(msg) => EvalResult {
            value: None,
            verified: None,
            witness: None,
            error: Some(format!("Unknown: {}", msg)),
        },
        AssertResult::InconsistentAxioms => EvalResult {
            value: None,
            verified: Some(false),
            witness: None,
            error: Some(
                "AXIOM INCONSISTENCY: loaded axioms are contradictory — \
                 all assertions would be vacuously true"
                    .to_string(),
            ),
        },
    }
}

/// Convert an Expression to a human-readable string.
fn expression_to_string(expr: &Expression) -> String {
    match expr {
        Expression::String(s) => s.clone(),
        Expression::Const(s) => s.clone(),
        Expression::Object(s) => s.clone(),
        Expression::List(items) => {
            let strs: Vec<String> = items.iter().map(expression_to_string).collect();
            format!("[{}]", strs.join(", "))
        }
        other => format!("{:?}", other),
    }
}

struct ExtractedNames {
    structures: Vec<String>,
    functions: Vec<String>,
    data_types: Vec<String>,
}

/// Extract structure/function/data type names from submitted Kleis source.
fn extract_names_from_source(kleis_source: &str) -> ExtractedNames {
    let mut names = ExtractedNames {
        structures: vec![],
        functions: vec![],
        data_types: vec![],
    };

    if let Ok(program) = parse_kleis_program(kleis_source) {
        for item in &program.items {
            match item {
                TopLevel::StructureDef(s) => names.structures.push(s.name.clone()),
                TopLevel::FunctionDef(f) => names.functions.push(f.name.clone()),
                TopLevel::DataDef(d) => names.data_types.push(d.name.clone()),
                _ => {}
            }
        }
    }

    names
}

#[cfg(test)]
#[cfg(feature = "egg-simplify")]
mod tests {
    use super::*;
    use crate::ast::{Expression, Pattern};
    use crate::config::TheoryConfig;

    fn make_engine() -> TheoryEngine {
        let dir = std::env::temp_dir().join("kleis_test_engine");
        let _ = std::fs::create_dir_all(&dir);
        let config = TheoryConfig {
            workspace_dir: dir.join("workspace").to_string_lossy().to_string(),
            save_dir: dir.join("save").to_string_lossy().to_string(),
        };
        TheoryEngine::new(&config).expect("test engine creation")
    }

    #[test]
    fn substitute_in_let_expression() {
        let engine = make_engine();
        // let d_low = bvand(d, bvconst(1, 5)) in d_low
        let let_expr = Expression::Let {
            pattern: Pattern::Variable("d_low".to_string()),
            type_annotation: None,
            value: Box::new(Expression::Operation {
                name: "bvand".to_string(),
                args: vec![
                    Expression::Object("d".to_string()),
                    Expression::Operation {
                        name: "bvconst".to_string(),
                        args: vec![
                            Expression::Const("1".to_string()),
                            Expression::Const("5".to_string()),
                        ],
                        span: None,
                    },
                ],
                span: None,
            }),
            body: Box::new(Expression::Object("d_low".to_string())),
            span: None,
        };

        let replacement = Expression::Object("dir_r".to_string());
        let result = engine.substitute_in_expr(&let_expr, "d", &replacement);

        // The value should have `d` replaced with `dir_r`
        if let Expression::Let { value, body, .. } = &result {
            if let Expression::Operation { args, .. } = value.as_ref() {
                assert_eq!(
                    args[0],
                    Expression::Object("dir_r".to_string()),
                    "formal param 'd' in value should be replaced with 'dir_r'"
                );
            } else {
                panic!("expected Operation in Let value");
            }
            // body is just `d_low` — no substitution should happen (shadowed)
            assert_eq!(**body, Expression::Object("d_low".to_string()));
        } else {
            panic!("expected Let expression");
        }
    }

    #[test]
    fn substitute_in_let_body_when_not_shadowed() {
        let engine = make_engine();
        // let x = bvconst(0, 5) in bvadd(x, d)
        let let_expr = Expression::Let {
            pattern: Pattern::Variable("x".to_string()),
            type_annotation: None,
            value: Box::new(Expression::Operation {
                name: "bvconst".to_string(),
                args: vec![
                    Expression::Const("0".to_string()),
                    Expression::Const("5".to_string()),
                ],
                span: None,
            }),
            body: Box::new(Expression::Operation {
                name: "bvadd".to_string(),
                args: vec![
                    Expression::Object("x".to_string()),
                    Expression::Object("d".to_string()),
                ],
                span: None,
            }),
            span: None,
        };

        let replacement = Expression::Object("dir_r".to_string());
        let result = engine.substitute_in_expr(&let_expr, "d", &replacement);

        if let Expression::Let { body, .. } = &result {
            if let Expression::Operation { args, .. } = body.as_ref() {
                assert_eq!(
                    args[0],
                    Expression::Object("x".to_string()),
                    "x should NOT be substituted"
                );
                assert_eq!(
                    args[1],
                    Expression::Object("dir_r".to_string()),
                    "'d' in body should be replaced with 'dir_r'"
                );
            } else {
                panic!("expected Operation in body");
            }
        } else {
            panic!("expected Let expression");
        }
    }

    #[test]
    fn substitute_does_not_enter_shadowed_let() {
        let engine = make_engine();
        // let d = bvconst(0, 5) in bvadd(d, cell)
        // Substituting d -> dir_r should NOT change body because `let d` shadows it
        let let_expr = Expression::Let {
            pattern: Pattern::Variable("d".to_string()),
            type_annotation: None,
            value: Box::new(Expression::Operation {
                name: "bvconst".to_string(),
                args: vec![
                    Expression::Const("0".to_string()),
                    Expression::Const("5".to_string()),
                ],
                span: None,
            }),
            body: Box::new(Expression::Operation {
                name: "bvadd".to_string(),
                args: vec![
                    Expression::Object("d".to_string()),
                    Expression::Object("cell".to_string()),
                ],
                span: None,
            }),
            span: None,
        };

        let replacement = Expression::Object("dir_r".to_string());
        let result = engine.substitute_in_expr(&let_expr, "d", &replacement);

        if let Expression::Let { body, .. } = &result {
            if let Expression::Operation { args, .. } = body.as_ref() {
                assert_eq!(
                    args[0],
                    Expression::Object("d".to_string()),
                    "'d' in body should NOT be replaced — it's shadowed by let d"
                );
            } else {
                panic!("expected Operation in body");
            }
        } else {
            panic!("expected Let expression");
        }
    }
}

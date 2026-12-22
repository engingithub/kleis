//! Pretty-Printer for Kleis Expressions
//!
//! Converts AST back to human-readable Kleis source code.
//! Used for `:export` command in REPL and debugging.
//!
//! ## Example
//!
//! ```ignore
//! use kleis::pretty_print::PrettyPrinter;
//!
//! let expr = Expression::Operation {
//!     name: "plus".to_string(),
//!     args: vec![Expression::Object("x".into()), Expression::Const("1".into())],
//! };
//!
//! let pp = PrettyPrinter::new();
//! println!("{}", pp.format_expression(&expr));
//! // Output: x + 1
//! ```

use crate::ast::{Expression, MatchCase, Pattern, QuantifiedVar, QuantifierKind};
use crate::evaluator::Closure;
use crate::kleis_ast::{
    DataDef, ExampleBlock, ExampleStatement, FunctionDef, ImplMember, Implementation,
    ImplementsDef, OperationDecl, Program, StructureDef, StructureMember, TopLevel, TypeAlias,
    WhereConstraint,
};

/// Pretty-printer configuration
pub struct PrettyPrinter {
    /// Indentation string (default: 4 spaces)
    indent: String,
}

impl Default for PrettyPrinter {
    fn default() -> Self {
        Self::new()
    }
}

impl PrettyPrinter {
    /// Create a new pretty-printer with default settings
    pub fn new() -> Self {
        PrettyPrinter {
            indent: "    ".to_string(),
        }
    }

    /// Create a pretty-printer with custom indentation
    pub fn with_indent(indent: &str) -> Self {
        PrettyPrinter {
            indent: indent.to_string(),
        }
    }

    /// Format a function definition
    /// Note: Always use single-line format for valid round-trip parsing.
    pub fn format_function(&self, name: &str, closure: &Closure) -> String {
        self.format_definition(
            name,
            &closure.params,
            &closure.param_types,
            closure.type_annotation.as_ref(),
            &closure.body,
        )
    }

    /// Format an expression to Kleis source code
    pub fn format_expression(&self, expr: &Expression) -> String {
        self.format_at_depth(expr, 0)
    }

    /// Format an expression at a given indentation depth
    /// This is the core recursive method that tracks nesting level
    fn format_at_depth(&self, expr: &Expression, depth: usize) -> String {
        match expr {
            Expression::Const(s) => s.clone(),

            Expression::String(s) => format!("\"{}\"", s),

            Expression::Object(name) => name.clone(),

            Expression::Operation { name, args, .. } => {
                self.format_operation_at_depth(name, args, depth)
            }

            Expression::Placeholder { hint, .. } => {
                format!("□{}", hint)
            }

            Expression::Match {
                scrutinee, cases, ..
            } => self.format_match_at_depth(scrutinee, cases, depth),

            Expression::List(items) => {
                let formatted: Vec<String> = items
                    .iter()
                    .map(|e| self.format_at_depth(e, depth))
                    .collect();
                format!("[{}]", formatted.join(", "))
            }

            Expression::Quantifier {
                quantifier,
                variables,
                where_clause,
                body,
                ..
            } => self.format_quantifier_at_depth(
                quantifier,
                variables,
                where_clause.as_deref(),
                body,
                depth,
            ),

            Expression::Conditional {
                condition,
                then_branch,
                else_branch,
                ..
            } => self.format_conditional_at_depth(condition, then_branch, else_branch, depth),

            Expression::Let {
                pattern,
                type_annotation,
                value,
                body,
                ..
            } => self.format_let_at_depth(pattern, type_annotation.as_deref(), value, body, depth),

            Expression::Ascription {
                expr,
                type_annotation,
            } => {
                let inner = self.format_at_depth(expr, depth);
                format!("({}) : {}", inner, type_annotation)
            }

            Expression::Lambda { params, body, .. } => {
                let param_strs: Vec<_> = params
                    .iter()
                    .map(|p| {
                        if let Some(ty) = &p.type_annotation {
                            format!("({} : {})", p.name, ty)
                        } else {
                            p.name.clone()
                        }
                    })
                    .collect();
                let body_str = self.format_at_depth(body, depth);
                format!("λ {} . {}", param_strs.join(" "), body_str)
            }
        }
    }

    /// Format an operation (handles infix operators specially)
    fn format_operation_at_depth(&self, name: &str, args: &[Expression], depth: usize) -> String {
        // Infix binary operators
        // Note: Use ASCII versions for comparison operators for valid round-trip parsing
        let infix_op = match name {
            "plus" | "add" => Some("+"),
            "minus" | "subtract" => Some("-"),
            "times" | "multiply" => Some("*"),
            "divide" | "div" => Some("/"),
            "power" | "pow" => Some("^"),
            "equals" | "eq" => Some("="),
            "not_equals" | "neq" => Some("!="),
            "less_than" | "lt" => Some("<"),
            "greater_than" | "gt" => Some(">"),
            "leq" => Some("<="),
            "geq" => Some(">="),
            "and" | "logical_and" => Some("∧"),
            "or" | "logical_or" => Some("∨"),
            "implies" => Some("⟹"),
            "compose" => Some("∘"),
            "bullet" | "op" => Some("*"),
            // Rational number operations
            "rational_add" => Some("+"),
            "rational_sub" => Some("-"),
            "rational_mul" => Some("×"),
            "rational_div" => Some("÷"),
            "rational_lt" => Some("<"),
            "rational_le" => Some("≤"),
            "rational_gt" => Some(">"),
            "rational_ge" => Some("≥"),
            // String operations
            "concat" | "str_concat" => Some("++"),
            _ => None,
        };

        if let Some(op) = infix_op
            && args.len() == 2
        {
            let left = self.format_at_depth(&args[0], depth);
            let right = self.format_at_depth(&args[1], depth);
            return format!(
                "{} {} {}",
                self.maybe_paren(&args[0], &left, Some(name)),
                op,
                self.maybe_paren(&args[1], &right, Some(name))
            );
        }

        // Prefix unary operators
        match name {
            "neg" | "negate" if args.len() == 1 => {
                let arg = self.format_at_depth(&args[0], depth);
                return format!("-{}", self.maybe_paren(&args[0], &arg, Some("__unary__")));
            }
            "not" | "logical_not" if args.len() == 1 => {
                let arg = self.format_at_depth(&args[0], depth);
                return format!("¬{}", self.maybe_paren(&args[0], &arg, Some("__unary__")));
            }
            "neg_rational" if args.len() == 1 => {
                let arg = self.format_at_depth(&args[0], depth);
                return format!("-{}", self.maybe_paren(&args[0], &arg, Some("__unary__")));
            }
            _ => {}
        }

        // Special formatting for rational(n, d) -> n/d
        if name == "rational" && args.len() == 2 {
            let numer = self.format_at_depth(&args[0], depth);
            let denom = self.format_at_depth(&args[1], depth);
            return format!("{}/{}", numer, denom);
        }

        // Special formatting for Matrix(m, n, [elements]) -> matrix([[row1], [row2], ...])
        // This provides a more readable nested-list representation
        if name == "Matrix" && args.len() >= 3 {
            // Extract dimensions
            if let (Expression::Const(m_str), Expression::Const(n_str)) = (&args[0], &args[1])
                && let (Ok(m), Ok(n)) = (m_str.parse::<usize>(), n_str.parse::<usize>())
            {
                // Get elements from the 3rd argument (should be a List)
                let elements: Vec<String> = match &args[2] {
                    Expression::List(elems) => elems
                        .iter()
                        .map(|e| self.format_at_depth(e, depth))
                        .collect(),
                    _ => {
                        // Fallback: collect remaining args
                        args[2..]
                            .iter()
                            .map(|e| self.format_at_depth(e, depth))
                            .collect()
                    }
                };

                // Verify we have the right number of elements
                if elements.len() == m * n {
                    // Build nested row representation
                    let rows: Vec<String> = (0..m)
                        .map(|i| {
                            let row_elements: Vec<&str> = elements[i * n..(i + 1) * n]
                                .iter()
                                .map(|s| s.as_str())
                                .collect();
                            format!("[{}]", row_elements.join(", "))
                        })
                        .collect();
                    return format!("matrix([{}])", rows.join(", "));
                }
            }
        }

        // Generic function call
        if args.is_empty() {
            name.to_string()
        } else {
            let formatted_args: Vec<String> = args
                .iter()
                .map(|a| self.format_at_depth(a, depth))
                .collect();
            format!("{}({})", name, formatted_args.join(", "))
        }
    }

    /// Format a match expression with proper indentation
    fn format_match_at_depth(
        &self,
        scrutinee: &Expression,
        cases: &[MatchCase],
        depth: usize,
    ) -> String {
        let scrutinee_str = self.format_at_depth(scrutinee, depth);

        // For many cases, use multi-line format
        if cases.len() > 3 {
            let indent = self.indent.repeat(depth + 1);
            let cases_str: Vec<String> = cases
                .iter()
                .map(|c| {
                    let pattern = self.format_pattern(&c.pattern);
                    let body = self.format_at_depth(&c.body, depth + 1);
                    // Grammar v0.8: Handle guard
                    let guard_str = self.format_guard(&c.guard, depth + 1);
                    format!("{}  {}{} => {}", indent, pattern, guard_str, body)
                })
                .collect();
            format!(
                "match {} {{\n{}\n{}}}",
                scrutinee_str,
                cases_str.join("\n"),
                self.indent.repeat(depth)
            )
        } else {
            // Short match: single line
            let cases_str: Vec<String> = cases
                .iter()
                .map(|c| {
                    let pattern = self.format_pattern(&c.pattern);
                    let body = self.format_at_depth(&c.body, depth);
                    // Grammar v0.8: Handle guard
                    let guard_str = self.format_guard(&c.guard, depth);
                    format!("{}{} => {}", pattern, guard_str, body)
                })
                .collect();
            format!("match {} {{ {} }}", scrutinee_str, cases_str.join(" | "))
        }
    }

    /// Format a guard expression (Grammar v0.8)
    fn format_guard(&self, guard: &Option<Expression>, depth: usize) -> String {
        match guard {
            Some(g) => format!(" if {}", self.format_at_depth(g, depth)),
            None => String::new(),
        }
    }

    /// Format a pattern
    fn format_pattern(&self, pattern: &Pattern) -> String {
        Self::format_pattern_inner(pattern)
    }

    /// Inner pattern formatting (static to avoid clippy warning about self in recursion)
    /// Grammar v0.8: Added As-pattern support
    fn format_pattern_inner(pattern: &Pattern) -> String {
        match pattern {
            Pattern::Wildcard => "_".to_string(),
            Pattern::Variable(name) => name.clone(),
            Pattern::Constant(val) => val.clone(),
            Pattern::Constructor { name, args } => {
                if args.is_empty() {
                    name.clone()
                } else {
                    let formatted_args: Vec<String> =
                        args.iter().map(Self::format_pattern_inner).collect();
                    format!("{}({})", name, formatted_args.join(", "))
                }
            }
            // Grammar v0.8: As-pattern
            Pattern::As { pattern, binding } => {
                format!("{} as {}", Self::format_pattern_inner(pattern), binding)
            }
        }
    }

    /// Format a quantifier with depth tracking
    fn format_quantifier_at_depth(
        &self,
        quantifier: &QuantifierKind,
        variables: &[QuantifiedVar],
        where_clause: Option<&Expression>,
        body: &Expression,
        depth: usize,
    ) -> String {
        let quant_sym = match quantifier {
            QuantifierKind::ForAll => "∀",
            QuantifierKind::Exists => "∃",
        };

        let vars_str: Vec<String> = variables
            .iter()
            .map(|v| {
                if let Some(ty) = &v.type_annotation {
                    format!("{} : {}", v.name, ty)
                } else {
                    v.name.clone()
                }
            })
            .collect();

        let vars_part = format!("{}({})", quant_sym, vars_str.join(", "));

        let where_part = if let Some(cond) = where_clause {
            format!(" where {}", self.format_at_depth(cond, depth))
        } else {
            String::new()
        };

        let body_str = self.format_at_depth(body, depth);

        format!("{}{}. {}", vars_part, where_part, body_str)
    }

    /// Format a conditional with hierarchical indentation
    /// The AST structure drives the formatting:
    /// - Simple conditionals stay on one line
    /// - Chained if-else uses aligned format
    /// - Deeply nested expressions get properly indented
    fn format_conditional_at_depth(
        &self,
        condition: &Expression,
        then_branch: &Expression,
        else_branch: &Expression,
        depth: usize,
    ) -> String {
        let cond = self.format_at_depth(condition, depth);
        let then_str = self.format_at_depth(then_branch, depth);

        // Check if this is a chained if-else (else branch is another conditional)
        let is_chained_else = matches!(else_branch, Expression::Conditional { .. });

        // Format else branch - chained conditionals stay at same depth for alignment
        let else_str = self.format_at_depth(else_branch, depth);

        // Check if we should use multi-line format
        let total_len = cond.len() + then_str.len() + else_str.len();
        let indent_str = self.indent.repeat(depth);

        if is_chained_else {
            // Chained if-else: put each branch on its own line
            // Format: if cond then result\nelse if cond2 then result2\nelse result3
            format!(
                "if {} then {}\n{}else {}",
                cond, then_str, indent_str, else_str
            )
        } else if total_len > 60 {
            // Long expression: use multi-line with proper indentation
            format!(
                "if {} then {}\n{}else {}",
                cond, then_str, indent_str, else_str
            )
        } else {
            // Short expression: single line
            format!("if {} then {} else {}", cond, then_str, else_str)
        }
    }

    /// Format a let binding with depth tracking (Grammar v0.8: supports patterns)
    fn format_let_at_depth(
        &self,
        pattern: &crate::ast::Pattern,
        type_annotation: Option<&str>,
        value: &Expression,
        body: &Expression,
        depth: usize,
    ) -> String {
        let value_str = self.format_at_depth(value, depth);
        let body_str = self.format_at_depth(body, depth);
        let pattern_str = self.format_pattern(pattern);

        // Build the let binding with optional type annotation
        // Note: type annotations only make sense for simple Variable patterns
        let binding = match type_annotation {
            Some(ty) => format!("{} : {}", pattern_str, ty),
            None => pattern_str,
        };

        // For complex bodies, use multi-line format
        if body_str.contains('\n') {
            let indent_str = self.indent.repeat(depth);
            format!(
                "let {} = {} in\n{}{}",
                binding, value_str, indent_str, body_str
            )
        } else {
            format!("let {} = {} in {}", binding, value_str, body_str)
        }
    }

    /// Add parentheses around complex expressions when needed.
    /// `parent_op` is the name of the enclosing infix operation (if any),
    /// used to avoid redundant parens for associative/higher-precedence children.
    fn maybe_paren(&self, expr: &Expression, formatted: &str, parent_op: Option<&str>) -> String {
        match expr {
            Expression::Operation { name, args, .. } if args.len() == 2 => {
                let is_infix = matches!(
                    name.as_str(),
                    "plus"
                        | "add"
                        | "minus"
                        | "subtract"
                        | "times"
                        | "multiply"
                        | "divide"
                        | "div"
                        | "power"
                        | "pow"
                        | "equals"
                        | "eq"
                        | "not_equals"
                        | "neq"
                        | "less_than"
                        | "lt"
                        | "greater_than"
                        | "gt"
                        | "leq"
                        | "geq"
                        | "and"
                        | "or"
                        | "logical_and"
                        | "logical_or"
                        | "implies"
                        | "compose"
                        | "bullet"
                        | "op"
                        // Rational operations
                        | "rational_add"
                        | "rational_sub"
                        | "rational_mul"
                        | "rational_div"
                        | "rational_lt"
                        | "rational_le"
                        | "rational_gt"
                        | "rational_ge"
                        // String operations
                        | "concat"
                        | "str_concat"
                );
                if !is_infix {
                    return formatted.to_string();
                }
                let child_prec = Self::precedence(name);
                let parent_prec = parent_op.map(Self::precedence).unwrap_or(0);
                if child_prec >= parent_prec {
                    formatted.to_string()
                } else {
                    format!("({})", formatted)
                }
            }
            Expression::Conditional { .. } => format!("({})", formatted),
            _ => formatted.to_string(),
        }
    }

    /// Operator precedence levels (higher = binds tighter).
    fn precedence(op: &str) -> u8 {
        match op {
            "implies" => 1,
            "or" | "logical_or" => 2,
            "and" | "logical_and" => 3,
            "equals" | "eq" | "not_equals" | "neq" | "less_than" | "lt" | "greater_than" | "gt"
            | "leq" | "geq" => 4,
            "plus" | "add" | "minus" | "subtract" | "rational_add" | "rational_sub" | "concat"
            | "str_concat" => 5,
            "times" | "multiply" | "divide" | "div" | "rational_mul" | "rational_div" => 6,
            "power" | "pow" => 7,
            "compose" | "bullet" | "op" => 8,
            _ => 10,
        }
    }

    /// Indent all lines of a string
    /// Reserved for future multi-line formatting when parser supports it
    #[allow(dead_code)]
    fn indent_lines(&self, s: &str, levels: usize) -> String {
        let prefix: String = self.indent.repeat(levels);
        s.lines()
            .map(|line| format!("{}{}", prefix, line))
            .collect::<Vec<_>>()
            .join("\n")
    }

    /// Format a data type definition
    /// Example: data Bool = True | False
    /// Example: data Option(T) = None | Some(T)
    pub fn format_data_def(&self, data_def: &DataDef) -> String {
        let name = &data_def.name;

        // Format type parameters if any
        let params = if data_def.type_params.is_empty() {
            String::new()
        } else {
            let param_strs: Vec<String> = data_def
                .type_params
                .iter()
                .map(|p| {
                    if let Some(ref kind) = p.kind {
                        format!("{}: {}", p.name, kind)
                    } else {
                        p.name.clone()
                    }
                })
                .collect();
            format!("({})", param_strs.join(", "))
        };

        // Format variants
        let variants: Vec<String> = data_def
            .variants
            .iter()
            .map(|v| {
                if v.fields.is_empty() {
                    v.name.clone()
                } else {
                    let fields: Vec<String> = v
                        .fields
                        .iter()
                        .map(|f| Self::format_type_expr(&f.type_expr))
                        .collect();
                    format!("{}({})", v.name, fields.join(", "))
                }
            })
            .collect();

        format!("data {}{} = {}", name, params, variants.join(" | "))
    }

    /// Format a type expression
    fn format_type_expr(type_expr: &crate::kleis_ast::TypeExpr) -> String {
        use crate::kleis_ast::TypeExpr;
        match type_expr {
            TypeExpr::Named(name) => name.clone(),
            TypeExpr::Parametric(name, args) => {
                let args_str: Vec<String> = args.iter().map(Self::format_type_expr).collect();
                format!("{}({})", name, args_str.join(", "))
            }
            TypeExpr::Function(input, output) => {
                format!(
                    "{} → {}",
                    Self::format_type_expr(input),
                    Self::format_type_expr(output)
                )
            }
            TypeExpr::Product(types) => {
                let types_str: Vec<String> = types.iter().map(Self::format_type_expr).collect();
                format!("({})", types_str.join(", "))
            }
            TypeExpr::Var(name) => name.clone(),
            TypeExpr::ForAll { vars, body } => {
                let vars_str: Vec<String> = vars
                    .iter()
                    .map(|(name, ty)| format!("{}: {}", name, Self::format_type_expr(ty)))
                    .collect();
                format!(
                    "∀({}). {}",
                    vars_str.join(", "),
                    Self::format_type_expr(body)
                )
            }
            TypeExpr::DimExpr(dim) => Self::format_dim_expr(dim),
        }
    }

    /// Format a dimension expression
    fn format_dim_expr(dim: &crate::kleis_ast::DimExpr) -> String {
        use crate::kleis_ast::DimExpr;
        match dim {
            DimExpr::Lit(n) => n.to_string(),
            DimExpr::Var(name) => name.clone(),
            DimExpr::Add(left, right) => {
                format!(
                    "{}+{}",
                    Self::format_dim_expr(left),
                    Self::format_dim_expr(right)
                )
            }
            DimExpr::Sub(left, right) => {
                format!(
                    "{}-{}",
                    Self::format_dim_expr(left),
                    Self::format_dim_expr(right)
                )
            }
            DimExpr::Mul(left, right) => {
                format!(
                    "{}*{}",
                    Self::format_dim_expr(left),
                    Self::format_dim_expr(right)
                )
            }
            DimExpr::Div(left, right) => {
                format!(
                    "{}/{}",
                    Self::format_dim_expr(left),
                    Self::format_dim_expr(right)
                )
            }
            DimExpr::Pow(left, right) => {
                format!(
                    "{}^{}",
                    Self::format_dim_expr(left),
                    Self::format_dim_expr(right)
                )
            }
            DimExpr::Call(name, args) => {
                let args_str: Vec<String> = args.iter().map(Self::format_dim_expr).collect();
                format!("{}({})", name, args_str.join(", "))
            }
        }
    }

    /// Format a structure definition
    /// Example:
    /// ```kleis
    /// structure Monoid(M) {
    ///     element identity : M
    ///     operation op : M -> M -> M
    ///     axiom left_identity : ∀(x : M). op(identity, x) = x
    /// }
    /// ```
    pub fn format_structure(&self, structure: &StructureDef) -> String {
        let name = &structure.name;

        // Format type parameters if any
        let params = if structure.type_params.is_empty() {
            String::new()
        } else {
            let param_strs: Vec<String> = structure
                .type_params
                .iter()
                .map(|p| {
                    if let Some(ref kind) = p.kind {
                        format!("{}: {}", p.name, kind)
                    } else {
                        p.name.clone()
                    }
                })
                .collect();
            format!("({})", param_strs.join(", "))
        };

        // Format extends clause if any
        let extends = if let Some(ref parent) = structure.extends_clause {
            format!(" extends {}", Self::format_type_expr(parent))
        } else {
            String::new()
        };

        // Format over clause if any
        let over = if let Some(ref field_type) = structure.over_clause {
            format!(" over {}", Self::format_type_expr(field_type))
        } else {
            String::new()
        };

        // Format members
        let members_str = self.format_structure_members(&structure.members, 1);

        format!(
            "structure {}{}{}{} {{\n{}\n}}",
            name, params, extends, over, members_str
        )
    }

    /// Format structure members with proper indentation
    fn format_structure_members(&self, members: &[StructureMember], level: usize) -> String {
        let indent = self.indent.repeat(level);
        let lines: Vec<String> = members
            .iter()
            .map(|m| format!("{}{}", indent, self.format_structure_member(m, level)))
            .collect();
        lines.join("\n")
    }

    /// Format a single structure member
    fn format_structure_member(&self, member: &StructureMember, level: usize) -> String {
        match member {
            StructureMember::Field { name, type_expr } => {
                format!("element {} : {}", name, Self::format_type_expr(type_expr))
            }
            StructureMember::Operation {
                name,
                type_signature,
            } => {
                format!(
                    "operation {} : {}",
                    name,
                    Self::format_type_expr(type_signature)
                )
            }
            StructureMember::Axiom { name, proposition } => {
                format!("axiom {} : {}", name, self.format_expression(proposition))
            }
            StructureMember::NestedStructure {
                name,
                structure_type,
                members,
            } => {
                let nested_members = self.format_structure_members(members, level + 1);
                format!(
                    "structure {} : {} {{\n{}\n{}}}",
                    name,
                    Self::format_type_expr(structure_type),
                    nested_members,
                    self.indent.repeat(level)
                )
            }
            StructureMember::FunctionDef(func_def) => {
                let params = func_def.params.join(", ");
                let body = self.format_expression(&func_def.body);
                format!("define {}({}) = {}", func_def.name, params, body)
            }
        }
    }

    /// Format a type alias
    /// Example: type Real = ℝ
    pub fn format_type_alias(&self, alias: &TypeAlias) -> String {
        if alias.params.is_empty() {
            format!(
                "type {} = {}",
                alias.name,
                Self::format_type_expr(&alias.type_expr)
            )
        } else {
            // v0.91: Parameterized type alias
            let params_str = alias
                .params
                .iter()
                .map(|p| {
                    if let Some(ref kind) = p.kind {
                        format!("{}: {}", p.name, kind)
                    } else {
                        p.name.clone()
                    }
                })
                .collect::<Vec<_>>()
                .join(", ");
            format!(
                "type {}({}) = {}",
                alias.name,
                params_str,
                Self::format_type_expr(&alias.type_expr)
            )
        }
    }

    /// Format an operation declaration
    /// Example: operation add : ℝ × ℝ → ℝ
    pub fn format_operation_decl(&self, op: &OperationDecl) -> String {
        format!(
            "operation {} : {}",
            op.name,
            Self::format_type_expr(&op.type_signature)
        )
    }

    /// Format a function definition (AST version)
    /// Example: define double(x) = x + x
    /// Example: define square(x: ℝ): ℝ = x * x
    pub fn format_function_def(&self, func: &FunctionDef) -> String {
        self.format_definition(
            &func.name,
            &func.params,
            &func.param_types,
            func.type_annotation.as_ref(),
            &func.body,
        )
    }

    fn format_definition(
        &self,
        name: &str,
        names: &[String],
        types: &[Option<crate::kleis_ast::TypeExpr>],
        result: Option<&crate::kleis_ast::TypeExpr>,
        expr: &Expression,
    ) -> String {
        let params = names
            .iter()
            .enumerate()
            .map(|(i, name)| match types.get(i) {
                Some(Some(ty)) => format!("{name}: {}", Self::format_type_expr(ty)),
                _ => name.clone(),
            })
            .collect::<Vec<_>>()
            .join(", ");
        let body = self.format_expression(expr);

        let type_annotation = if let Some(ty) = result {
            format!(": {}", Self::format_type_expr(ty))
        } else {
            String::new()
        };

        if body.contains('\n') {
            let indented_body = body
                .lines()
                .enumerate()
                .map(|(i, line)| {
                    if i == 0 {
                        line.to_string()
                    } else {
                        format!("{}{}", self.indent, line)
                    }
                })
                .collect::<Vec<_>>()
                .join("\n");
            format!(
                "define {}({}){} =\n{}{}",
                name, params, type_annotation, self.indent, indented_body
            )
        } else {
            format!("define {}({}){} = {}", name, params, type_annotation, body)
        }
    }

    /// Format an implements block
    /// Example:
    /// ```kleis
    /// implements Numeric(ℝ) {
    ///     element zero = 0
    ///     operation abs = builtin_abs
    /// }
    /// ```
    pub fn format_implements(&self, impl_def: &ImplementsDef) -> String {
        let type_args: Vec<String> = impl_def
            .type_args
            .iter()
            .map(Self::format_type_expr)
            .collect();

        let over_clause = if let Some(ref over) = impl_def.over_clause {
            format!(" over {}", Self::format_type_expr(over))
        } else {
            String::new()
        };

        let where_clause = if let Some(ref constraints) = impl_def.where_clause {
            let constraints_str: Vec<String> = constraints
                .iter()
                .map(|c| self.format_where_constraint(c))
                .collect();
            format!(" where {}", constraints_str.join(", "))
        } else {
            String::new()
        };

        let members_str = self.format_impl_members(&impl_def.members);

        format!(
            "implements {}({}){}{} {{\n{}\n}}",
            impl_def.structure_name,
            type_args.join(", "),
            over_clause,
            where_clause,
            members_str
        )
    }

    /// Format a where constraint
    fn format_where_constraint(&self, constraint: &WhereConstraint) -> String {
        let args: Vec<String> = constraint
            .type_args
            .iter()
            .map(Self::format_type_expr)
            .collect();
        format!("{}({})", constraint.structure_name, args.join(", "))
    }

    /// Format implementation members
    fn format_impl_members(&self, members: &[ImplMember]) -> String {
        let lines: Vec<String> = members
            .iter()
            .map(|m| format!("{}{}", self.indent, self.format_impl_member(m)))
            .collect();
        lines.join("\n")
    }

    /// Format a single implementation member
    fn format_impl_member(&self, member: &ImplMember) -> String {
        match member {
            ImplMember::Element { name, value } => {
                format!("element {} = {}", name, self.format_expression(value))
            }
            ImplMember::Operation {
                name,
                implementation,
            } => match implementation {
                Implementation::Builtin(builtin_name) => {
                    format!("operation {} = {}", name, builtin_name)
                }
                Implementation::Inline { params, body } => {
                    let params_str = params.join(", ");
                    format!(
                        "operation {}({}) = {}",
                        name,
                        params_str,
                        self.format_expression(body)
                    )
                }
            },
        }
    }

    /// Format an entire program
    /// Outputs all top-level declarations separated by blank lines
    pub fn format_program(&self, program: &Program) -> String {
        let formatted: Vec<String> = program
            .items
            .iter()
            .map(|item| self.format_toplevel(item))
            .collect();
        formatted.join("\n\n")
    }

    /// Format a single top-level declaration
    pub fn format_toplevel(&self, item: &TopLevel) -> String {
        match item {
            TopLevel::Import(path) => format!("import \"{}\"", path),
            TopLevel::StructureDef(s) => self.format_structure(s),
            TopLevel::ImplementsDef(i) => self.format_implements(i),
            TopLevel::DataDef(d) => self.format_data_def(d),
            TopLevel::OperationDecl(o) => self.format_operation_decl(o),
            TopLevel::FunctionDef(f) => self.format_function_def(f),
            TopLevel::TypeAlias(a) => self.format_type_alias(a),
            TopLevel::ExampleBlock(e) => self.format_example_block(e),
        }
    }

    /// Format an example block (v0.93)
    pub fn format_example_block(&self, example: &ExampleBlock) -> String {
        let mut result = format!("example \"{}\" {{\n", example.name);

        for stmt in &example.statements {
            result.push_str("    ");
            result.push_str(&self.format_example_statement(stmt));
            result.push('\n');
        }

        result.push('}');
        result
    }

    /// Format a statement within an example block
    fn format_example_statement(&self, stmt: &ExampleStatement) -> String {
        match stmt {
            ExampleStatement::Let {
                name,
                type_annotation,
                value,
                location: _,
            } => {
                let type_part = match type_annotation {
                    Some(te) => format!(" : {}", Self::format_type_expr(te)),
                    None => String::new(),
                };
                // Check if value is just the name (symbolic declaration)
                let is_symbolic = match value {
                    Expression::Object(obj_name) => obj_name == name,
                    _ => false,
                };
                if is_symbolic {
                    format!("let {}{}", name, type_part)
                } else {
                    format!(
                        "let {}{} = {}",
                        name,
                        type_part,
                        self.format_expression(value)
                    )
                }
            }
            ExampleStatement::Assert {
                condition,
                location: _,
            } => {
                format!("assert({})", self.format_expression(condition))
            }
            ExampleStatement::Expr { expr, location: _ } => self.format_expression(expr),
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_format_const() {
        let pp = PrettyPrinter::new();
        let expr = Expression::Const("42".to_string());
        assert_eq!(pp.format_expression(&expr), "42");
    }

    #[test]
    fn test_format_object() {
        let pp = PrettyPrinter::new();
        let expr = Expression::Object("x".to_string());
        assert_eq!(pp.format_expression(&expr), "x");
    }

    #[test]
    fn test_format_infix_plus() {
        let pp = PrettyPrinter::new();
        let expr = Expression::Operation {
            name: "plus".to_string(),
            args: vec![
                Expression::Object("x".to_string()),
                Expression::Const("1".to_string()),
            ],
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "x + 1");
    }

    #[test]
    fn test_format_function_call() {
        let pp = PrettyPrinter::new();
        let expr = Expression::Operation {
            name: "sin".to_string(),
            args: vec![Expression::Object("x".to_string())],
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "sin(x)");
    }

    #[test]
    fn test_format_conditional() {
        let pp = PrettyPrinter::new();
        let expr = Expression::Conditional {
            condition: Box::new(Expression::Operation {
                name: "gt".to_string(),
                args: vec![
                    Expression::Object("x".to_string()),
                    Expression::Const("0".to_string()),
                ],
                span: None,
            }),
            then_branch: Box::new(Expression::Object("x".to_string())),
            else_branch: Box::new(Expression::Operation {
                name: "neg".to_string(),
                args: vec![Expression::Object("x".to_string())],
                span: None,
            }),
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "if x > 0 then x else -x");
    }

    #[test]
    fn test_format_let() {
        let pp = PrettyPrinter::new();
        let expr = Expression::Let {
            pattern: Pattern::Variable("y".to_string()),
            type_annotation: None,
            value: Box::new(Expression::Const("5".to_string())),
            body: Box::new(Expression::Operation {
                name: "plus".to_string(),
                args: vec![
                    Expression::Object("y".to_string()),
                    Expression::Object("y".to_string()),
                ],
                span: None,
            }),
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "let y = 5 in y + y");
    }

    #[test]
    fn test_format_let_with_type() {
        let pp = PrettyPrinter::new();
        let expr = Expression::Let {
            pattern: Pattern::Variable("x".to_string()),
            type_annotation: Some("ℝ".to_string()),
            value: Box::new(Expression::Const("5".to_string())),
            body: Box::new(Expression::Object("x".to_string())),
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "let x : ℝ = 5 in x");
    }

    #[test]
    fn test_format_match() {
        let pp = PrettyPrinter::new();
        let expr = Expression::Match {
            scrutinee: Box::new(Expression::Object("x".to_string())),
            cases: vec![
                MatchCase {
                    pattern: Pattern::Constant("0".to_string()),
                    guard: None,
                    body: Expression::Const("1".to_string()),
                },
                MatchCase {
                    pattern: Pattern::Wildcard,
                    guard: None,
                    body: Expression::Const("0".to_string()),
                },
            ],
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "match x { 0 => 1 | _ => 0 }");
    }

    /// Grammar v0.8: Test match with pattern guards
    #[test]
    fn test_format_match_with_guard() {
        let pp = PrettyPrinter::new();
        let expr = Expression::Match {
            scrutinee: Box::new(Expression::Object("x".to_string())),
            cases: vec![
                MatchCase {
                    pattern: Pattern::variable("n".to_string()),
                    // Guard: n < 0
                    guard: Some(Expression::Operation {
                        name: "lt".to_string(),
                        args: vec![
                            Expression::Object("n".to_string()),
                            Expression::Const("0".to_string()),
                        ],
                        span: None,
                    }),
                    body: Expression::Const("negative".to_string()),
                },
                MatchCase {
                    pattern: Pattern::Wildcard,
                    guard: None,
                    body: Expression::Const("non-negative".to_string()),
                },
            ],
            span: None,
        };
        assert_eq!(
            pp.format_expression(&expr),
            "match x { n if n < 0 => negative | _ => non-negative }"
        );
    }

    /// Grammar v0.8: Test as-pattern formatting
    #[test]
    fn test_format_as_pattern() {
        let pp = PrettyPrinter::new();
        // Pattern: Cons(h, t) as whole
        let as_pattern = Pattern::as_pattern(
            Pattern::Constructor {
                name: "Cons".to_string(),
                args: vec![
                    Pattern::variable("h".to_string()),
                    Pattern::variable("t".to_string()),
                ],
            },
            "whole".to_string(),
        );
        assert_eq!(pp.format_pattern(&as_pattern), "Cons(h, t) as whole");
    }

    /// Grammar v0.8: Test let destructuring formatting
    #[test]
    fn test_format_let_destructuring() {
        let pp = PrettyPrinter::new();
        // let Point(x, y) = p in x + y
        let expr = Expression::Let {
            pattern: Pattern::Constructor {
                name: "Point".to_string(),
                args: vec![
                    Pattern::variable("x".to_string()),
                    Pattern::variable("y".to_string()),
                ],
            },
            type_annotation: None,
            value: Box::new(Expression::Object("p".to_string())),
            body: Box::new(Expression::Operation {
                name: "plus".to_string(),
                args: vec![
                    Expression::Object("x".to_string()),
                    Expression::Object("y".to_string()),
                ],
                span: None,
            }),
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "let Point(x, y) = p in x + y");
    }

    #[test]
    fn test_format_function() {
        let pp = PrettyPrinter::new();
        let closure = Closure {
            param_types: vec![None],
            type_annotation: None,
            params: vec!["x".to_string()],
            body: Expression::Operation {
                name: "plus".to_string(),
                args: vec![
                    Expression::Object("x".to_string()),
                    Expression::Object("x".to_string()),
                ],
                span: None,
            },
            env: std::collections::HashMap::new(),
            span: None,
            file: None,
        };
        assert_eq!(
            pp.format_function("double", &closure),
            "define double(x) = x + x"
        );
    }

    #[test]
    fn test_format_type_alias_simple() {
        use crate::kleis_ast::TypeExpr;
        let pp = PrettyPrinter::new();
        let alias = TypeAlias {
            name: "Real".to_string(),
            params: vec![],
            type_expr: TypeExpr::Named("ℝ".to_string()),
        };
        assert_eq!(pp.format_type_alias(&alias), "type Real = ℝ");
    }

    #[test]
    fn test_format_type_alias_parametric() {
        use crate::kleis_ast::TypeExpr;
        let pp = PrettyPrinter::new();
        let alias = TypeAlias {
            name: "Point".to_string(),
            params: vec![],
            type_expr: TypeExpr::Parametric(
                "Vector".to_string(),
                vec![
                    TypeExpr::Named("2".to_string()),
                    TypeExpr::Named("ℝ".to_string()),
                ],
            ),
        };
        assert_eq!(pp.format_type_alias(&alias), "type Point = Vector(2, ℝ)");
    }

    #[test]
    fn test_format_operation_decl() {
        use crate::kleis_ast::TypeExpr;
        let pp = PrettyPrinter::new();
        let op = OperationDecl {
            name: "add".to_string(),
            type_signature: TypeExpr::Function(
                Box::new(TypeExpr::Named("ℝ".to_string())),
                Box::new(TypeExpr::Named("ℝ".to_string())),
            ),
        };
        assert_eq!(pp.format_operation_decl(&op), "operation add : ℝ → ℝ");
    }

    #[test]
    fn typed_define_round_trips() {
        let source = "define pick(x, y: BitVec(256)): BitVec256 = y";
        let def = crate::kleis_parser::KleisParser::new(source)
            .parse_function_def()
            .unwrap();
        let printer = PrettyPrinter::new();
        assert_eq!(printer.format_function_def(&def), source);
        let mut evaluator = crate::evaluator::Evaluator::new();
        evaluator.load_function_def(&def).unwrap();
        assert_eq!(
            printer.format_function("pick", evaluator.get_function("pick").unwrap()),
            source
        );
    }

    #[test]
    fn test_format_function_def() {
        let pp = PrettyPrinter::new();
        let func = FunctionDef {
            param_types: vec![None],
            name: "double".to_string(),
            params: vec!["x".to_string()],
            type_annotation: None,
            body: Expression::Operation {
                name: "times".to_string(),
                args: vec![
                    Expression::Object("x".to_string()),
                    Expression::Const("2".to_string()),
                ],
                span: None,
            },
            span: None,
        };
        assert_eq!(pp.format_function_def(&func), "define double(x) = x * 2");
    }

    #[test]
    fn test_format_function_def_with_type() {
        use crate::kleis_ast::TypeExpr;
        let pp = PrettyPrinter::new();
        let func = FunctionDef {
            param_types: vec![None],
            name: "square".to_string(),
            params: vec!["x".to_string()],
            type_annotation: Some(TypeExpr::Named("ℝ".to_string())),
            body: Expression::Operation {
                name: "times".to_string(),
                args: vec![
                    Expression::Object("x".to_string()),
                    Expression::Object("x".to_string()),
                ],
                span: None,
            },
            span: None,
        };
        assert_eq!(pp.format_function_def(&func), "define square(x): ℝ = x * x");
    }

    #[test]
    fn test_format_implements() {
        let pp = PrettyPrinter::new();
        use crate::kleis_ast::TypeExpr;
        let impl_def = ImplementsDef {
            structure_name: "Numeric".to_string(),
            type_args: vec![TypeExpr::Named("ℝ".to_string())],
            members: vec![
                ImplMember::Element {
                    name: "zero".to_string(),
                    value: Expression::Const("0".to_string()),
                },
                ImplMember::Operation {
                    name: "abs".to_string(),
                    implementation: Implementation::Builtin("builtin_abs".to_string()),
                },
            ],
            over_clause: None,
            where_clause: None,
        };
        let result = pp.format_implements(&impl_def);
        assert!(result.contains("implements Numeric(ℝ)"));
        assert!(result.contains("element zero = 0"));
        assert!(result.contains("operation abs = builtin_abs"));
    }

    #[test]
    fn test_format_implements_with_inline() {
        let pp = PrettyPrinter::new();
        use crate::kleis_ast::TypeExpr;
        let impl_def = ImplementsDef {
            structure_name: "Numeric".to_string(),
            type_args: vec![TypeExpr::Named("ℝ".to_string())],
            members: vec![ImplMember::Operation {
                name: "negate".to_string(),
                implementation: Implementation::Inline {
                    params: vec!["x".to_string()],
                    body: Expression::Operation {
                        name: "times".to_string(),
                        args: vec![
                            Expression::Const("-1".to_string()),
                            Expression::Object("x".to_string()),
                        ],
                        span: None,
                    },
                },
            }],
            over_clause: None,
            where_clause: None,
        };
        let result = pp.format_implements(&impl_def);
        // Output is "-1 * x" (constants don't get parenthesized)
        assert!(result.contains("operation negate(x) = -1 * x"));
    }

    #[test]
    fn test_format_program() {
        use crate::kleis_ast::TypeExpr;
        let pp = PrettyPrinter::new();
        let program = Program {
            items: vec![
                TopLevel::TypeAlias(TypeAlias {
                    name: "Real".to_string(),
                    params: vec![],
                    type_expr: TypeExpr::Named("ℝ".to_string()),
                }),
                TopLevel::OperationDecl(OperationDecl {
                    name: "square".to_string(),
                    type_signature: TypeExpr::Function(
                        Box::new(TypeExpr::Named("Real".to_string())),
                        Box::new(TypeExpr::Named("Real".to_string())),
                    ),
                }),
            ],
        };
        let result = pp.format_program(&program);
        assert!(result.contains("type Real = ℝ"));
        assert!(result.contains("operation square : Real → Real"));
    }

    // === Rational number pretty printing tests ===

    #[test]
    fn test_format_rational_constructor() {
        let pp = PrettyPrinter::new();
        // rational(1, 2) should print as "1/2"
        let expr = Expression::Operation {
            name: "rational".to_string(),
            args: vec![
                Expression::Const("1".to_string()),
                Expression::Const("2".to_string()),
            ],
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "1/2");
    }

    #[test]
    fn test_format_rational_add() {
        let pp = PrettyPrinter::new();
        // rational_add(a, b) should print as "a + b"
        let expr = Expression::Operation {
            name: "rational_add".to_string(),
            args: vec![
                Expression::Object("a".to_string()),
                Expression::Object("b".to_string()),
            ],
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "a + b");
    }

    #[test]
    fn test_format_rational_mul() {
        let pp = PrettyPrinter::new();
        // rational_mul(a, b) should print as "a × b"
        let expr = Expression::Operation {
            name: "rational_mul".to_string(),
            args: vec![
                Expression::Object("a".to_string()),
                Expression::Object("b".to_string()),
            ],
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "a × b");
    }

    #[test]
    fn test_format_neg_rational() {
        let pp = PrettyPrinter::new();
        // neg_rational(q) should print as "-q"
        let expr = Expression::Operation {
            name: "neg_rational".to_string(),
            args: vec![Expression::Object("q".to_string())],
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "-q");
    }

    // === String operation pretty printing tests ===

    #[test]
    fn test_format_string_literal() {
        let pp = PrettyPrinter::new();
        let expr = Expression::String("hello world".to_string());
        assert_eq!(pp.format_expression(&expr), "\"hello world\"");
    }

    #[test]
    fn test_format_string_concat() {
        let pp = PrettyPrinter::new();
        // concat(a, b) should print as "a ++ b"
        let expr = Expression::Operation {
            name: "concat".to_string(),
            args: vec![
                Expression::String("hello".to_string()),
                Expression::String(" world".to_string()),
            ],
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "\"hello\" ++ \" world\"");
    }

    // === Operator precedence / parenthesization tests ===

    #[test]
    fn test_or_inside_and_gets_parenthesized() {
        let pp = PrettyPrinter::new();
        // and(A, or(B, C)) must print as "A ∧ (B ∨ C)", not "A ∧ B ∨ C"
        let expr = Expression::Operation {
            name: "and".to_string(),
            args: vec![
                Expression::Object("A".to_string()),
                Expression::Operation {
                    name: "or".to_string(),
                    args: vec![
                        Expression::Object("B".to_string()),
                        Expression::Object("C".to_string()),
                    ],
                    span: None,
                },
            ],
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "A ∧ (B ∨ C)");
    }

    #[test]
    fn test_logical_or_inside_logical_and_gets_parenthesized() {
        let pp = PrettyPrinter::new();
        // logical_and(A, logical_or(B, C)) must print as "A ∧ (B ∨ C)"
        let expr = Expression::Operation {
            name: "logical_and".to_string(),
            args: vec![
                Expression::Object("A".to_string()),
                Expression::Operation {
                    name: "logical_or".to_string(),
                    args: vec![
                        Expression::Object("B".to_string()),
                        Expression::Object("C".to_string()),
                    ],
                    span: None,
                },
            ],
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "A ∧ (B ∨ C)");
    }

    #[test]
    fn test_implies_inside_and_gets_parenthesized() {
        let pp = PrettyPrinter::new();
        // and(A, implies(B, C)) must print as "A ∧ (B ⟹ C)"
        let expr = Expression::Operation {
            name: "and".to_string(),
            args: vec![
                Expression::Object("A".to_string()),
                Expression::Operation {
                    name: "implies".to_string(),
                    args: vec![
                        Expression::Object("B".to_string()),
                        Expression::Object("C".to_string()),
                    ],
                    span: None,
                },
            ],
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "A ∧ (B ⟹ C)");
    }

    #[test]
    fn test_and_inside_or_no_parens_needed() {
        let pp = PrettyPrinter::new();
        // or(and(A, B), C) — AND binds tighter, so no extra parens needed
        // for correct parsing (though maybe_paren adds them conservatively)
        let expr = Expression::Operation {
            name: "or".to_string(),
            args: vec![
                Expression::Operation {
                    name: "and".to_string(),
                    args: vec![
                        Expression::Object("A".to_string()),
                        Expression::Object("B".to_string()),
                    ],
                    span: None,
                },
                Expression::Object("C".to_string()),
            ],
            span: None,
        };
        let result = pp.format_expression(&expr);
        // Conservative: parentheses around AND child are acceptable
        assert!(
            result == "(A ∧ B) ∨ C" || result == "A ∧ B ∨ C",
            "Got: {}",
            result
        );
    }

    #[test]
    fn test_roundtrip_or_inside_and() {
        use crate::kleis_parser::KleisParser;

        let pp = PrettyPrinter::new();
        // logical_and(X, logical_or(Y, Z)) — the critical case from Bellman K2
        let expr = Expression::Operation {
            name: "logical_and".to_string(),
            args: vec![
                Expression::Object("legal_check".to_string()),
                Expression::Operation {
                    name: "logical_or".to_string(),
                    args: vec![
                        Expression::Object("opening_case".to_string()),
                        Expression::Object("normal_case".to_string()),
                    ],
                    span: None,
                },
            ],
            span: None,
        };

        let formatted = pp.format_expression(&expr);

        // Parse it back
        let mut parser = KleisParser::new(&formatted);
        let parsed = parser.parse().expect("Should parse round-trip expression");

        // The top-level must still be AND, not OR
        match &parsed {
            Expression::Operation { name, args, .. } => {
                assert!(
                    name == "logical_and" || name == "and",
                    "Top-level should be AND, got: {}",
                    name
                );
                assert_eq!(args.len(), 2);
                // The second arg must be OR
                match &args[1] {
                    Expression::Operation { name, .. } => {
                        assert!(
                            name == "logical_or" || name == "or",
                            "Second arg should be OR, got: {}",
                            name
                        );
                    }
                    _ => panic!("Second arg should be OR operation, got: {:?}", args[1]),
                }
            }
            _ => panic!("Expected AND operation at top level, got: {:?}", parsed),
        }
    }

    #[test]
    fn test_roundtrip_or_with_equals_inside_and_chain() {
        use crate::kleis_parser::KleisParser;

        let pp = PrettyPrinter::new();
        // Mimics the real egg output structure:
        // and(and(and(bvult(t,16), bvuge(p,1)), bvule(p,4)), or(eq(p,1), and(eq(p,2), rest)))
        let expr = Expression::Operation {
            name: "logical_and".to_string(),
            args: vec![
                Expression::Operation {
                    name: "logical_and".to_string(),
                    args: vec![
                        Expression::Operation {
                            name: "logical_and".to_string(),
                            args: vec![
                                Expression::Operation {
                                    name: "bvult".to_string(),
                                    args: vec![
                                        Expression::Object("target".to_string()),
                                        Expression::Operation {
                                            name: "bvconst".to_string(),
                                            args: vec![
                                                Expression::Const("16".to_string()),
                                                Expression::Const("5".to_string()),
                                            ],
                                            span: None,
                                        },
                                    ],
                                    span: None,
                                },
                                Expression::Operation {
                                    name: "bvuge".to_string(),
                                    args: vec![
                                        Expression::Object("piece".to_string()),
                                        Expression::Operation {
                                            name: "bvconst".to_string(),
                                            args: vec![
                                                Expression::Const("1".to_string()),
                                                Expression::Const("3".to_string()),
                                            ],
                                            span: None,
                                        },
                                    ],
                                    span: None,
                                },
                            ],
                            span: None,
                        },
                        Expression::Operation {
                            name: "bvule".to_string(),
                            args: vec![
                                Expression::Object("piece".to_string()),
                                Expression::Operation {
                                    name: "bvconst".to_string(),
                                    args: vec![
                                        Expression::Const("4".to_string()),
                                        Expression::Const("3".to_string()),
                                    ],
                                    span: None,
                                },
                            ],
                            span: None,
                        },
                    ],
                    span: None,
                },
                Expression::Operation {
                    name: "logical_or".to_string(),
                    args: vec![
                        Expression::Operation {
                            name: "equals".to_string(),
                            args: vec![
                                Expression::Object("piece".to_string()),
                                Expression::Operation {
                                    name: "bvconst".to_string(),
                                    args: vec![
                                        Expression::Const("1".to_string()),
                                        Expression::Const("3".to_string()),
                                    ],
                                    span: None,
                                },
                            ],
                            span: None,
                        },
                        Expression::Operation {
                            name: "logical_and".to_string(),
                            args: vec![
                                Expression::Operation {
                                    name: "equals".to_string(),
                                    args: vec![
                                        Expression::Object("piece".to_string()),
                                        Expression::Operation {
                                            name: "bvconst".to_string(),
                                            args: vec![
                                                Expression::Const("2".to_string()),
                                                Expression::Const("3".to_string()),
                                            ],
                                            span: None,
                                        },
                                    ],
                                    span: None,
                                },
                                Expression::Object("rest".to_string()),
                            ],
                            span: None,
                        },
                    ],
                    span: None,
                },
            ],
            span: None,
        };

        let formatted = pp.format_expression(&expr);
        eprintln!("Formatted: {}", formatted);

        // Parse it back
        let mut parser = KleisParser::new(&formatted);
        let parsed = parser.parse().expect("Should parse round-trip expression");

        // The top-level must still be AND, not OR
        match &parsed {
            Expression::Operation { name, args, .. } => {
                assert!(
                    name == "logical_and" || name == "and",
                    "Top-level should be AND, got: {} (formatted was: {})",
                    name,
                    formatted
                );
                assert_eq!(args.len(), 2, "Top-level AND should have 2 args");
            }
            _ => panic!("Expected AND operation at top level, got: {:?}", parsed),
        }
    }

    // === BitVec operation pretty printing tests ===

    #[test]
    fn test_format_bvand() {
        let pp = PrettyPrinter::new();
        let expr = Expression::Operation {
            name: "bvand".to_string(),
            args: vec![
                Expression::Object("x".to_string()),
                Expression::Object("y".to_string()),
            ],
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "bvand(x, y)");
    }

    #[test]
    fn test_format_bvor() {
        let pp = PrettyPrinter::new();
        let expr = Expression::Operation {
            name: "bvor".to_string(),
            args: vec![
                Expression::Object("x".to_string()),
                Expression::Object("y".to_string()),
            ],
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "bvor(x, y)");
    }

    #[test]
    fn test_format_bvxor() {
        let pp = PrettyPrinter::new();
        let expr = Expression::Operation {
            name: "bvxor".to_string(),
            args: vec![
                Expression::Object("x".to_string()),
                Expression::Object("y".to_string()),
            ],
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "bvxor(x, y)");
    }

    #[test]
    fn test_format_bvnot() {
        let pp = PrettyPrinter::new();
        let expr = Expression::Operation {
            name: "bvnot".to_string(),
            args: vec![Expression::Object("x".to_string())],
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "bvnot(x)");
    }

    #[test]
    fn test_format_bvshl() {
        let pp = PrettyPrinter::new();
        let expr = Expression::Operation {
            name: "bvshl".to_string(),
            args: vec![
                Expression::Object("x".to_string()),
                Expression::Const("2".to_string()),
            ],
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "bvshl(x, 2)");
    }

    #[test]
    fn test_format_bvlshr() {
        let pp = PrettyPrinter::new();
        let expr = Expression::Operation {
            name: "bvlshr".to_string(),
            args: vec![
                Expression::Object("x".to_string()),
                Expression::Const("1".to_string()),
            ],
            span: None,
        };
        assert_eq!(pp.format_expression(&expr), "bvlshr(x, 1)");
    }

    // =========================================================================
    // Round-trip tests (format → parse → compare)
    // These verify that exported expressions can be re-loaded
    // =========================================================================

    #[test]
    fn test_roundtrip_list_literal() {
        use crate::kleis_parser::KleisParser;

        let pp = PrettyPrinter::new();

        // Simple list
        let expr = Expression::List(vec![
            Expression::Const("1".to_string()),
            Expression::Const("2".to_string()),
            Expression::Const("3".to_string()),
        ]);

        let formatted = pp.format_expression(&expr);
        assert_eq!(formatted, "[1, 2, 3]");

        // Parse it back
        let mut parser = KleisParser::new(&formatted);
        let parsed = parser.parse().expect("Should parse list literal");

        // Verify structure matches
        match parsed {
            Expression::List(items) => {
                assert_eq!(items.len(), 3);
            }
            _ => panic!("Expected List, got {:?}", parsed),
        }
    }

    #[test]
    fn test_roundtrip_nested_list_matrix() {
        use crate::kleis_parser::KleisParser;

        let pp = PrettyPrinter::new();

        // 2x2 matrix as nested list: [[1, 2], [3, 4]]
        let expr = Expression::List(vec![
            Expression::List(vec![
                Expression::Const("1".to_string()),
                Expression::Const("2".to_string()),
            ]),
            Expression::List(vec![
                Expression::Const("3".to_string()),
                Expression::Const("4".to_string()),
            ]),
        ]);

        let formatted = pp.format_expression(&expr);
        assert_eq!(formatted, "[[1, 2], [3, 4]]");

        // Parse it back
        let mut parser = KleisParser::new(&formatted);
        let parsed = parser.parse().expect("Should parse nested list (matrix)");

        // Verify structure matches
        match parsed {
            Expression::List(rows) => {
                assert_eq!(rows.len(), 2);
                match &rows[0] {
                    Expression::List(cols) => assert_eq!(cols.len(), 2),
                    _ => panic!("Expected inner List"),
                }
            }
            _ => panic!("Expected List, got {:?}", parsed),
        }
    }

    #[test]
    fn test_roundtrip_matrix_as_operation() {
        use crate::kleis_parser::KleisParser;

        let pp = PrettyPrinter::new();

        // Generic operation: SomeOp(a, b, [1, 2, 3])
        let expr = Expression::Operation {
            name: "SomeOp".to_string(),
            args: vec![
                Expression::Object("a".to_string()),
                Expression::Object("b".to_string()),
                Expression::List(vec![
                    Expression::Const("1".to_string()),
                    Expression::Const("2".to_string()),
                    Expression::Const("3".to_string()),
                ]),
            ],
            span: None,
        };

        let formatted = pp.format_expression(&expr);
        assert_eq!(formatted, "SomeOp(a, b, [1, 2, 3])");

        // Parse it back
        let mut parser = KleisParser::new(&formatted);
        let parsed = parser.parse().expect("Should parse operation with list");

        // Verify structure matches
        match parsed {
            Expression::Operation { name, args, .. } => {
                assert_eq!(name, "SomeOp");
                assert_eq!(args.len(), 3);
                match &args[2] {
                    Expression::List(elems) => assert_eq!(elems.len(), 3),
                    _ => panic!("Expected List as 3rd arg"),
                }
            }
            _ => panic!("Expected Operation, got {:?}", parsed),
        }
    }

    #[test]
    fn test_roundtrip_binding_as_define() {
        use crate::kleis_parser::parse_kleis_program;

        let pp = PrettyPrinter::new();

        // Simulate what export does: define x = [1, 2, 3]
        // (We use 'define' because 'let' is not a top-level statement)
        let expr = Expression::List(vec![
            Expression::Const("1".to_string()),
            Expression::Const("2".to_string()),
            Expression::Const("3".to_string()),
        ]);

        let formatted = pp.format_expression(&expr);
        let define_stmt = format!("define x = {}", formatted);

        // Parse as a program
        let program = parse_kleis_program(&define_stmt).expect("Should parse define statement");

        // Verify we got a function definition
        assert_eq!(program.functions().len(), 1);
        assert_eq!(program.functions()[0].name, "x");
    }
}

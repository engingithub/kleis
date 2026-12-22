//! Static constraints for concrete bit-vector widths. Missing information stays
//! unknown, so unrelated or polymorphic expressions need no solver or evaluation.
use crate::ast::{Expression as E, Pattern};
use crate::kleis_ast::{ExampleStatement, FunctionDef, Program, TopLevel, TypeExpr};
use crate::kleis_parser::parse_type_expr;
use crate::type_context::TypeContextBuilder;
use crate::type_inference::{Type, bitvec_operation};
use std::collections::HashMap;

#[derive(Clone, Debug, Default)]
pub(super) enum Shape {
    #[default]
    Unknown,
    Vector(u32),
    Applied(String, Vec<Shape>),
    Parameter(String),
}
type Scope = HashMap<String, Shape>;

impl Shape {
    fn from_type(ty: &TypeExpr) -> Result<Self, String> {
        use TypeExpr::*;
        match ty {
            Named(n) | Var(n) => {
                if let Some(w) = crate::kleis_ast::parse_bitvec_width(n) {
                    return Self::vector(w);
                }
                if n.strip_prefix("BitVec")
                    .or_else(|| n.strip_prefix("BV"))
                    .is_some_and(|s| !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit()))
                {
                    return Err(format!("invalid bit-vector width in {n}"));
                }
                Ok(Self::Parameter(n.clone()))
            }
            Parametric(n, params) if matches!(n.as_str(), "BitVec" | "BV") => {
                let [Named(width)] = params.as_slice() else {
                    return if matches!(params.as_slice(), [DimExpr(_) | Var(_)]) {
                        Ok(Self::Unknown)
                    } else {
                        Err(format!("invalid bit-vector width in {ty}"))
                    };
                };
                if width.bytes().all(|b| b.is_ascii_digit()) {
                    Self::vector(
                        width
                            .parse()
                            .map_err(|_| format!("invalid bit-vector width in {ty}"))?,
                    )
                } else {
                    Ok(Self::Unknown)
                }
            }
            Parametric(n, args) => Ok(Self::Applied(
                n.clone(),
                args.iter().map(Self::from_type).collect::<Result<_, _>>()?,
            )),
            _ => Ok(Self::Unknown),
        }
    }

    fn vector(w: u32) -> Result<Self, String> {
        if w == 0 {
            Err("bit-vector width must be positive".into())
        } else {
            Ok(Self::Vector(w))
        }
    }

    pub(super) fn inferred(&self) -> Option<Type> {
        if let Self::Vector(w) = self {
            Some(Type::bitvec(Type::NatValue(*w as usize)))
        } else {
            None
        }
    }

    fn compare(&self, actual: &Self, at: &str) -> Result<(), String> {
        match (self, actual) {
            (Self::Vector(a), Self::Vector(b)) if a != b => {
                Err(format!("{at}: expected BitVec({a}), got BitVec({b})"))
            }
            (Self::Applied(n, x), Self::Applied(m, y)) if n == m => {
                for (a, b) in x.iter().zip(y) {
                    a.compare(b, at)?;
                }
                Ok(())
            }
            _ => Ok(()),
        }
    }

    fn known_or(self, other: Self) -> Self {
        if matches!(self, Self::Unknown | Self::Parameter(_)) {
            other
        } else {
            self
        }
    }
}

#[derive(Default)]
struct Signature {
    params: Vec<Shape>,
    result: Shape,
    // Data constructor parameters, in declaration order.
    generics: Vec<String>,
}

#[derive(Default)]
pub(super) struct Widths {
    signatures: HashMap<String, Signature>,
    bindings: Scope,
}

impl Widths {
    pub(super) fn shape(ctx: &TypeContextBuilder, ty: &TypeExpr) -> Result<Shape, String> {
        Shape::from_type(&ctx.normalize_type_expr(ty)?)
    }

    fn annotation(ctx: &TypeContextBuilder, ann: Option<&str>) -> Result<Shape, String> {
        match ann {
            Some(text) => Self::shape(ctx, &parse_type_expr(text).map_err(|e| e.to_string())?),
            None => Ok(Shape::Unknown),
        }
    }

    fn signature(ctx: &TypeContextBuilder, def: &FunctionDef) -> Result<Signature, String> {
        let params = (0..def.params.len())
            .map(|i| {
                def.param_types
                    .get(i)
                    .and_then(Option::as_ref)
                    .map(|t| Self::shape(ctx, t))
                    .transpose()
                    .map(Option::unwrap_or_default)
            })
            .collect::<Result<_, _>>()?;
        let result = def
            .type_annotation
            .as_ref()
            .map(|t| Self::shape(ctx, t))
            .transpose()?
            .unwrap_or_default();
        Ok(Signature {
            params,
            result,
            ..Default::default()
        })
    }

    pub(super) fn register(&mut self, ctx: &TypeContextBuilder, p: &Program) -> Result<(), String> {
        for item in &p.items {
            match item {
                TopLevel::FunctionDef(def) => {
                    self.signatures
                        .insert(def.name.clone(), Self::signature(ctx, def)?);
                }
                TopLevel::OperationDecl(op) => {
                    let ty = ctx.normalize_type_expr(&op.type_signature)?;
                    let mut ret = &ty;
                    let mut params = Vec::new();
                    while let TypeExpr::ForAll { body, .. } = ret {
                        ret = body;
                    }
                    while let TypeExpr::Function(domain, result) = ret {
                        match domain.as_ref() {
                            TypeExpr::Product(ts) => {
                                for t in ts {
                                    params.push(Shape::from_type(t)?);
                                }
                            }
                            t => params.push(Shape::from_type(t)?),
                        }
                        ret = result;
                    }
                    self.signatures.insert(
                        op.name.clone(),
                        Signature {
                            params,
                            result: Shape::from_type(ret)?,
                            ..Default::default()
                        },
                    );
                }
                TopLevel::DataDef(data) => {
                    for variant in &data.variants {
                        let params = variant
                            .fields
                            .iter()
                            .map(|f| Self::shape(ctx, &f.type_expr))
                            .collect::<Result<_, _>>()?;
                        self.signatures.insert(
                            variant.name.clone(),
                            Signature {
                                params,
                                result: Shape::Applied(data.name.clone(), vec![]),
                                generics: data.type_params.iter().map(|t| t.name.clone()).collect(),
                            },
                        );
                    }
                }
                TopLevel::TypeAlias(alias) => {
                    Self::shape(ctx, &alias.type_expr)?;
                }
                _ => {}
            }
        }
        Ok(())
    }

    pub(super) fn definition(
        &mut self,
        ctx: &TypeContextBuilder,
        def: &FunctionDef,
    ) -> Result<(), String> {
        let mut sig = Self::signature(ctx, def)?;
        let mut scope = self.bindings.clone();
        scope.extend(def.params.iter().cloned().zip(sig.params.iter().cloned()));
        let body = self
            .expr(ctx, &def.body, &scope)
            .map_err(|e| format!("define {}: {e}", def.name))?;
        sig.result
            .compare(&body, &format!("define {} return", def.name))?;
        sig.result = sig.result.known_or(body);
        self.signatures.insert(def.name.clone(), sig);
        Ok(())
    }

    pub(super) fn examples(
        &self,
        ctx: &TypeContextBuilder,
        program: &Program,
    ) -> Result<(), String> {
        for item in &program.items {
            let TopLevel::ExampleBlock(block) = item else {
                continue;
            };
            let mut scope = self.bindings.clone();
            for stmt in &block.statements {
                let expr = match stmt {
                    ExampleStatement::Let { value, .. } => value,
                    ExampleStatement::Assert { condition, .. } => condition,
                    ExampleStatement::Expr { expr, .. } => expr,
                };
                let actual = self
                    .expr(ctx, expr, &scope)
                    .map_err(|e| format!("example '{}': {e}", block.name))?;
                if let ExampleStatement::Let {
                    name,
                    type_annotation,
                    ..
                } = stmt
                {
                    let expected = type_annotation
                        .as_ref()
                        .map(|t| Self::shape(ctx, t))
                        .transpose()?
                        .unwrap_or_default();
                    expected.compare(&actual, &format!("let {name}"))?;
                    scope.insert(name.clone(), expected.known_or(actual));
                }
            }
        }
        Ok(())
    }

    pub(super) fn check(&self, ctx: &TypeContextBuilder, e: &E) -> Result<(), String> {
        self.expr(ctx, e, &self.bindings).map(|_| ())
    }
    pub(super) fn bind(&mut self, name: &str, ty: Shape) {
        self.bindings.insert(name.into(), ty);
    }

    fn bind_pattern(&self, p: &Pattern, value: Shape, scope: &mut Scope) {
        match p {
            Pattern::Variable(name) => {
                scope.insert(name.clone(), value);
            }
            Pattern::As { binding, pattern } => {
                scope.insert(binding.clone(), value.clone());
                self.bind_pattern(pattern, value, scope);
            }
            Pattern::Constructor { name, args } => {
                let sig = self.signatures.get(name);
                for (i, p) in args.iter().enumerate() {
                    let mut field = sig
                        .and_then(|s| s.params.get(i))
                        .cloned()
                        .unwrap_or_default();
                    if let (Some(s), Shape::Parameter(n), Shape::Applied(_, types)) =
                        (sig, &field, &value)
                        && let Some(index) = s.generics.iter().position(|v| v == n)
                    {
                        field = types.get(index).cloned().unwrap_or_default();
                    }
                    self.bind_pattern(p, field, scope);
                }
            }
            _ => {}
        }
    }

    fn expr(&self, ctx: &TypeContextBuilder, e: &E, scope: &Scope) -> Result<Shape, String> {
        let infer = |e| self.expr(ctx, e, scope);
        match e {
            E::Object(n) => Ok(scope
                .get(n)
                .cloned()
                .or_else(|| {
                    self.signatures
                        .get(n)
                        .filter(|s| s.params.is_empty())
                        .map(|s| s.result.clone())
                })
                .unwrap_or_default()),
            E::Operation { name, args, .. } => {
                let types = args.iter().map(infer).collect::<Result<Vec<_>, _>>()?;
                self.call(name, args, &types)
            }
            E::Quantifier {
                variables,
                where_clause,
                body,
                ..
            } => {
                let mut local = scope.clone();
                for var in variables {
                    local.insert(
                        var.name.clone(),
                        Self::annotation(ctx, var.type_annotation.as_deref())?,
                    );
                }
                if let Some(clause) = where_clause {
                    self.expr(ctx, clause, &local)?;
                }
                self.expr(ctx, body, &local)?;
                Ok(Shape::Unknown)
            }
            E::Lambda { params, body, .. } => {
                let mut local = scope.clone();
                for p in params {
                    local.insert(
                        p.name.clone(),
                        Self::annotation(ctx, p.type_annotation.as_deref())?,
                    );
                }
                self.expr(ctx, body, &local)?;
                Ok(Shape::Unknown)
            }
            E::Let {
                pattern,
                type_annotation,
                value,
                body,
                ..
            } => {
                let mut local = scope.clone();
                let actual = infer(value)?;
                let expected = Self::annotation(ctx, type_annotation.as_deref())?;
                expected.compare(&actual, "let binding")?;
                self.bind_pattern(pattern, expected.known_or(actual), &mut local);
                self.expr(ctx, body, &local)
            }
            E::Ascription {
                expr,
                type_annotation,
                ..
            } => {
                let actual = infer(expr)?;
                let expected = Self::annotation(ctx, Some(type_annotation))?;
                expected.compare(&actual, "type ascription")?;
                Ok(expected.known_or(actual))
            }
            E::Conditional {
                condition,
                then_branch,
                else_branch,
                ..
            } => {
                infer(condition)?;
                let left = infer(then_branch)?;
                let right = infer(else_branch)?;
                left.compare(&right, "conditional branches")?;
                Ok(left.known_or(right))
            }
            E::Match {
                scrutinee, cases, ..
            } => {
                let ty = infer(scrutinee)?;
                let mut result = Shape::Unknown;
                for case in cases {
                    let mut local = scope.clone();
                    self.bind_pattern(&case.pattern, ty.clone(), &mut local);
                    if let Some(g) = &case.guard {
                        self.expr(ctx, g, &local)?;
                    }
                    let actual = self.expr(ctx, &case.body, &local)?;
                    result.compare(&actual, "match branches")?;
                    result = result.known_or(actual);
                }
                Ok(result)
            }
            E::List(items) => {
                for item in items {
                    infer(item)?;
                }
                Ok(Shape::Unknown)
            }
            E::Const(_) | E::String(_) | E::Placeholder { .. } => Ok(Shape::Unknown),
        }
    }

    fn call(&self, name: &str, args: &[E], types: &[Shape]) -> Result<Shape, String> {
        use Shape::*;
        if let Some(op) = bitvec_operation(name) {
            let widths = types
                .iter()
                .map(|t| if let Vector(w) = t { Some(*w) } else { None })
                .collect::<Vec<_>>();
            return Ok(op.width(name, args, &widths)?.map_or(Unknown, Vector));
        }
        match (name, types) {
            ("equals" | "eq" | "neq" | "not_equals", [a, b]) => a.compare(b, name)?,
            ("member" | "in_set" | "set_member", [value, Applied(n, items)])
                if n == "Set" && items.len() == 1 =>
            {
                items[0].compare(value, "set member")?
            }
            _ => {}
        }
        let Some(sig) = self.signatures.get(name) else {
            return Ok(Unknown);
        };
        let mut generics = vec![Unknown; sig.generics.len()];
        for (i, (expected, actual)) in sig.params.iter().zip(types).enumerate() {
            let at = format!("{name} argument {}", i + 1);
            expected.compare(actual, &at)?;
            if let Parameter(n) = expected
                && let Some(idx) = sig.generics.iter().position(|v| v == n)
            {
                generics[idx].compare(actual, &at)?;
                generics[idx] = actual.clone();
            }
        }
        if !generics.is_empty()
            && let Applied(n, _) = &sig.result
        {
            return Ok(Applied(n.clone(), generics));
        }
        Ok(sig.result.clone())
    }
}

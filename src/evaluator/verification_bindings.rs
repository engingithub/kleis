use std::collections::{HashMap, HashSet};

use crate::ast::Expression;

use super::Evaluator;

impl Evaluator {
    /// Close a verification expression over the evaluator's current environment.
    /// Rename conflicting binders first: substituting a symbolic value must not
    /// turn one of its free variables into a quantified or pattern-bound variable.
    pub(super) fn bind_verification_expression(&self, expression: &Expression) -> Expression {
        if self.bindings.is_empty() {
            return expression.clone();
        }
        let mut captures = HashSet::new();
        let mut used = self.free_variables(expression);
        used.extend(self.bound_variables(expression));
        used.extend(self.bindings.keys().cloned());
        for value in self.bindings.values() {
            let free = self.free_variables(value);
            captures.extend(free.iter().cloned());
            used.extend(free);
            used.extend(self.bound_variables(value));
        }
        let mut expression = expression.clone();
        self.rename_verification_binders(&mut expression, &captures, &mut used);
        self.substitute(&expression, &self.bindings)
    }

    fn rename_verification_binders(
        &self,
        expression: &mut Expression,
        captures: &HashSet<String>,
        used: &mut HashSet<String>,
    ) {
        let fresh = |name: &str, used: &mut HashSet<String>| {
            let mut candidate = format!("{name}'");
            while !used.insert(candidate.clone()) {
                candidate.push('\'');
            }
            candidate
        };
        match expression {
            Expression::Quantifier {
                variables,
                where_clause,
                body,
                ..
            } => {
                for variable in variables {
                    if captures.contains(&variable.name) {
                        let replacement = fresh(&variable.name, used);
                        let rename = HashMap::from([(
                            variable.name.clone(),
                            Expression::Object(replacement.clone()),
                        )]);
                        **body = self.substitute(body, &rename);
                        if let Some(clause) = where_clause {
                            **clause = self.substitute(clause, &rename);
                        }
                        variable.name = replacement;
                    }
                }
                self.rename_verification_binders(body, captures, used);
                if let Some(clause) = where_clause {
                    self.rename_verification_binders(clause, captures, used);
                }
            }
            Expression::Lambda { params, body, .. } => {
                for parameter in params {
                    if captures.contains(&parameter.name) {
                        let replacement = fresh(&parameter.name, used);
                        **body = self.substitute(
                            body,
                            &HashMap::from([(
                                parameter.name.clone(),
                                Expression::Object(replacement.clone()),
                            )]),
                        );
                        parameter.name = replacement;
                    }
                }
                self.rename_verification_binders(body, captures, used);
            }
            Expression::Let {
                pattern,
                value,
                body,
                ..
            } => {
                self.rename_verification_binders(value, captures, used);
                let mut names = HashSet::new();
                self.collect_pattern_vars(pattern, &mut names);
                let mut names: Vec<_> = names.into_iter().collect();
                names.sort();
                for name in names {
                    if captures.contains(&name) {
                        let replacement = fresh(&name, used);
                        *pattern = self.alpha_convert_pattern(pattern, &name, &replacement);
                        **body = self.substitute(
                            body,
                            &HashMap::from([(name, Expression::Object(replacement))]),
                        );
                    }
                }
                self.rename_verification_binders(body, captures, used);
            }
            Expression::Match {
                scrutinee, cases, ..
            } => {
                self.rename_verification_binders(scrutinee, captures, used);
                for case in cases {
                    let mut names = HashSet::new();
                    self.collect_pattern_vars(&case.pattern, &mut names);
                    let mut names: Vec<_> = names.into_iter().collect();
                    names.sort();
                    for name in names {
                        if captures.contains(&name) {
                            let replacement = fresh(&name, used);
                            case.pattern =
                                self.alpha_convert_pattern(&case.pattern, &name, &replacement);
                            let rename = HashMap::from([(name, Expression::Object(replacement))]);
                            case.body = self.substitute(&case.body, &rename);
                            if let Some(guard) = &mut case.guard {
                                *guard = self.substitute(guard, &rename);
                            }
                        }
                    }
                    self.rename_verification_binders(&mut case.body, captures, used);
                    if let Some(guard) = &mut case.guard {
                        self.rename_verification_binders(guard, captures, used);
                    }
                }
            }
            Expression::Operation { args, .. } | Expression::List(args) => {
                for argument in args {
                    self.rename_verification_binders(argument, captures, used);
                }
            }
            Expression::Conditional {
                condition,
                then_branch,
                else_branch,
                ..
            } => {
                for branch in [condition, then_branch, else_branch] {
                    self.rename_verification_binders(branch, captures, used);
                }
            }
            Expression::Ascription { expr, .. } => {
                self.rename_verification_binders(expr, captures, used)
            }
            Expression::Object(_)
            | Expression::Const(_)
            | Expression::String(_)
            | Expression::Placeholder { .. } => {}
        }
    }
}
#[cfg(test)]
mod tests {
    use super::*;
    use crate::ast::{MatchCase, Pattern, QuantifiedVar, QuantifierKind};

    fn object(name: &str) -> Expression {
        Expression::Object(name.to_string())
    }

    #[test]
    fn symbolic_binding_does_not_get_captured_by_quantifier() {
        let mut evaluator = Evaluator::new();
        evaluator.set_binding("local".into(), object("y"));
        let expression = Expression::Quantifier {
            quantifier: QuantifierKind::ForAll,
            variables: vec![QuantifiedVar::new("y", Some("ℤ"))],
            where_clause: None,
            body: Box::new(Expression::Operation {
                name: "equals".into(),
                args: vec![object("local"), object("y")],
                span: None,
            }),
        };
        let resolved = evaluator.bind_verification_expression(&expression);
        assert_eq!(
            evaluator.free_variables(&resolved),
            HashSet::from(["y".into()])
        );
        let Expression::Quantifier {
            variables, body, ..
        } = resolved
        else {
            panic!("quantifier lost")
        };
        assert_ne!(variables[0].name, "y");
        let Expression::Operation { args, .. } = *body else {
            panic!("body lost")
        };
        assert_eq!(args, vec![object("y"), object(&variables[0].name)]);
    }

    #[test]
    fn match_guard_and_body_keep_pattern_scope() {
        let mut evaluator = Evaluator::new();
        evaluator.set_binding("local".into(), object("y"));
        evaluator.set_binding("y".into(), Expression::Const("99".into()));
        let mut case = MatchCase::new(Pattern::variable("y"), object("local"));
        case.guard = Some(Expression::Operation {
            name: "equals".into(),
            args: vec![object("y"), object("local")],
            span: None,
        });
        let expression = Expression::match_expr(object("source"), vec![case]);
        let Expression::Match { cases, .. } = evaluator.bind_verification_expression(&expression)
        else {
            panic!("match lost")
        };
        let Pattern::Variable(name) = &cases[0].pattern else {
            panic!("pattern lost")
        };
        assert_ne!(name, "y");
        assert_eq!(cases[0].body, object("y"));
        let Some(Expression::Operation { args, .. }) = &cases[0].guard else {
            panic!("guard lost")
        };
        assert_eq!(args, &vec![object(name), object("y")]);
    }

    #[cfg(feature = "axiom-verification")]
    fn check_examples(source: &str, expected: &[bool]) {
        let program = crate::kleis_parser::parse_kleis_program(source).expect("parse regression");
        let mut evaluator = Evaluator::new();
        evaluator.load_program(&program).expect("load regression");
        let results = evaluator.run_all_examples(&program);
        assert_eq!(results.len(), expected.len());
        for (result, expected) in results.iter().zip(expected) {
            assert_eq!(
                result.passed, *expected,
                "{}: {:?}",
                result.name, result.error
            );
            if !expected {
                assert!(
                    result
                        .error
                        .as_deref()
                        .unwrap_or_default()
                        .contains("disproved"),
                    "Expected a counterexample, not an error or unknown: {:?}",
                    result.error
                );
            }
        }
    }

    #[test]
    #[cfg(feature = "axiom-verification")]
    fn predicate_and_equality_agree_and_false_predicates_still_fail() {
        check_examples(
            r#"
            define positive(n : ℤ) : Bool = n > 0
            example "bare" { let n = 3 assert(positive(n)) }
            example "equality" { let n = 3 assert(positive(n) = true) }
            example "false" { let n = -3 assert(positive(n)) }
            example "dependent" { let a = 2 let b = a + 1 assert(positive(b)) }
            example "scope restored" { assert(positive(n)) }
        "#,
            &[true, true, false, true, false],
        );
    }

    #[test]
    #[cfg(feature = "axiom-verification")]
    fn quantified_and_nested_let_scopes_are_preserved() {
        check_examples(
            r#"
            define positive(n : ℤ) : Bool = n > 0
            example "local in quantifier" {
                let n = 3
                assert(∀(x : ℤ). x > n → x > 0)
            }
            example "quantifier shadows local" {
                let n = 3
                assert(∀(n : ℤ). n > 0)
            }
            example "inner let shadows local" {
                let n = 3
                assert(let n = -1 in positive(n))
            }
            example "existential stays existential" {
                let n = 3
                assert(∃(x : ℤ). x > n)
            }
        "#,
            &[true, false, false, true],
        );
    }

    #[test]
    #[cfg(feature = "axiom-verification")]
    fn transformed_datatype_retains_local_fields() {
        check_examples(
            r#"
            data LocalRect = LocalRectValue(rx : ℤ, rw : ℤ)
            define left(r : LocalRect) : ℤ = match r { LocalRectValue(x, w) => x }
            define width(r : LocalRect) : ℤ = match r { LocalRectValue(x, w) => w }
            define shift(r : LocalRect, d : ℤ) : LocalRect = LocalRectValue(left(r) + d, width(r))
            define touches(a : LocalRect, b : LocalRect) : Bool = left(a) + width(a) = left(b)
            example "translated contact" {
                let a = LocalRectValue(1, 3)
                let b = shift(LocalRectValue(4, 2), -5)
                assert(touches(shift(a, -5), b))
            }
            example "translated gap" {
                let a = LocalRectValue(1, 3)
                let b = shift(LocalRectValue(5, 2), -5)
                assert(touches(shift(a, -5), b))
            }
        "#,
            &[true, false],
        );
    }
}

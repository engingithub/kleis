//! Expression simplification via equality saturation (egg).
//!
//! Converts Kleis expressions to egg's e-graph representation, applies
//! rewrite rules (boolean algebra, arithmetic identities, conditional
//! elimination), and extracts the smallest equivalent expression.
//!
//! This module is gated behind the `egg-simplify` feature flag.

use egg::{Analysis, AstSize, DidMerge, Extractor, Id, Language, RecExpr, Runner, Symbol, rewrite};

/// Constant-folding analysis for arithmetic operations.
#[derive(Default, Clone)]
pub struct ConstFold;

#[derive(Debug, Clone, PartialEq)]
pub enum ConstVal {
    Int(i64),
    Bool(bool),
    Bv(u64, u32),
}

impl Analysis<KleisLang> for ConstFold {
    type Data = Option<ConstVal>;

    fn make(egraph: &mut egg::EGraph<KleisLang, Self>, enode: &KleisLang, _id: Id) -> Self::Data {
        let get_int = |id: &Id| -> Option<i64> {
            match egraph[*id].data.as_ref()? {
                ConstVal::Int(n) => Some(*n),
                _ => None,
            }
        };
        let get_bool = |id: &Id| -> Option<bool> {
            match egraph[*id].data.as_ref()? {
                ConstVal::Bool(b) => Some(*b),
                _ => None,
            }
        };
        let get_bv = |id: &Id| -> Option<(u64, u32)> {
            match egraph[*id].data.as_ref()? {
                ConstVal::Bv(v, w) => Some((*v, *w)),
                _ => None,
            }
        };
        let bv_mask = |w: u32| -> u64 { if w >= 64 { u64::MAX } else { (1u64 << w) - 1 } };

        match enode {
            KleisLang::Num(n) => Some(ConstVal::Int(*n)),
            KleisLang::Bool(b) => Some(ConstVal::Bool(*b)),
            KleisLang::Add([a, b]) => Some(ConstVal::Int(get_int(a)? + get_int(b)?)),
            KleisLang::Sub([a, b]) => Some(ConstVal::Int(get_int(a)? - get_int(b)?)),
            KleisLang::Mul([a, b]) => Some(ConstVal::Int(get_int(a)? * get_int(b)?)),
            KleisLang::Eq([a, b]) => {
                if let (Some(ai), Some(bi)) = (get_int(a), get_int(b)) {
                    Some(ConstVal::Bool(ai == bi))
                } else if let (Some((av, aw)), Some((bv, bw))) = (get_bv(a), get_bv(b)) {
                    if aw == bw {
                        Some(ConstVal::Bool(av == bv))
                    } else {
                        None
                    }
                } else {
                    None
                }
            }
            KleisLang::Neq([a, b]) => {
                if let (Some(ai), Some(bi)) = (get_int(a), get_int(b)) {
                    Some(ConstVal::Bool(ai != bi))
                } else if let (Some((av, aw)), Some((bv, bw))) = (get_bv(a), get_bv(b)) {
                    if aw == bw {
                        Some(ConstVal::Bool(av != bv))
                    } else {
                        None
                    }
                } else {
                    None
                }
            }
            KleisLang::Lt([a, b]) => Some(ConstVal::Bool(get_int(a)? < get_int(b)?)),
            KleisLang::Le([a, b]) => Some(ConstVal::Bool(get_int(a)? <= get_int(b)?)),
            KleisLang::Gt([a, b]) => Some(ConstVal::Bool(get_int(a)? > get_int(b)?)),
            KleisLang::Ge([a, b]) => Some(ConstVal::Bool(get_int(a)? >= get_int(b)?)),
            KleisLang::And([a, b]) => Some(ConstVal::Bool(get_bool(a)? && get_bool(b)?)),
            KleisLang::Or([a, b]) => Some(ConstVal::Bool(get_bool(a)? || get_bool(b)?)),
            KleisLang::Not([a]) => Some(ConstVal::Bool(!get_bool(a)?)),
            KleisLang::Ite([c, t, e]) => {
                if get_bool(c)? {
                    egraph[*t].data.clone()
                } else {
                    egraph[*e].data.clone()
                }
            }
            // BV constant folding
            KleisLang::BvConst([v, w]) => {
                let val = get_int(v)? as u64;
                let width = get_int(w)? as u32;
                Some(ConstVal::Bv(val & bv_mask(width), width))
            }
            KleisLang::BvAdd([a, b]) => {
                let (av, aw) = get_bv(a)?;
                let (bv, bw) = get_bv(b)?;
                if aw == bw {
                    Some(ConstVal::Bv((av.wrapping_add(bv)) & bv_mask(aw), aw))
                } else {
                    None
                }
            }
            KleisLang::BvSub([a, b]) => {
                let (av, aw) = get_bv(a)?;
                let (bv, bw) = get_bv(b)?;
                if aw == bw {
                    Some(ConstVal::Bv((av.wrapping_sub(bv)) & bv_mask(aw), aw))
                } else {
                    None
                }
            }
            KleisLang::BvMul([a, b]) => {
                let (av, aw) = get_bv(a)?;
                let (bv, bw) = get_bv(b)?;
                if aw == bw {
                    Some(ConstVal::Bv((av.wrapping_mul(bv)) & bv_mask(aw), aw))
                } else {
                    None
                }
            }
            KleisLang::BvAnd([a, b]) => {
                let (av, aw) = get_bv(a)?;
                let (bv, bw) = get_bv(b)?;
                if aw == bw {
                    Some(ConstVal::Bv(av & bv, aw))
                } else {
                    None
                }
            }
            KleisLang::BvOr([a, b]) => {
                let (av, aw) = get_bv(a)?;
                let (bv, bw) = get_bv(b)?;
                if aw == bw {
                    Some(ConstVal::Bv(av | bv, aw))
                } else {
                    None
                }
            }
            KleisLang::BvXor([a, b]) => {
                let (av, aw) = get_bv(a)?;
                let (bv, bw) = get_bv(b)?;
                if aw == bw {
                    Some(ConstVal::Bv(av ^ bv, aw))
                } else {
                    None
                }
            }
            KleisLang::BvShl([a, b]) => {
                let (av, aw) = get_bv(a)?;
                let (bv, bw) = get_bv(b)?;
                if aw == bw {
                    Some(ConstVal::Bv((av << (bv as u32).min(aw)) & bv_mask(aw), aw))
                } else {
                    None
                }
            }
            KleisLang::BvAshr([a, b]) => {
                let (av, aw) = get_bv(a)?;
                let (bv, bw) = get_bv(b)?;
                if aw == bw {
                    let shift = (bv as u32).min(aw);
                    let sign_bit = (av >> (aw - 1)) & 1;
                    let result = if sign_bit == 1 {
                        let fill = bv_mask(aw) << (aw - shift);
                        (av >> shift) | (fill & bv_mask(aw))
                    } else {
                        av >> shift
                    };
                    Some(ConstVal::Bv(result & bv_mask(aw), aw))
                } else {
                    None
                }
            }
            KleisLang::BvNot([a]) => {
                let (av, aw) = get_bv(a)?;
                Some(ConstVal::Bv((!av) & bv_mask(aw), aw))
            }
            KleisLang::BvNeg([a]) => {
                let (av, aw) = get_bv(a)?;
                Some(ConstVal::Bv(av.wrapping_neg() & bv_mask(aw), aw))
            }
            KleisLang::BvLshr([a, b]) => {
                let (av, aw) = get_bv(a)?;
                let (bv, bw) = get_bv(b)?;
                if aw == bw {
                    Some(ConstVal::Bv(av >> (bv as u32).min(aw), aw))
                } else {
                    None
                }
            }
            KleisLang::BvUlt([a, b]) => {
                let (av, aw) = get_bv(a)?;
                let (bv, bw) = get_bv(b)?;
                if aw == bw {
                    Some(ConstVal::Bool(av < bv))
                } else {
                    None
                }
            }
            KleisLang::BvUle([a, b]) => {
                let (av, aw) = get_bv(a)?;
                let (bv, bw) = get_bv(b)?;
                if aw == bw {
                    Some(ConstVal::Bool(av <= bv))
                } else {
                    None
                }
            }
            KleisLang::BvUge([a, b]) => {
                let (av, aw) = get_bv(a)?;
                let (bv, bw) = get_bv(b)?;
                if aw == bw {
                    Some(ConstVal::Bool(av >= bv))
                } else {
                    None
                }
            }
            KleisLang::BvUgt([a, b]) => {
                let (av, aw) = get_bv(a)?;
                let (bv, bw) = get_bv(b)?;
                if aw == bw {
                    Some(ConstVal::Bool(av > bv))
                } else {
                    None
                }
            }
            KleisLang::Zext([m, x]) => {
                let target = get_int(m)? as u32;
                let (xv, xw) = get_bv(x)?;
                if target >= xw {
                    Some(ConstVal::Bv(xv, target))
                } else {
                    None
                }
            }
            KleisLang::Sext([m, x]) => {
                let target = get_int(m)? as u32;
                let (xv, xw) = get_bv(x)?;
                if target >= xw {
                    let sign_bit = (xv >> (xw - 1)) & 1;
                    let result = if sign_bit == 1 {
                        let ext_bits = target - xw;
                        xv | (bv_mask(ext_bits) << xw)
                    } else {
                        xv
                    };
                    Some(ConstVal::Bv(result & bv_mask(target), target))
                } else {
                    None
                }
            }
            KleisLang::Extract([h, l, x]) => {
                let high = get_int(h)? as u32;
                let low = get_int(l)? as u32;
                let (xv, _xw) = get_bv(x)?;
                if high >= low {
                    let width = high - low + 1;
                    let result = (xv >> low) & bv_mask(width);
                    Some(ConstVal::Bv(result, width))
                } else {
                    None
                }
            }
            KleisLang::BvConcat([a, b]) => {
                let (av, aw) = get_bv(a)?;
                let (bv_val, bw) = get_bv(b)?;
                let result_width = aw + bw;
                if result_width <= 64 {
                    Some(ConstVal::Bv((av << bw) | bv_val, result_width))
                } else {
                    None
                }
            }
            KleisLang::BvMux([m, x, y]) => {
                let (mv, mw) = get_bv(m)?;
                let (xv, xw) = get_bv(x)?;
                let (yv, yw) = get_bv(y)?;
                if mw == xw && xw == yw {
                    Some(ConstVal::Bv((mv & xv) | ((!mv & bv_mask(mw)) & yv), mw))
                } else {
                    None
                }
            }
            _ => None,
        }
    }

    fn merge(&mut self, to: &mut Self::Data, from: Self::Data) -> DidMerge {
        egg::merge_option(to, from, |_a, _b| DidMerge(false, false))
    }

    fn modify(egraph: &mut egg::EGraph<KleisLang, Self>, id: Id) {
        if let Some(val) = egraph[id].data.clone() {
            let added = match val {
                ConstVal::Int(n) => egraph.add(KleisLang::Num(n)),
                ConstVal::Bool(b) => egraph.add(KleisLang::Bool(b)),
                ConstVal::Bv(v, w) => {
                    let val_id = egraph.add(KleisLang::Num(v as i64));
                    let width_id = egraph.add(KleisLang::Num(w as i64));
                    egraph.add(KleisLang::BvConst([val_id, width_id]))
                }
            };
            egraph.union(id, added);
        }
    }
}

type Rewrite = egg::Rewrite<KleisLang, ConstFold>;

egg::define_language! {
    pub enum KleisLang {
        // Boolean connectives
        "and" = And([Id; 2]),
        "or" = Or([Id; 2]),
        "not" = Not([Id; 1]),
        "implies" = Implies([Id; 2]),

        // Comparisons
        "eq" = Eq([Id; 2]),
        "neq" = Neq([Id; 2]),
        "ge" = Ge([Id; 2]),
        "le" = Le([Id; 2]),
        "gt" = Gt([Id; 2]),
        "lt" = Lt([Id; 2]),

        // Arithmetic
        "+" = Add([Id; 2]),
        "-" = Sub([Id; 2]),
        "*" = Mul([Id; 2]),

        // Bitvector operations
        "bvconst" = BvConst([Id; 2]),
        "bvadd" = BvAdd([Id; 2]),
        "bvsub" = BvSub([Id; 2]),
        "bvmul" = BvMul([Id; 2]),
        "bvand" = BvAnd([Id; 2]),
        "bvor" = BvOr([Id; 2]),
        "bvxor" = BvXor([Id; 2]),
        "bvshl" = BvShl([Id; 2]),
        "bvlshr" = BvLshr([Id; 2]),
        "bvashr" = BvAshr([Id; 2]),
        "bvnot" = BvNot([Id; 1]),
        "bvneg" = BvNeg([Id; 1]),
        "bvult" = BvUlt([Id; 2]),
        "bvule" = BvUle([Id; 2]),
        "bvuge" = BvUge([Id; 2]),
        "bvugt" = BvUgt([Id; 2]),

        // Width-changing BV operations (stdlib: BitVectorExtract, BitVectorMux)
        "zext" = Zext([Id; 2]),       // (target_width, x)
        "sext" = Sext([Id; 2]),       // (target_width, x)
        "extract" = Extract([Id; 3]), // (high, low, x)
        "bvconcat" = BvConcat([Id; 2]), // (x_high, y_low)
        "bvmux" = BvMux([Id; 3]),     // (mask, x, y)

        // Conditional
        "ite" = Ite([Id; 3]),

        // Quantifiers: (bound_var_symbol, body)
        "forall" = Forall([Id; 2]),
        "exists" = Exists([Id; 2]),

        // Uninterpreted function application (1-37 args)
        "app1" = App1([Id; 2]),   // (f, arg1)
        "app2" = App2([Id; 3]),   // (f, arg1, arg2)
        "app3" = App3([Id; 4]),   // (f, arg1, arg2, arg3)
        "app4" = App4([Id; 5]),   // (f, arg1, arg2, arg3, arg4)
        "app5" = App5([Id; 6]),
        "app6" = App6([Id; 7]),
        "app7" = App7([Id; 8]),
        "app8" = App8([Id; 9]),
        "app9" = App9([Id; 10]),
        "app10" = App10([Id; 11]),
        "app11" = App11([Id; 12]),
        "app12" = App12([Id; 13]),
        "app13" = App13([Id; 14]),
        "app14" = App14([Id; 15]),
        "app15" = App15([Id; 16]),
        "app16" = App16([Id; 17]),
        "app17" = App17([Id; 18]),
        "app18" = App18([Id; 19]),
        "app19" = App19([Id; 20]),
        "app20" = App20([Id; 21]),
        "app21" = App21([Id; 22]),
        "app22" = App22([Id; 23]),
        "app23" = App23([Id; 24]),
        "app24" = App24([Id; 25]),
        "app25" = App25([Id; 26]),
        "app26" = App26([Id; 27]),
        "app27" = App27([Id; 28]),
        "app28" = App28([Id; 29]),
        "app29" = App29([Id; 30]),
        "app30" = App30([Id; 31]),
        "app31" = App31([Id; 32]),
        "app32" = App32([Id; 33]),
        "app33" = App33([Id; 34]),
        "app34" = App34([Id; 35]),
        "app35" = App35([Id; 36]),
        "app36" = App36([Id; 37]),
        "app37" = App37([Id; 38]),

        // Literals
        Num(i64),
        Bool(bool),
        Sym(Symbol),
    }
}

pub fn make_rules() -> Vec<Rewrite> {
    vec![
        // --- Boolean algebra ---
        rewrite!("or-comm"; "(or ?a ?b)" => "(or ?b ?a)"),
        rewrite!("and-comm"; "(and ?a ?b)" => "(and ?b ?a)"),
        rewrite!("or-assoc"; "(or (or ?a ?b) ?c)" => "(or ?a (or ?b ?c))"),
        rewrite!("and-assoc"; "(and (and ?a ?b) ?c)" => "(and ?a (and ?b ?c))"),
        rewrite!("or-idem"; "(or ?a ?a)" => "?a"),
        rewrite!("and-idem"; "(and ?a ?a)" => "?a"),
        rewrite!("absorb-or"; "(or ?a (and ?a ?b))" => "?a"),
        rewrite!("absorb-and"; "(and ?a (or ?a ?b))" => "?a"),
        rewrite!("complement-absorb-or"; "(or ?a (and (not ?a) ?b))" => "(or ?a ?b)"),
        rewrite!("complement-absorb-or2"; "(or ?a (and ?b (not ?a)))" => "(or ?a ?b)"),
        rewrite!("or-true"; "(or ?a true)" => "true"),
        rewrite!("or-false"; "(or ?a false)" => "?a"),
        rewrite!("and-true"; "(and ?a true)" => "?a"),
        rewrite!("and-false"; "(and ?a false)" => "false"),
        rewrite!("not-not"; "(not (not ?a))" => "?a"),
        rewrite!("not-true"; "(not true)" => "false"),
        rewrite!("not-false"; "(not false)" => "true"),
        // --- Conditional elimination ---
        rewrite!("ite-true"; "(ite true ?a ?b)" => "?a"),
        rewrite!("ite-false"; "(ite false ?a ?b)" => "?b"),
        rewrite!("ite-same"; "(ite ?c ?a ?a)" => "?a"),
        rewrite!("ite-not"; "(ite (not ?c) ?a ?b)" => "(ite ?c ?b ?a)"),
        // --- Conditional distribution into boolean ---
        rewrite!("ite-and"; "(and (ite ?c ?a ?b) (ite ?c ?d ?e))" => "(ite ?c (and ?a ?d) (and ?b ?e))"),
        rewrite!("ite-or"; "(or (ite ?c ?a ?b) (ite ?c ?d ?e))" => "(ite ?c (or ?a ?d) (or ?b ?e))"),
        // --- Arithmetic identities ---
        rewrite!("add-0"; "(+ ?a 0)" => "?a"),
        rewrite!("add-0-l"; "(+ 0 ?a)" => "?a"),
        rewrite!("sub-0"; "(- ?a 0)" => "?a"),
        rewrite!("mul-1"; "(* ?a 1)" => "?a"),
        rewrite!("mul-1-l"; "(* 1 ?a)" => "?a"),
        rewrite!("mul-0"; "(* ?a 0)" => "0"),
        rewrite!("mul-0-l"; "(* 0 ?a)" => "0"),
        // --- Comparison identities ---
        rewrite!("eq-refl"; "(eq ?a ?a)" => "true"),
        rewrite!("ge-refl"; "(ge ?a ?a)" => "true"),
        rewrite!("le-refl"; "(le ?a ?a)" => "true"),
        rewrite!("neq-refl"; "(neq ?a ?a)" => "false"),
        rewrite!("gt-refl"; "(gt ?a ?a)" => "false"),
        rewrite!("lt-refl"; "(lt ?a ?a)" => "false"),
        // --- Implication ---
        rewrite!("implies-def"; "(implies ?a ?b)" => "(or (not ?a) ?b)"),
        rewrite!("implies-chain"; "(implies ?a (implies ?b ?c))" => "(implies (and ?a ?b) ?c)"),
        rewrite!("implies-true"; "(implies true ?b)" => "?b"),
        rewrite!("implies-false-ant"; "(implies false ?b)" => "true"),
        rewrite!("implies-true-con"; "(implies ?a true)" => "true"),
        // --- Quantifier rules ---
        rewrite!("forall-true"; "(forall ?v true)" => "true"),
        rewrite!("forall-false"; "(forall ?v false)" => "false"),
        rewrite!("exists-true"; "(exists ?v true)" => "true"),
        rewrite!("exists-false"; "(exists ?v false)" => "false"),
        // Distribution: ∀x.(P∧Q) ↔ (∀x.P)∧(∀x.Q)
        rewrite!("forall-and-dist"; "(forall ?v (and ?p ?q))" => "(and (forall ?v ?p) (forall ?v ?q))"),
        // Distribution: ∃x.(P∨Q) ↔ (∃x.P)∨(∃x.Q)
        rewrite!("exists-or-dist"; "(exists ?v (or ?p ?q))" => "(or (exists ?v ?p) (exists ?v ?q))"),
        // Negation duality: ¬∀x.P ↔ ∃x.¬P
        rewrite!("not-forall"; "(not (forall ?v ?p))" => "(exists ?v (not ?p))"),
        rewrite!("not-exists"; "(not (exists ?v ?p))" => "(forall ?v (not ?p))"),
        // --- Bitvector identities ---
        rewrite!("bvadd-zero-r"; "(bvadd ?x (bvconst 0 ?w))" => "?x"),
        rewrite!("bvadd-zero-l"; "(bvadd (bvconst 0 ?w) ?x)" => "?x"),
        rewrite!("bvsub-zero"; "(bvsub ?x (bvconst 0 ?w))" => "?x"),
        rewrite!("bvmul-one-r"; "(bvmul ?x (bvconst 1 ?w))" => "?x"),
        rewrite!("bvmul-one-l"; "(bvmul (bvconst 1 ?w) ?x)" => "?x"),
        rewrite!("bvmul-zero-r"; "(bvmul ?x (bvconst 0 ?w))" => "(bvconst 0 ?w)"),
        rewrite!("bvmul-zero-l"; "(bvmul (bvconst 0 ?w) ?x)" => "(bvconst 0 ?w)"),
        rewrite!("bvand-self"; "(bvand ?x ?x)" => "?x"),
        rewrite!("bvor-self"; "(bvor ?x ?x)" => "?x"),
        rewrite!("bvand-zero-r"; "(bvand ?x (bvconst 0 ?w))" => "(bvconst 0 ?w)"),
        rewrite!("bvand-zero-l"; "(bvand (bvconst 0 ?w) ?x)" => "(bvconst 0 ?w)"),
        rewrite!("bvor-zero-r"; "(bvor ?x (bvconst 0 ?w))" => "?x"),
        rewrite!("bvor-zero-l"; "(bvor (bvconst 0 ?w) ?x)" => "?x"),
        rewrite!("bvlshr-zero"; "(bvlshr ?x (bvconst 0 ?w))" => "?x"),
        rewrite!("bvshl-zero"; "(bvshl ?x (bvconst 0 ?w))" => "?x"),
        rewrite!("bvashr-zero"; "(bvashr ?x (bvconst 0 ?w))" => "?x"),
        // XOR identities
        rewrite!("bvxor-zero-r"; "(bvxor ?x (bvconst 0 ?w))" => "?x"),
        rewrite!("bvxor-zero-l"; "(bvxor (bvconst 0 ?w) ?x)" => "?x"),
        // NOT/NEG identities
        rewrite!("bvnot-not"; "(bvnot (bvnot ?x))" => "?x"),
        rewrite!("bvneg-neg"; "(bvneg (bvneg ?x))" => "?x"),
        // De Morgan's laws for bitvectors
        rewrite!("bv-demorgan-and"; "(bvnot (bvand ?x ?y))" => "(bvor (bvnot ?x) (bvnot ?y))"),
        rewrite!("bv-demorgan-or"; "(bvnot (bvor ?x ?y))" => "(bvand (bvnot ?x) (bvnot ?y))"),
        // BV comparison reflexivity
        rewrite!("bvule-refl"; "(bvule ?x ?x)" => "true"),
        rewrite!("bvuge-refl"; "(bvuge ?x ?x)" => "true"),
        rewrite!("bvult-refl"; "(bvult ?x ?x)" => "false"),
        rewrite!("bvugt-refl"; "(bvugt ?x ?x)" => "false"),
        // BV unsigned tautologies (0 is minimum for unsigned)
        rewrite!("bvult-zero"; "(bvult ?x (bvconst 0 ?w))" => "false"),
        rewrite!("bvuge-zero"; "(bvuge ?x (bvconst 0 ?w))" => "true"),
        rewrite!("bvule-zero-l"; "(bvule (bvconst 0 ?w) ?x)" => "true"),
        rewrite!("bvugt-zero-l"; "(bvugt (bvconst 0 ?w) ?x)" => "false"),
        // BV equality
        rewrite!("eq-bvconst-refl"; "(eq ?x ?x)" => "true"),
        // --- bvmux identities (stdlib: BitVectorMux) ---
        rewrite!("bvmux-same"; "(bvmux ?m ?x ?x)" => "?x"),
        rewrite!("bvmux-zero-mask"; "(bvmux (bvconst 0 ?w) ?x ?y)" => "?y"),
        rewrite!("bvmux-not"; "(bvmux (bvnot ?m) ?x ?y)" => "(bvmux ?m ?y ?x)"),
        // --- zext/sext/extract identities ---
        // Note: round-trip (extract ∘ zext = id) handled by constant folding
        // since egg cannot verify width compatibility without type info.
    ]
}

use crate::ast::Expression;
use std::collections::{HashMap, HashSet};

/// Collect type annotations from all quantified variables in an expression.
/// Builds a map from variable name to its type annotation string.
/// This is used to restore type info after egg roundtripping (egg cannot store types).
fn collect_type_annotations(expr: &Expression) -> HashMap<String, String> {
    let mut map = HashMap::new();
    collect_types_recursive(expr, &mut map);
    map
}

fn collect_types_recursive(expr: &Expression, map: &mut HashMap<String, String>) {
    match expr {
        Expression::Quantifier {
            variables,
            body,
            where_clause,
            ..
        } => {
            for var in variables {
                if let Some(ref ty) = var.type_annotation {
                    map.insert(var.name.clone(), ty.clone());
                }
            }
            collect_types_recursive(body, map);
            if let Some(wc) = where_clause {
                collect_types_recursive(wc, map);
            }
        }
        Expression::Operation { args, .. } => {
            for arg in args {
                collect_types_recursive(arg, map);
            }
        }
        Expression::Conditional {
            condition,
            then_branch,
            else_branch,
            ..
        } => {
            collect_types_recursive(condition, map);
            collect_types_recursive(then_branch, map);
            collect_types_recursive(else_branch, map);
        }
        Expression::List(items) => {
            for item in items {
                collect_types_recursive(item, map);
            }
        }
        _ => {}
    }
}

/// Convert a Kleis Expression to egg's RecExpr format.
pub fn expr_to_egg(expr: &Expression) -> Result<RecExpr<KleisLang>, String> {
    let mut rec_expr = RecExpr::default();
    let env = std::collections::HashMap::new();
    expr_to_egg_inner(expr, &mut rec_expr, &env)?;
    Ok(rec_expr)
}

fn expr_to_egg_inner(
    expr: &Expression,
    rec: &mut RecExpr<KleisLang>,
    env: &std::collections::HashMap<String, Id>,
) -> Result<Id, String> {
    match expr {
        Expression::Const(val) => {
            if let Ok(n) = val.parse::<i64>() {
                Ok(rec.add(KleisLang::Num(n)))
            } else {
                Ok(rec.add(KleisLang::Sym(Symbol::from(val.as_str()))))
            }
        }
        Expression::Object(name) => {
            if let Some(&id) = env.get(name.as_str()) {
                Ok(id)
            } else if name == "true" {
                Ok(rec.add(KleisLang::Bool(true)))
            } else if name == "false" {
                Ok(rec.add(KleisLang::Bool(false)))
            } else {
                Ok(rec.add(KleisLang::Sym(Symbol::from(name.as_str()))))
            }
        }
        Expression::Operation { name, args, .. } => {
            match (name.as_str(), args.len()) {
                // Boolean
                ("logical_and" | "and" | "∧", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::And([a, b])))
                }
                ("logical_or" | "or" | "∨", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::Or([a, b])))
                }
                ("logical_not" | "not" | "¬", 1) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    Ok(rec.add(KleisLang::Not([a])))
                }
                ("implies" | "→", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::Implies([a, b])))
                }
                // Comparisons
                ("equals" | "eq" | "=", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::Eq([a, b])))
                }
                ("not_equals" | "neq" | "≠", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::Neq([a, b])))
                }
                ("gte" | "ge" | "geq" | "≥" | ">=", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::Ge([a, b])))
                }
                ("lte" | "le" | "leq" | "≤" | "<=", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::Le([a, b])))
                }
                ("gt" | "greater_than" | ">", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::Gt([a, b])))
                }
                ("lt" | "less_than" | "<", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::Lt([a, b])))
                }
                // Arithmetic
                ("add" | "plus" | "+", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::Add([a, b])))
                }
                ("sub" | "minus" | "-", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::Sub([a, b])))
                }
                ("mul" | "times" | "*", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::Mul([a, b])))
                }
                // Conditional
                ("if" | "ite", 3) => {
                    let c = expr_to_egg_inner(&args[0], rec, env)?;
                    let t = expr_to_egg_inner(&args[1], rec, env)?;
                    let f = expr_to_egg_inner(&args[2], rec, env)?;
                    Ok(rec.add(KleisLang::Ite([c, t, f])))
                }
                // Bitvector operations
                ("bvconst", 2) => {
                    let v = expr_to_egg_inner(&args[0], rec, env)?;
                    let w = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::BvConst([v, w])))
                }
                ("bvadd", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::BvAdd([a, b])))
                }
                ("bvsub", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::BvSub([a, b])))
                }
                ("bvmul", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::BvMul([a, b])))
                }
                ("bvand", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::BvAnd([a, b])))
                }
                ("bvor", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::BvOr([a, b])))
                }
                ("bvxor", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::BvXor([a, b])))
                }
                ("bvshl", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::BvShl([a, b])))
                }
                ("bvashr", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::BvAshr([a, b])))
                }
                ("bvnot", 1) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    Ok(rec.add(KleisLang::BvNot([a])))
                }
                ("bvneg", 1) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    Ok(rec.add(KleisLang::BvNeg([a])))
                }
                ("bvlshr", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::BvLshr([a, b])))
                }
                ("bvult", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::BvUlt([a, b])))
                }
                ("bvule", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::BvUle([a, b])))
                }
                ("bvuge", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::BvUge([a, b])))
                }
                ("bvugt", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::BvUgt([a, b])))
                }
                ("zext", 2) => {
                    let m = expr_to_egg_inner(&args[0], rec, env)?;
                    let x = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::Zext([m, x])))
                }
                ("sext", 2) => {
                    let m = expr_to_egg_inner(&args[0], rec, env)?;
                    let x = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::Sext([m, x])))
                }
                ("extract", 3) => {
                    let h = expr_to_egg_inner(&args[0], rec, env)?;
                    let l = expr_to_egg_inner(&args[1], rec, env)?;
                    let x = expr_to_egg_inner(&args[2], rec, env)?;
                    Ok(rec.add(KleisLang::Extract([h, l, x])))
                }
                ("bvconcat", 2) => {
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::BvConcat([a, b])))
                }
                ("bvmux", 3) => {
                    let m = expr_to_egg_inner(&args[0], rec, env)?;
                    let x = expr_to_egg_inner(&args[1], rec, env)?;
                    let y = expr_to_egg_inner(&args[2], rec, env)?;
                    Ok(rec.add(KleisLang::BvMux([m, x, y])))
                }
                // Generic function application
                (fname, 1) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    Ok(rec.add(KleisLang::App1([f, a])))
                }
                (fname, 2) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    Ok(rec.add(KleisLang::App2([f, a, b])))
                }
                (fname, 3) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    let c = expr_to_egg_inner(&args[2], rec, env)?;
                    Ok(rec.add(KleisLang::App3([f, a, b, c])))
                }
                (fname, 4) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    let c = expr_to_egg_inner(&args[2], rec, env)?;
                    let d = expr_to_egg_inner(&args[3], rec, env)?;
                    Ok(rec.add(KleisLang::App4([f, a, b, c, d])))
                }
                (fname, 5) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    let c = expr_to_egg_inner(&args[2], rec, env)?;
                    let d = expr_to_egg_inner(&args[3], rec, env)?;
                    let e = expr_to_egg_inner(&args[4], rec, env)?;
                    Ok(rec.add(KleisLang::App5([f, a, b, c, d, e])))
                }
                (fname, 6) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    let c = expr_to_egg_inner(&args[2], rec, env)?;
                    let d = expr_to_egg_inner(&args[3], rec, env)?;
                    let e = expr_to_egg_inner(&args[4], rec, env)?;
                    let g = expr_to_egg_inner(&args[5], rec, env)?;
                    Ok(rec.add(KleisLang::App6([f, a, b, c, d, e, g])))
                }
                (fname, 7) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let a = expr_to_egg_inner(&args[0], rec, env)?;
                    let b = expr_to_egg_inner(&args[1], rec, env)?;
                    let c = expr_to_egg_inner(&args[2], rec, env)?;
                    let d = expr_to_egg_inner(&args[3], rec, env)?;
                    let e = expr_to_egg_inner(&args[4], rec, env)?;
                    let g = expr_to_egg_inner(&args[5], rec, env)?;
                    let h = expr_to_egg_inner(&args[6], rec, env)?;
                    Ok(rec.add(KleisLang::App7([f, a, b, c, d, e, g, h])))
                }
                (fname, 8) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let ids: Result<Vec<Id>, String> = args
                        .iter()
                        .map(|a| expr_to_egg_inner(a, rec, env))
                        .collect();
                    let ids = ids?;
                    Ok(rec.add(KleisLang::App8([
                        f, ids[0], ids[1], ids[2], ids[3], ids[4], ids[5], ids[6], ids[7],
                    ])))
                }
                (fname, 9) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let ids: Result<Vec<Id>, String> = args
                        .iter()
                        .map(|a| expr_to_egg_inner(a, rec, env))
                        .collect();
                    let ids = ids?;
                    Ok(rec.add(KleisLang::App9([
                        f, ids[0], ids[1], ids[2], ids[3], ids[4], ids[5], ids[6], ids[7], ids[8],
                    ])))
                }
                (fname, 10) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let ids: Result<Vec<Id>, String> = args
                        .iter()
                        .map(|a| expr_to_egg_inner(a, rec, env))
                        .collect();
                    let ids = ids?;
                    Ok(rec.add(KleisLang::App10([
                        f, ids[0], ids[1], ids[2], ids[3], ids[4], ids[5], ids[6], ids[7], ids[8],
                        ids[9],
                    ])))
                }
                (fname, 11) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let ids: Result<Vec<Id>, String> = args
                        .iter()
                        .map(|a| expr_to_egg_inner(a, rec, env))
                        .collect();
                    let ids = ids?;
                    Ok(rec.add(KleisLang::App11([
                        f, ids[0], ids[1], ids[2], ids[3], ids[4], ids[5], ids[6], ids[7], ids[8],
                        ids[9], ids[10],
                    ])))
                }
                (fname, 12) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let ids: Result<Vec<Id>, String> = args
                        .iter()
                        .map(|a| expr_to_egg_inner(a, rec, env))
                        .collect();
                    let ids = ids?;
                    Ok(rec.add(KleisLang::App12([
                        f, ids[0], ids[1], ids[2], ids[3], ids[4], ids[5], ids[6], ids[7], ids[8],
                        ids[9], ids[10], ids[11],
                    ])))
                }
                (fname, 13) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let ids: Result<Vec<Id>, String> = args
                        .iter()
                        .map(|a| expr_to_egg_inner(a, rec, env))
                        .collect();
                    let ids = ids?;
                    Ok(rec.add(KleisLang::App13([
                        f, ids[0], ids[1], ids[2], ids[3], ids[4], ids[5], ids[6], ids[7], ids[8],
                        ids[9], ids[10], ids[11], ids[12],
                    ])))
                }
                (fname, 14) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let ids: Result<Vec<Id>, String> = args
                        .iter()
                        .map(|a| expr_to_egg_inner(a, rec, env))
                        .collect();
                    let ids = ids?;
                    Ok(rec.add(KleisLang::App14([
                        f, ids[0], ids[1], ids[2], ids[3], ids[4], ids[5], ids[6], ids[7], ids[8],
                        ids[9], ids[10], ids[11], ids[12], ids[13],
                    ])))
                }
                (fname, 15) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let ids: Result<Vec<Id>, String> = args
                        .iter()
                        .map(|a| expr_to_egg_inner(a, rec, env))
                        .collect();
                    let ids = ids?;
                    Ok(rec.add(KleisLang::App15([
                        f, ids[0], ids[1], ids[2], ids[3], ids[4], ids[5], ids[6], ids[7], ids[8],
                        ids[9], ids[10], ids[11], ids[12], ids[13], ids[14],
                    ])))
                }
                (fname, 16) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let ids: Result<Vec<Id>, String> = args
                        .iter()
                        .map(|a| expr_to_egg_inner(a, rec, env))
                        .collect();
                    let ids = ids?;
                    Ok(rec.add(KleisLang::App16([
                        f, ids[0], ids[1], ids[2], ids[3], ids[4], ids[5], ids[6], ids[7], ids[8],
                        ids[9], ids[10], ids[11], ids[12], ids[13], ids[14], ids[15],
                    ])))
                }
                (fname, 17) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let ids: Result<Vec<Id>, String> = args
                        .iter()
                        .map(|a| expr_to_egg_inner(a, rec, env))
                        .collect();
                    let ids = ids?;
                    Ok(rec.add(KleisLang::App17([
                        f, ids[0], ids[1], ids[2], ids[3], ids[4], ids[5], ids[6], ids[7], ids[8],
                        ids[9], ids[10], ids[11], ids[12], ids[13], ids[14], ids[15], ids[16],
                    ])))
                }
                (fname, 18) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let ids: Result<Vec<Id>, String> = args
                        .iter()
                        .map(|a| expr_to_egg_inner(a, rec, env))
                        .collect();
                    let ids = ids?;
                    Ok(rec.add(KleisLang::App18([
                        f, ids[0], ids[1], ids[2], ids[3], ids[4], ids[5], ids[6], ids[7], ids[8],
                        ids[9], ids[10], ids[11], ids[12], ids[13], ids[14], ids[15], ids[16],
                        ids[17],
                    ])))
                }
                (fname, 19) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let ids: Result<Vec<Id>, String> = args
                        .iter()
                        .map(|a| expr_to_egg_inner(a, rec, env))
                        .collect();
                    let ids = ids?;
                    Ok(rec.add(KleisLang::App19([
                        f, ids[0], ids[1], ids[2], ids[3], ids[4], ids[5], ids[6], ids[7], ids[8],
                        ids[9], ids[10], ids[11], ids[12], ids[13], ids[14], ids[15], ids[16],
                        ids[17], ids[18],
                    ])))
                }
                (fname, 20) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let ids: Result<Vec<Id>, String> = args
                        .iter()
                        .map(|a| expr_to_egg_inner(a, rec, env))
                        .collect();
                    let ids = ids?;
                    Ok(rec.add(KleisLang::App20([
                        f, ids[0], ids[1], ids[2], ids[3], ids[4], ids[5], ids[6], ids[7], ids[8],
                        ids[9], ids[10], ids[11], ids[12], ids[13], ids[14], ids[15], ids[16],
                        ids[17], ids[18], ids[19],
                    ])))
                }
                (fname, 21) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let ids: Result<Vec<Id>, String> = args
                        .iter()
                        .map(|a| expr_to_egg_inner(a, rec, env))
                        .collect();
                    let ids = ids?;
                    Ok(rec.add(KleisLang::App21([
                        f, ids[0], ids[1], ids[2], ids[3], ids[4], ids[5], ids[6], ids[7], ids[8],
                        ids[9], ids[10], ids[11], ids[12], ids[13], ids[14], ids[15], ids[16],
                        ids[17], ids[18], ids[19], ids[20],
                    ])))
                }
                (fname, 22) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let ids: Result<Vec<Id>, String> = args
                        .iter()
                        .map(|a| expr_to_egg_inner(a, rec, env))
                        .collect();
                    let ids = ids?;
                    Ok(rec.add(KleisLang::App22([
                        f, ids[0], ids[1], ids[2], ids[3], ids[4], ids[5], ids[6], ids[7], ids[8],
                        ids[9], ids[10], ids[11], ids[12], ids[13], ids[14], ids[15], ids[16],
                        ids[17], ids[18], ids[19], ids[20], ids[21],
                    ])))
                }
                (fname, 23) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let ids: Result<Vec<Id>, String> = args
                        .iter()
                        .map(|a| expr_to_egg_inner(a, rec, env))
                        .collect();
                    let ids = ids?;
                    Ok(rec.add(KleisLang::App23([
                        f, ids[0], ids[1], ids[2], ids[3], ids[4], ids[5], ids[6], ids[7], ids[8],
                        ids[9], ids[10], ids[11], ids[12], ids[13], ids[14], ids[15], ids[16],
                        ids[17], ids[18], ids[19], ids[20], ids[21], ids[22],
                    ])))
                }
                (fname, 24) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let ids: Result<Vec<Id>, String> = args
                        .iter()
                        .map(|a| expr_to_egg_inner(a, rec, env))
                        .collect();
                    let ids = ids?;
                    Ok(rec.add(KleisLang::App24([
                        f, ids[0], ids[1], ids[2], ids[3], ids[4], ids[5], ids[6], ids[7], ids[8],
                        ids[9], ids[10], ids[11], ids[12], ids[13], ids[14], ids[15], ids[16],
                        ids[17], ids[18], ids[19], ids[20], ids[21], ids[22], ids[23],
                    ])))
                }
                (fname, n) if (25..=37).contains(&n) => {
                    let f = rec.add(KleisLang::Sym(Symbol::from(fname)));
                    let ids: Result<Vec<Id>, String> = args
                        .iter()
                        .map(|a| expr_to_egg_inner(a, rec, env))
                        .collect();
                    let ids = ids?;
                    let mut arr = [Id::from(0); 38];
                    arr[0] = f;
                    for (i, id) in ids.iter().enumerate() {
                        arr[i + 1] = *id;
                    }
                    match n {
                        25 => {
                            let a: [Id; 26] = arr[..26].try_into().unwrap();
                            Ok(rec.add(KleisLang::App25(a)))
                        }
                        26 => {
                            let a: [Id; 27] = arr[..27].try_into().unwrap();
                            Ok(rec.add(KleisLang::App26(a)))
                        }
                        27 => {
                            let a: [Id; 28] = arr[..28].try_into().unwrap();
                            Ok(rec.add(KleisLang::App27(a)))
                        }
                        28 => {
                            let a: [Id; 29] = arr[..29].try_into().unwrap();
                            Ok(rec.add(KleisLang::App28(a)))
                        }
                        29 => {
                            let a: [Id; 30] = arr[..30].try_into().unwrap();
                            Ok(rec.add(KleisLang::App29(a)))
                        }
                        30 => {
                            let a: [Id; 31] = arr[..31].try_into().unwrap();
                            Ok(rec.add(KleisLang::App30(a)))
                        }
                        31 => {
                            let a: [Id; 32] = arr[..32].try_into().unwrap();
                            Ok(rec.add(KleisLang::App31(a)))
                        }
                        32 => {
                            let a: [Id; 33] = arr[..33].try_into().unwrap();
                            Ok(rec.add(KleisLang::App32(a)))
                        }
                        33 => {
                            let a: [Id; 34] = arr[..34].try_into().unwrap();
                            Ok(rec.add(KleisLang::App33(a)))
                        }
                        34 => {
                            let a: [Id; 35] = arr[..35].try_into().unwrap();
                            Ok(rec.add(KleisLang::App34(a)))
                        }
                        35 => {
                            let a: [Id; 36] = arr[..36].try_into().unwrap();
                            Ok(rec.add(KleisLang::App35(a)))
                        }
                        36 => {
                            let a: [Id; 37] = arr[..37].try_into().unwrap();
                            Ok(rec.add(KleisLang::App36(a)))
                        }
                        37 => {
                            let a: [Id; 38] = arr[..38].try_into().unwrap();
                            Ok(rec.add(KleisLang::App37(a)))
                        }
                        _ => unreachable!(),
                    }
                }
                (fname, n) if n > 37 => Ok(rec.add(KleisLang::Sym(Symbol::from(format!(
                    "{}/_arity{}",
                    fname, n
                ))))),
                (fname, n) => Err(format!("Unsupported arity {} for function '{}'", n, fname)),
            }
        }
        Expression::Conditional {
            condition,
            then_branch,
            else_branch,
            ..
        } => {
            let c = expr_to_egg_inner(condition, rec, env)?;
            let t = expr_to_egg_inner(then_branch, rec, env)?;
            let f = expr_to_egg_inner(else_branch, rec, env)?;
            Ok(rec.add(KleisLang::Ite([c, t, f])))
        }
        Expression::Quantifier {
            quantifier,
            variables,
            body,
            where_clause,
            ..
        } => {
            // Nest multiple variables as chained quantifiers: ∀x.∀y.body
            let mut current_body = expr_to_egg_inner(body, rec, env)?;

            // If there's a where clause, fold it into the body as an implication (∀) or conjunction (∃)
            if let Some(wc) = where_clause {
                let wc_id = expr_to_egg_inner(wc, rec, env)?;
                current_body = match quantifier {
                    crate::ast::QuantifierKind::ForAll => {
                        rec.add(KleisLang::Implies([wc_id, current_body]))
                    }
                    crate::ast::QuantifierKind::Exists => {
                        rec.add(KleisLang::And([wc_id, current_body]))
                    }
                };
            }

            // Wrap from innermost variable outward
            for var in variables.iter().rev() {
                let var_sym = rec.add(KleisLang::Sym(Symbol::from(var.name.as_str())));
                current_body = match quantifier {
                    crate::ast::QuantifierKind::ForAll => {
                        rec.add(KleisLang::Forall([var_sym, current_body]))
                    }
                    crate::ast::QuantifierKind::Exists => {
                        rec.add(KleisLang::Exists([var_sym, current_body]))
                    }
                };
            }
            Ok(current_body)
        }
        Expression::Let {
            pattern,
            value,
            body,
            ..
        } => {
            let val_id = expr_to_egg_inner(value, rec, env)?;
            if let crate::ast::Pattern::Variable(var_name) = pattern {
                let mut new_env = env.clone();
                new_env.insert(var_name.clone(), val_id);
                expr_to_egg_inner(body, rec, &new_env)
            } else {
                expr_to_egg_inner(body, rec, env)
            }
        }
        _ => Err(format!(
            "Unsupported expression type for egg conversion: {:?}",
            std::mem::discriminant(expr)
        )),
    }
}

/// Convert egg's RecExpr back to a Kleis Expression.
/// Uses the type_map to restore correct type annotations on quantified variables.
pub fn egg_to_expr(rec: &RecExpr<KleisLang>, type_map: &HashMap<String, String>) -> Expression {
    let root = Id::from(rec.as_ref().len() - 1);
    egg_to_expr_inner(rec, root, type_map)
}

fn egg_to_expr_inner(
    rec: &RecExpr<KleisLang>,
    id: Id,
    type_map: &HashMap<String, String>,
) -> Expression {
    let node = &rec[id];
    match node {
        KleisLang::Num(n) => Expression::Const(n.to_string()),
        KleisLang::Bool(true) => Expression::Object("true".to_string()),
        KleisLang::Bool(false) => Expression::Object("false".to_string()),
        KleisLang::Sym(s) => Expression::Object(s.to_string()),
        KleisLang::And([a, b]) => Expression::Operation {
            name: "logical_and".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::Or([a, b]) => Expression::Operation {
            name: "logical_or".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::Not([a]) => Expression::Operation {
            name: "logical_not".to_string(),
            args: vec![egg_to_expr_inner(rec, *a, type_map)],
            span: None,
        },
        KleisLang::Implies([a, b]) => Expression::Operation {
            name: "implies".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::Eq([a, b]) => Expression::Operation {
            name: "equals".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::Neq([a, b]) => Expression::Operation {
            name: "neq".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::Ge([a, b]) => Expression::Operation {
            name: "geq".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::Le([a, b]) => Expression::Operation {
            name: "leq".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::Gt([a, b]) => Expression::Operation {
            name: "greater_than".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::Lt([a, b]) => Expression::Operation {
            name: "less_than".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::Add([a, b]) => Expression::Operation {
            name: "plus".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::Sub([a, b]) => Expression::Operation {
            name: "minus".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::Mul([a, b]) => Expression::Operation {
            name: "times".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::Ite([c, t, f]) => Expression::Conditional {
            condition: Box::new(egg_to_expr_inner(rec, *c, type_map)),
            then_branch: Box::new(egg_to_expr_inner(rec, *t, type_map)),
            else_branch: Box::new(egg_to_expr_inner(rec, *f, type_map)),
            span: None,
        },
        // Bitvector operations → Kleis expressions
        KleisLang::BvConst([v, w]) => Expression::Operation {
            name: "bvconst".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *v, type_map),
                egg_to_expr_inner(rec, *w, type_map),
            ],
            span: None,
        },
        KleisLang::BvAdd([a, b]) => Expression::Operation {
            name: "bvadd".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::BvSub([a, b]) => Expression::Operation {
            name: "bvsub".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::BvMul([a, b]) => Expression::Operation {
            name: "bvmul".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::BvAnd([a, b]) => Expression::Operation {
            name: "bvand".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::BvOr([a, b]) => Expression::Operation {
            name: "bvor".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::BvXor([a, b]) => Expression::Operation {
            name: "bvxor".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::BvShl([a, b]) => Expression::Operation {
            name: "bvshl".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::BvAshr([a, b]) => Expression::Operation {
            name: "bvashr".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::BvNot([a]) => Expression::Operation {
            name: "bvnot".to_string(),
            args: vec![egg_to_expr_inner(rec, *a, type_map)],
            span: None,
        },
        KleisLang::BvNeg([a]) => Expression::Operation {
            name: "bvneg".to_string(),
            args: vec![egg_to_expr_inner(rec, *a, type_map)],
            span: None,
        },
        KleisLang::BvLshr([a, b]) => Expression::Operation {
            name: "bvlshr".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::BvUlt([a, b]) => Expression::Operation {
            name: "bvult".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::BvUle([a, b]) => Expression::Operation {
            name: "bvule".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::BvUge([a, b]) => Expression::Operation {
            name: "bvuge".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::BvUgt([a, b]) => Expression::Operation {
            name: "bvugt".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::Zext([m, x]) => Expression::Operation {
            name: "zext".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *m, type_map),
                egg_to_expr_inner(rec, *x, type_map),
            ],
            span: None,
        },
        KleisLang::Sext([m, x]) => Expression::Operation {
            name: "sext".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *m, type_map),
                egg_to_expr_inner(rec, *x, type_map),
            ],
            span: None,
        },
        KleisLang::Extract([h, l, x]) => Expression::Operation {
            name: "extract".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *h, type_map),
                egg_to_expr_inner(rec, *l, type_map),
                egg_to_expr_inner(rec, *x, type_map),
            ],
            span: None,
        },
        KleisLang::BvConcat([a, b]) => Expression::Operation {
            name: "bvconcat".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *a, type_map),
                egg_to_expr_inner(rec, *b, type_map),
            ],
            span: None,
        },
        KleisLang::BvMux([m, x, y]) => Expression::Operation {
            name: "bvmux".to_string(),
            args: vec![
                egg_to_expr_inner(rec, *m, type_map),
                egg_to_expr_inner(rec, *x, type_map),
                egg_to_expr_inner(rec, *y, type_map),
            ],
            span: None,
        },
        KleisLang::App1([f, a]) => {
            let fname = extract_symbol(rec, *f);
            Expression::Operation {
                name: fname,
                args: vec![egg_to_expr_inner(rec, *a, type_map)],
                span: None,
            }
        }
        KleisLang::App2([f, a, b]) => {
            let fname = extract_symbol(rec, *f);
            Expression::Operation {
                name: fname,
                args: vec![
                    egg_to_expr_inner(rec, *a, type_map),
                    egg_to_expr_inner(rec, *b, type_map),
                ],
                span: None,
            }
        }
        KleisLang::App3([f, a, b, c]) => {
            let fname = extract_symbol(rec, *f);
            Expression::Operation {
                name: fname,
                args: vec![
                    egg_to_expr_inner(rec, *a, type_map),
                    egg_to_expr_inner(rec, *b, type_map),
                    egg_to_expr_inner(rec, *c, type_map),
                ],
                span: None,
            }
        }
        KleisLang::App4([f, a, b, c, d]) => {
            let fname = extract_symbol(rec, *f);
            Expression::Operation {
                name: fname,
                args: vec![
                    egg_to_expr_inner(rec, *a, type_map),
                    egg_to_expr_inner(rec, *b, type_map),
                    egg_to_expr_inner(rec, *c, type_map),
                    egg_to_expr_inner(rec, *d, type_map),
                ],
                span: None,
            }
        }
        KleisLang::App5([f, a, b, c, d, e]) => {
            let fname = extract_symbol(rec, *f);
            Expression::Operation {
                name: fname,
                args: vec![
                    egg_to_expr_inner(rec, *a, type_map),
                    egg_to_expr_inner(rec, *b, type_map),
                    egg_to_expr_inner(rec, *c, type_map),
                    egg_to_expr_inner(rec, *d, type_map),
                    egg_to_expr_inner(rec, *e, type_map),
                ],
                span: None,
            }
        }
        KleisLang::App6([f, a, b, c, d, e, g]) => {
            let fname = extract_symbol(rec, *f);
            Expression::Operation {
                name: fname,
                args: vec![
                    egg_to_expr_inner(rec, *a, type_map),
                    egg_to_expr_inner(rec, *b, type_map),
                    egg_to_expr_inner(rec, *c, type_map),
                    egg_to_expr_inner(rec, *d, type_map),
                    egg_to_expr_inner(rec, *e, type_map),
                    egg_to_expr_inner(rec, *g, type_map),
                ],
                span: None,
            }
        }
        KleisLang::App7([f, a, b, c, d, e, g, h]) => {
            let fname = extract_symbol(rec, *f);
            Expression::Operation {
                name: fname,
                args: vec![
                    egg_to_expr_inner(rec, *a, type_map),
                    egg_to_expr_inner(rec, *b, type_map),
                    egg_to_expr_inner(rec, *c, type_map),
                    egg_to_expr_inner(rec, *d, type_map),
                    egg_to_expr_inner(rec, *e, type_map),
                    egg_to_expr_inner(rec, *g, type_map),
                    egg_to_expr_inner(rec, *h, type_map),
                ],
                span: None,
            }
        }
        KleisLang::App8([f, a, b, c, d, e, g, h, i]) => {
            let fname = extract_symbol(rec, *f);
            Expression::Operation {
                name: fname,
                args: vec![
                    egg_to_expr_inner(rec, *a, type_map),
                    egg_to_expr_inner(rec, *b, type_map),
                    egg_to_expr_inner(rec, *c, type_map),
                    egg_to_expr_inner(rec, *d, type_map),
                    egg_to_expr_inner(rec, *e, type_map),
                    egg_to_expr_inner(rec, *g, type_map),
                    egg_to_expr_inner(rec, *h, type_map),
                    egg_to_expr_inner(rec, *i, type_map),
                ],
                span: None,
            }
        }
        KleisLang::App9([f, ..])
        | KleisLang::App10([f, ..])
        | KleisLang::App11([f, ..])
        | KleisLang::App12([f, ..])
        | KleisLang::App13([f, ..])
        | KleisLang::App14([f, ..])
        | KleisLang::App15([f, ..])
        | KleisLang::App16([f, ..])
        | KleisLang::App17([f, ..])
        | KleisLang::App18([f, ..])
        | KleisLang::App19([f, ..])
        | KleisLang::App20([f, ..])
        | KleisLang::App21([f, ..])
        | KleisLang::App22([f, ..])
        | KleisLang::App23([f, ..])
        | KleisLang::App24([f, ..])
        | KleisLang::App25([f, ..])
        | KleisLang::App26([f, ..])
        | KleisLang::App27([f, ..])
        | KleisLang::App28([f, ..])
        | KleisLang::App29([f, ..])
        | KleisLang::App30([f, ..])
        | KleisLang::App31([f, ..])
        | KleisLang::App32([f, ..])
        | KleisLang::App33([f, ..])
        | KleisLang::App34([f, ..])
        | KleisLang::App35([f, ..])
        | KleisLang::App36([f, ..])
        | KleisLang::App37([f, ..]) => {
            let fname = extract_symbol(rec, *f);
            let child_ids: Vec<Id> = node.children().iter().skip(1).copied().collect();
            Expression::Operation {
                name: fname,
                args: child_ids
                    .iter()
                    .map(|id| egg_to_expr_inner(rec, *id, type_map))
                    .collect(),
                span: None,
            }
        }
        KleisLang::Forall([v, body]) => {
            let var_name = extract_symbol(rec, *v);
            let type_ann = type_map
                .get(&var_name)
                .cloned()
                .unwrap_or_else(|| "ℤ".to_string());
            Expression::Quantifier {
                quantifier: crate::ast::QuantifierKind::ForAll,
                variables: vec![crate::ast::QuantifiedVar {
                    name: var_name,
                    type_annotation: Some(type_ann),
                }],
                where_clause: None,
                body: Box::new(egg_to_expr_inner(rec, *body, type_map)),
            }
        }
        KleisLang::Exists([v, body]) => {
            let var_name = extract_symbol(rec, *v);
            let type_ann = type_map
                .get(&var_name)
                .cloned()
                .unwrap_or_else(|| "ℤ".to_string());
            Expression::Quantifier {
                quantifier: crate::ast::QuantifierKind::Exists,
                variables: vec![crate::ast::QuantifiedVar {
                    name: var_name,
                    type_annotation: Some(type_ann),
                }],
                where_clause: None,
                body: Box::new(egg_to_expr_inner(rec, *body, type_map)),
            }
        }
    }
}

fn extract_symbol(rec: &RecExpr<KleisLang>, id: Id) -> String {
    match &rec[id] {
        KleisLang::Sym(s) => s.to_string(),
        _ => "<unknown>".to_string(),
    }
}

// ============================================================================
// Post-extraction passes: vacuous elimination and Skolemization
// ============================================================================

/// Check whether a symbol name appears free in an expression.
fn contains_free_var(expr: &Expression, var: &str) -> bool {
    match expr {
        Expression::Object(name) => name == var,
        Expression::Const(_) => false,
        Expression::Operation { args, .. } => args.iter().any(|a| contains_free_var(a, var)),
        Expression::Conditional {
            condition,
            then_branch,
            else_branch,
            ..
        } => {
            contains_free_var(condition, var)
                || contains_free_var(then_branch, var)
                || contains_free_var(else_branch, var)
        }
        Expression::Quantifier {
            variables,
            body,
            where_clause,
            ..
        } => {
            // If this quantifier rebinds the variable, it's no longer free inside
            if variables.iter().any(|v| v.name == var) {
                return false;
            }
            contains_free_var(body, var)
                || where_clause
                    .as_ref()
                    .is_some_and(|wc| contains_free_var(wc, var))
        }
        Expression::List(items) => items.iter().any(|i| contains_free_var(i, var)),
        _ => false,
    }
}

/// Eliminate vacuous quantifiers: ∀x.P → P when x not free in P (likewise ∃x.P → P).
fn eliminate_vacuous(expr: &Expression) -> Expression {
    match expr {
        Expression::Quantifier {
            quantifier,
            variables,
            body,
            where_clause,
        } => {
            let new_body = eliminate_vacuous(body);
            let new_wc = where_clause
                .as_ref()
                .map(|wc| Box::new(eliminate_vacuous(wc)));

            // Filter out variables that don't appear free in body or where_clause
            let live_vars: Vec<_> = variables
                .iter()
                .filter(|v| {
                    contains_free_var(&new_body, &v.name)
                        || new_wc
                            .as_ref()
                            .is_some_and(|wc| contains_free_var(wc, &v.name))
                })
                .cloned()
                .collect();

            if live_vars.is_empty() {
                new_body
            } else {
                Expression::Quantifier {
                    quantifier: quantifier.clone(),
                    variables: live_vars,
                    where_clause: new_wc,
                    body: Box::new(new_body),
                }
            }
        }
        Expression::Operation { name, args, span } => Expression::Operation {
            name: name.clone(),
            args: args.iter().map(eliminate_vacuous).collect(),
            span: span.clone(),
        },
        Expression::Conditional {
            condition,
            then_branch,
            else_branch,
            span,
        } => Expression::Conditional {
            condition: Box::new(eliminate_vacuous(condition)),
            then_branch: Box::new(eliminate_vacuous(then_branch)),
            else_branch: Box::new(eliminate_vacuous(else_branch)),
            span: span.clone(),
        },
        Expression::List(items) => Expression::List(items.iter().map(eliminate_vacuous).collect()),
        other => other.clone(),
    }
}

/// Skolemize: replace ∃-bound variables with fresh Skolem constants.
/// Only Skolemizes existentials NOT nested under any universal quantifier.
/// Returns the transformed expression and the list of (original_var, skolem_name, type_annotation) triples.
fn skolemize(
    expr: &Expression,
    counter: &mut usize,
) -> (Expression, Vec<(String, String, Option<String>)>) {
    let mut witnesses = Vec::new();
    let result = skolemize_outer(expr, counter, &mut witnesses);
    (result, witnesses)
}

/// Skolemize only outer existentials (those not under any ∀).
/// When we hit a ∀, we stop Skolemizing and preserve the structure.
fn skolemize_outer(
    expr: &Expression,
    counter: &mut usize,
    witnesses: &mut Vec<(String, String, Option<String>)>,
) -> Expression {
    match expr {
        Expression::Quantifier {
            quantifier,
            variables,
            body,
            where_clause,
        } => {
            match quantifier {
                crate::ast::QuantifierKind::Exists => {
                    // Outer ∃: replace bound variables with Skolem constants
                    let mut current = body.as_ref().clone();

                    if let Some(wc) = where_clause {
                        current = Expression::Operation {
                            name: "logical_and".to_string(),
                            args: vec![wc.as_ref().clone(), current],
                            span: None,
                        };
                    }

                    for var in variables {
                        let sk_name = format!("sk_{}_{}", var.name, counter);
                        *counter += 1;
                        witnesses.push((
                            var.name.clone(),
                            sk_name.clone(),
                            var.type_annotation.clone(),
                        ));
                        current = substitute_var(&current, &var.name, &sk_name);
                    }
                    skolemize_outer(&current, counter, witnesses)
                }
                crate::ast::QuantifierKind::ForAll => {
                    // Stop Skolemizing: ∃ under ∀ requires Skolem functions, not constants.
                    // Preserve the ∀ and everything beneath it unchanged.
                    Expression::Quantifier {
                        quantifier: quantifier.clone(),
                        variables: variables.clone(),
                        where_clause: where_clause.clone(),
                        body: body.clone(),
                    }
                }
            }
        }
        Expression::Operation { name, args, span } => Expression::Operation {
            name: name.clone(),
            args: args
                .iter()
                .map(|a| skolemize_outer(a, counter, witnesses))
                .collect(),
            span: span.clone(),
        },
        Expression::Conditional {
            condition,
            then_branch,
            else_branch,
            span,
        } => Expression::Conditional {
            condition: Box::new(skolemize_outer(condition, counter, witnesses)),
            then_branch: Box::new(skolemize_outer(then_branch, counter, witnesses)),
            else_branch: Box::new(skolemize_outer(else_branch, counter, witnesses)),
            span: span.clone(),
        },
        Expression::List(items) => Expression::List(
            items
                .iter()
                .map(|i| skolemize_outer(i, counter, witnesses))
                .collect(),
        ),
        other => other.clone(),
    }
}

/// Substitute all free occurrences of `var` with a fresh symbol `replacement`.
fn substitute_var(expr: &Expression, var: &str, replacement: &str) -> Expression {
    match expr {
        Expression::Object(name) => {
            if name == var {
                Expression::Object(replacement.to_string())
            } else {
                expr.clone()
            }
        }
        Expression::Const(_) => expr.clone(),
        Expression::Operation { name, args, span } => Expression::Operation {
            name: name.clone(),
            args: args
                .iter()
                .map(|a| substitute_var(a, var, replacement))
                .collect(),
            span: span.clone(),
        },
        Expression::Conditional {
            condition,
            then_branch,
            else_branch,
            span,
        } => Expression::Conditional {
            condition: Box::new(substitute_var(condition, var, replacement)),
            then_branch: Box::new(substitute_var(then_branch, var, replacement)),
            else_branch: Box::new(substitute_var(else_branch, var, replacement)),
            span: span.clone(),
        },
        Expression::Quantifier {
            quantifier,
            variables,
            body,
            where_clause,
        } => {
            // Don't substitute if this quantifier rebinds the variable
            if variables.iter().any(|v| v.name == var) {
                return expr.clone();
            }
            Expression::Quantifier {
                quantifier: quantifier.clone(),
                variables: variables.clone(),
                where_clause: where_clause
                    .as_ref()
                    .map(|wc| Box::new(substitute_var(wc, var, replacement))),
                body: Box::new(substitute_var(body, var, replacement)),
            }
        }
        Expression::List(items) => Expression::List(
            items
                .iter()
                .map(|i| substitute_var(i, var, replacement))
                .collect(),
        ),
        other => other.clone(),
    }
}

// ============================================================================
// Multi-phase simplification pipeline
// ============================================================================

/// Run equality saturation on a Kleis expression and return the simplified form.
///
/// Multi-phase pipeline:
/// 1. Egg with quantifier-aware rules (distribution, trivial elimination)
/// 2. Post-extraction: vacuous quantifier elimination
/// 3. Skolemization (∃-bound vars → fresh constants)
/// 4. Re-run egg on Skolemized body for further simplification
///
/// Returns the simplified expression, statistics, and Skolem witness bindings.
pub fn simplify(
    expr: &Expression,
    node_limit: usize,
    iter_limit: usize,
    time_limit_secs: u64,
) -> Result<SimplifyResult, String> {
    simplify_with_types(
        expr,
        node_limit,
        iter_limit,
        time_limit_secs,
        &HashMap::new(),
    )
}

/// Like `simplify`, but accepts an external type context for variables that are
/// bound at a higher scope (e.g., ∀ quantifiers that wrap this sub-expression).
pub fn simplify_with_types(
    expr: &Expression,
    node_limit: usize,
    iter_limit: usize,
    time_limit_secs: u64,
    external_types: &HashMap<String, String>,
) -> Result<SimplifyResult, String> {
    simplify_with_opts(
        expr,
        node_limit,
        iter_limit,
        time_limit_secs,
        external_types,
        false,
    )
}

/// Full-option simplification. When `skip_skolemize` is true, existential
/// quantifiers are preserved (used when simplifying inside a ∀ body where
/// Skolemization to constants is unsound).
pub fn simplify_with_opts(
    expr: &Expression,
    node_limit: usize,
    iter_limit: usize,
    time_limit_secs: u64,
    external_types: &HashMap<String, String>,
    skip_skolemize: bool,
) -> Result<SimplifyResult, String> {
    // Collect type annotations from the original expression (the "side-table")
    let mut type_map = collect_type_annotations(expr);
    // Merge external types (outer quantifier bindings take precedence if no local decl)
    for (k, v) in external_types {
        type_map.entry(k.clone()).or_insert_with(|| v.clone());
    }

    // Phase 1: egg with quantifier-aware rules
    let egg_expr = expr_to_egg(expr)?;
    let initial_size = egg_expr.as_ref().len();

    let rules = make_rules();
    let runner: Runner<KleisLang, ConstFold> = Runner::default()
        .with_expr(&egg_expr)
        .with_node_limit(node_limit)
        .with_iter_limit(iter_limit)
        .with_time_limit(std::time::Duration::from_secs(time_limit_secs))
        .run(&rules);

    let extractor = Extractor::new(&runner.egraph, AstSize);
    let (_, best_phase1) = extractor.find_best(runner.roots[0]);
    let phase1_expr = egg_to_expr(&best_phase1, &type_map);
    let _phase1_size = best_phase1.as_ref().len();
    let phase1_saturated = matches!(runner.stop_reason, Some(egg::StopReason::Saturated));
    let phase1_iters = runner.iterations.len();

    // Phase 2: vacuous quantifier elimination (tree walk)
    let phase2_expr = eliminate_vacuous(&phase1_expr);

    // Phase 3: Skolemization (∃ → fresh Skolem constants) — skip when under ∀
    let mut skolem_counter = 0;
    let (phase3_expr, skolem_witnesses) = if skip_skolemize {
        (phase2_expr.clone(), Vec::new())
    } else {
        skolemize(&phase2_expr, &mut skolem_counter)
    };

    // Phase 4: re-run egg on Skolemized result (if Skolemization did anything)
    let (final_expr, _final_size, total_iters, saturated) = if !skolem_witnesses.is_empty() {
        match expr_to_egg(&phase3_expr) {
            Ok(egg_expr2) => {
                let _phase3_size = egg_expr2.as_ref().len();
                let runner2: Runner<KleisLang, ConstFold> = Runner::default()
                    .with_expr(&egg_expr2)
                    .with_node_limit(node_limit)
                    .with_iter_limit(iter_limit)
                    .with_time_limit(std::time::Duration::from_secs(time_limit_secs))
                    .run(&rules);

                let extractor2 = Extractor::new(&runner2.egraph, AstSize);
                let (_, best2) = extractor2.find_best(runner2.roots[0]);
                let final_expr = egg_to_expr(&best2, &type_map);
                let sat2 = matches!(runner2.stop_reason, Some(egg::StopReason::Saturated));
                (
                    final_expr,
                    best2.as_ref().len(),
                    phase1_iters + runner2.iterations.len(),
                    phase1_saturated && sat2,
                )
            }
            Err(_) => {
                // If phase 4 fails to convert (e.g., unsupported node), return phase 3 result
                let size = count_nodes(&phase3_expr);
                (phase3_expr, size, phase1_iters, phase1_saturated)
            }
        }
    } else {
        let size = count_nodes(&phase2_expr);
        (phase2_expr, size, phase1_iters, phase1_saturated)
    };

    // Phase 5: CSE recovery — re-introduce let bindings for shared subtrees
    let flattened = flatten_implies(&final_expr);
    let cse_expr = cse_pass(&flattened);
    let cse_size = count_nodes(&cse_expr);

    Ok(SimplifyResult {
        expression: cse_expr,
        initial_nodes: initial_size,
        final_nodes: cse_size,
        cost: cse_size,
        iterations: total_iters,
        saturated,
        skolem_witnesses,
    })
}

/// Flatten right-nested implication chains:
///   A ⟹ (B ⟹ (C ⟹ D))  →  (A ∧ B ∧ C) ⟹ D
/// This doesn't change semantics but avoids deep right-recursion in the parser.
fn flatten_implies(expr: &Expression) -> Expression {
    match expr {
        Expression::Operation { name, args, span } if name == "implies" && args.len() == 2 => {
            let lhs = flatten_implies(&args[0]);
            let rhs = flatten_implies(&args[1]);

            // Collect a chain: A ⟹ (B ⟹ (C ⟹ conclusion))
            let mut antecedents = vec![lhs];
            let mut current = rhs;
            while let Expression::Operation {
                name: ref n,
                args: ref a,
                ..
            } = current
            {
                if n == "implies" && a.len() == 2 {
                    antecedents.push(flatten_implies(&a[0]));
                    current = flatten_implies(&a[1]);
                } else {
                    break;
                }
            }

            if antecedents.len() == 1 {
                Expression::Operation {
                    name: name.clone(),
                    args: vec![antecedents.pop().unwrap(), current],
                    span: span.clone(),
                }
            } else {
                // Build conjunction of antecedents
                let mut conj = antecedents.remove(0);
                for ant in antecedents {
                    conj = Expression::Operation {
                        name: "logical_and".to_string(),
                        args: vec![conj, ant],
                        span: None,
                    };
                }
                Expression::Operation {
                    name: "implies".to_string(),
                    args: vec![conj, current],
                    span: span.clone(),
                }
            }
        }
        Expression::Operation { name, args, span } => Expression::Operation {
            name: name.clone(),
            args: args.iter().map(flatten_implies).collect(),
            span: span.clone(),
        },
        Expression::Conditional {
            condition,
            then_branch,
            else_branch,
            span,
        } => Expression::Conditional {
            condition: Box::new(flatten_implies(condition)),
            then_branch: Box::new(flatten_implies(then_branch)),
            else_branch: Box::new(flatten_implies(else_branch)),
            span: span.clone(),
        },
        Expression::Quantifier {
            quantifier,
            variables,
            body,
            where_clause,
        } => Expression::Quantifier {
            quantifier: quantifier.clone(),
            variables: variables.clone(),
            body: Box::new(flatten_implies(body)),
            where_clause: where_clause
                .as_ref()
                .map(|wc| Box::new(flatten_implies(wc))),
        },
        other => other.clone(),
    }
}

/// Count AST nodes in an expression (for size reporting when not going through egg).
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
        Expression::List(items) => 1 + items.iter().map(count_nodes).sum::<usize>(),
        _ => 1,
    }
}

pub struct SimplifyResult {
    pub expression: Expression,
    pub initial_nodes: usize,
    pub final_nodes: usize,
    pub cost: usize,
    pub iterations: usize,
    pub saturated: bool,
    pub skolem_witnesses: Vec<(String, String, Option<String>)>,
}

// ============================================================================
// CSE (Common Subexpression Elimination) — let-recovery pass
// ============================================================================
//
// Egg's extractor produces a tree: shared subexpressions are duplicated.
// This pass walks the tree, hashes each subtree, identifies duplicates, and
// wraps them in `let` bindings so Z3 can exploit sharing.

/// Minimum AST node count for a subtree to be eligible for CSE.
/// Tiny expressions (variables, constants, small ops) aren't worth wrapping.
const CSE_MIN_SIZE: usize = 3;

/// Apply common subexpression elimination to an expression.
///
/// Identifies subtrees that appear 2+ times and wraps them in `let` bindings.
/// This recovers the sharing that egg's extractor discards.
pub fn cse_pass(expr: &Expression) -> Expression {
    let pp = crate::pretty_print::PrettyPrinter::new();

    // Collect all variable names bound by quantifiers in the tree.
    // Since all let bindings are hoisted to the top (above all quantifiers),
    // any candidate referencing a quantifier-bound variable would capture the
    // WRONG variable (a free constant instead of the bound one).
    let quantifier_bound = collect_quantifier_bound_vars(expr);

    // Phase 1: Walk the tree, hash every subtree, count occurrences.
    let mut counts: HashMap<String, usize> = HashMap::new();
    let mut sizes: HashMap<String, usize> = HashMap::new();
    count_subtrees(expr, &pp, &mut counts, &mut sizes);

    // Phase 2: Select candidates — duplicated subtrees above the size threshold.
    // Sort by size descending so we bind the largest subexpressions first
    // (inner duplicates inside a bound subtree get eliminated automatically).
    let mut candidates: Vec<(String, usize)> = counts
        .into_iter()
        .filter(|(key, count)| *count >= 2 && sizes.get(key).copied().unwrap_or(0) >= CSE_MIN_SIZE)
        .map(|(key, _count)| {
            let size = sizes[&key];
            (key, size)
        })
        .collect();
    candidates.sort_by_key(|a| std::cmp::Reverse(a.1));

    if candidates.is_empty() {
        return expr.clone();
    }

    // Phase 3: Assign names and build the replacement map.
    // For each candidate, generate a `__cse_N` name.
    let mut cse_map: Vec<(String, String, Expression)> = Vec::new(); // (canonical_str, cse_name, original_expr)
    for (cse_name_counter, (canonical, _size)) in candidates.iter().enumerate() {
        let cse_name = format!("__cse_{}", cse_name_counter);

        // Parse the canonical string back to get the original expression.
        // We stored the canonical form; now find the first matching subtree.
        // Instead of re-parsing, we'll do the replacement by canonical string matching.
        cse_map.push((
            canonical.clone(),
            cse_name,
            Expression::Object("".to_string()),
        ));
    }

    // Phase 4: Walk the tree again. For each subtree whose canonical form
    // matches a candidate, replace it with Object(cse_name).
    // We must go largest-first and only replace AFTER we've captured the value.
    //
    // Strategy: iteratively peel off one CSE binding at a time (outermost/largest first).
    let mut result = expr.clone();
    let mut bindings: Vec<(String, Expression)> = Vec::new(); // (cse_name, value_expr)

    for (canonical, _size) in &candidates {
        let cse_name = &cse_map.iter().find(|(c, _, _)| c == canonical).unwrap().1;

        // Extract the first occurrence as the value expression.
        let value_expr = match extract_first_match(&result, canonical, &pp) {
            Some(e) => e,
            None => continue,
        };

        // Scoping check: if the candidate references any quantifier-bound
        // variable, we cannot hoist it above the quantifier.
        let candidate_free = collect_free_vars(&value_expr);
        if !candidate_free.is_disjoint(&quantifier_bound) {
            continue;
        }

        // Count remaining occurrences after previous CSE substitutions
        let mut remaining = 0;
        count_specific_subtree(&result, canonical, &pp, &mut remaining);
        if remaining < 2 {
            continue;
        }

        // Replace ALL occurrences with Object(cse_name)
        let replacement = Expression::Object(cse_name.clone());
        result = replace_subtree(&result, canonical, &pp, &replacement);

        bindings.push((cse_name.clone(), value_expr));
    }

    // Phase 5: Wrap result in let bindings (innermost binding last → outermost first).
    // bindings are ordered largest-first, which means outermost-first.
    for (cse_name, value_expr) in bindings.into_iter().rev() {
        result = Expression::Let {
            pattern: crate::ast::Pattern::Variable(cse_name),
            type_annotation: None,
            value: Box::new(value_expr),
            body: Box::new(result),
            span: None,
        };
    }

    result
}

/// Collect all variable names bound by quantifiers anywhere in the expression tree.
fn collect_quantifier_bound_vars(expr: &Expression) -> HashSet<String> {
    let mut bound = HashSet::new();
    collect_qbound_recursive(expr, &mut bound);
    bound
}

fn collect_qbound_recursive(expr: &Expression, bound: &mut HashSet<String>) {
    match expr {
        Expression::Quantifier {
            variables,
            body,
            where_clause,
            ..
        } => {
            for v in variables {
                bound.insert(v.name.clone());
            }
            collect_qbound_recursive(body, bound);
            if let Some(wc) = where_clause {
                collect_qbound_recursive(wc, bound);
            }
        }
        Expression::Operation { args, .. } => {
            for arg in args {
                collect_qbound_recursive(arg, bound);
            }
        }
        Expression::Let { value, body, .. } => {
            collect_qbound_recursive(value, bound);
            collect_qbound_recursive(body, bound);
        }
        Expression::Conditional {
            condition,
            then_branch,
            else_branch,
            ..
        } => {
            collect_qbound_recursive(condition, bound);
            collect_qbound_recursive(then_branch, bound);
            collect_qbound_recursive(else_branch, bound);
        }
        Expression::List(items) => {
            for item in items {
                collect_qbound_recursive(item, bound);
            }
        }
        _ => {}
    }
}

/// Collect free variable names in an expression (Object nodes not shadowed by
/// inner quantifiers, let-bindings, or lambdas).
fn collect_free_vars(expr: &Expression) -> HashSet<String> {
    let mut free = HashSet::new();
    let bound: HashSet<String> = HashSet::new();
    collect_free_recursive(expr, &bound, &mut free);
    free
}

fn collect_free_recursive(expr: &Expression, bound: &HashSet<String>, free: &mut HashSet<String>) {
    match expr {
        Expression::Object(name) => {
            if !bound.contains(name) {
                free.insert(name.clone());
            }
        }
        Expression::Quantifier {
            variables,
            body,
            where_clause,
            ..
        } => {
            let mut inner_bound = bound.clone();
            for v in variables {
                inner_bound.insert(v.name.clone());
            }
            collect_free_recursive(body, &inner_bound, free);
            if let Some(wc) = where_clause {
                collect_free_recursive(wc, &inner_bound, free);
            }
        }
        Expression::Let {
            pattern,
            value,
            body,
            ..
        } => {
            collect_free_recursive(value, bound, free);
            let mut inner_bound = bound.clone();
            if let crate::ast::Pattern::Variable(name) = pattern {
                inner_bound.insert(name.clone());
            }
            collect_free_recursive(body, &inner_bound, free);
        }
        Expression::Lambda { params, body, .. } => {
            let mut inner_bound = bound.clone();
            for p in params {
                inner_bound.insert(p.name.clone());
            }
            collect_free_recursive(body, &inner_bound, free);
        }
        Expression::Operation { args, .. } => {
            for arg in args {
                collect_free_recursive(arg, bound, free);
            }
        }
        Expression::Conditional {
            condition,
            then_branch,
            else_branch,
            ..
        } => {
            collect_free_recursive(condition, bound, free);
            collect_free_recursive(then_branch, bound, free);
            collect_free_recursive(else_branch, bound, free);
        }
        Expression::List(items) => {
            for item in items {
                collect_free_recursive(item, bound, free);
            }
        }
        Expression::Const(_) | Expression::String(_) | Expression::Placeholder { .. } => {}
        _ => {}
    }
}

/// Recursively count all subtrees, recording their canonical string and size.
fn count_subtrees(
    expr: &Expression,
    pp: &crate::pretty_print::PrettyPrinter,
    counts: &mut HashMap<String, usize>,
    sizes: &mut HashMap<String, usize>,
) {
    let size = count_nodes(expr);
    if size >= CSE_MIN_SIZE {
        // Only hash subtrees that could be CSE candidates (skip atoms).
        // Skip quantifier bodies — they bind variables, so duplicating their
        // canonical string is misleading (the bound var makes them unique).
        if !matches!(expr, Expression::Quantifier { .. }) {
            let canonical = pp.format_expression(expr);
            *counts.entry(canonical.clone()).or_insert(0) += 1;
            sizes.entry(canonical).or_insert(size);
        }
    }

    // Recurse into children
    match expr {
        Expression::Operation { args, .. } => {
            for arg in args {
                count_subtrees(arg, pp, counts, sizes);
            }
        }
        Expression::Conditional {
            condition,
            then_branch,
            else_branch,
            ..
        } => {
            count_subtrees(condition, pp, counts, sizes);
            count_subtrees(then_branch, pp, counts, sizes);
            count_subtrees(else_branch, pp, counts, sizes);
        }
        Expression::Quantifier {
            body, where_clause, ..
        } => {
            count_subtrees(body, pp, counts, sizes);
            if let Some(wc) = where_clause {
                count_subtrees(wc, pp, counts, sizes);
            }
        }
        Expression::Let { value, body, .. } => {
            count_subtrees(value, pp, counts, sizes);
            count_subtrees(body, pp, counts, sizes);
        }
        Expression::List(items) => {
            for item in items {
                count_subtrees(item, pp, counts, sizes);
            }
        }
        _ => {}
    }
}

/// Count occurrences of a specific subtree (by canonical string).
fn count_specific_subtree(
    expr: &Expression,
    canonical: &str,
    pp: &crate::pretty_print::PrettyPrinter,
    count: &mut usize,
) {
    let size = count_nodes(expr);
    if size >= CSE_MIN_SIZE
        && !matches!(expr, Expression::Quantifier { .. })
        && pp.format_expression(expr) == canonical
    {
        *count += 1;
        return; // don't recurse into matched subtree
    }

    match expr {
        Expression::Operation { args, .. } => {
            for arg in args {
                count_specific_subtree(arg, canonical, pp, count);
            }
        }
        Expression::Conditional {
            condition,
            then_branch,
            else_branch,
            ..
        } => {
            count_specific_subtree(condition, canonical, pp, count);
            count_specific_subtree(then_branch, canonical, pp, count);
            count_specific_subtree(else_branch, canonical, pp, count);
        }
        Expression::Quantifier {
            body, where_clause, ..
        } => {
            count_specific_subtree(body, canonical, pp, count);
            if let Some(wc) = where_clause {
                count_specific_subtree(wc, canonical, pp, count);
            }
        }
        Expression::Let { value, body, .. } => {
            count_specific_subtree(value, canonical, pp, count);
            count_specific_subtree(body, canonical, pp, count);
        }
        Expression::List(items) => {
            for item in items {
                count_specific_subtree(item, canonical, pp, count);
            }
        }
        _ => {}
    }
}

/// Extract the first subtree matching a canonical string.
fn extract_first_match(
    expr: &Expression,
    canonical: &str,
    pp: &crate::pretty_print::PrettyPrinter,
) -> Option<Expression> {
    let size = count_nodes(expr);
    if size >= CSE_MIN_SIZE
        && !matches!(expr, Expression::Quantifier { .. })
        && pp.format_expression(expr) == canonical
    {
        return Some(expr.clone());
    }

    match expr {
        Expression::Operation { args, .. } => {
            for arg in args {
                if let Some(found) = extract_first_match(arg, canonical, pp) {
                    return Some(found);
                }
            }
        }
        Expression::Conditional {
            condition,
            then_branch,
            else_branch,
            ..
        } => {
            if let Some(found) = extract_first_match(condition, canonical, pp) {
                return Some(found);
            }
            if let Some(found) = extract_first_match(then_branch, canonical, pp) {
                return Some(found);
            }
            if let Some(found) = extract_first_match(else_branch, canonical, pp) {
                return Some(found);
            }
        }
        Expression::Quantifier {
            body, where_clause, ..
        } => {
            if let Some(found) = extract_first_match(body, canonical, pp) {
                return Some(found);
            }
            if let Some(wc) = where_clause
                && let Some(found) = extract_first_match(wc, canonical, pp)
            {
                return Some(found);
            }
        }
        Expression::Let { value, body, .. } => {
            if let Some(found) = extract_first_match(value, canonical, pp) {
                return Some(found);
            }
            if let Some(found) = extract_first_match(body, canonical, pp) {
                return Some(found);
            }
        }
        Expression::List(items) => {
            for item in items {
                if let Some(found) = extract_first_match(item, canonical, pp) {
                    return Some(found);
                }
            }
        }
        _ => {}
    }
    None
}

/// Replace all occurrences of a subtree (by canonical string) with a replacement expression.
fn replace_subtree(
    expr: &Expression,
    canonical: &str,
    pp: &crate::pretty_print::PrettyPrinter,
    replacement: &Expression,
) -> Expression {
    let size = count_nodes(expr);
    if size >= CSE_MIN_SIZE
        && !matches!(expr, Expression::Quantifier { .. })
        && pp.format_expression(expr) == canonical
    {
        return replacement.clone();
    }

    match expr {
        Expression::Operation { name, args, span } => Expression::Operation {
            name: name.clone(),
            args: args
                .iter()
                .map(|a| replace_subtree(a, canonical, pp, replacement))
                .collect(),
            span: span.clone(),
        },
        Expression::Conditional {
            condition,
            then_branch,
            else_branch,
            span,
        } => Expression::Conditional {
            condition: Box::new(replace_subtree(condition, canonical, pp, replacement)),
            then_branch: Box::new(replace_subtree(then_branch, canonical, pp, replacement)),
            else_branch: Box::new(replace_subtree(else_branch, canonical, pp, replacement)),
            span: span.clone(),
        },
        Expression::Quantifier {
            quantifier,
            variables,
            body,
            where_clause,
        } => Expression::Quantifier {
            quantifier: quantifier.clone(),
            variables: variables.clone(),
            body: Box::new(replace_subtree(body, canonical, pp, replacement)),
            where_clause: where_clause
                .as_ref()
                .map(|wc| Box::new(replace_subtree(wc, canonical, pp, replacement))),
        },
        Expression::Let {
            pattern,
            type_annotation,
            value,
            body,
            span,
        } => Expression::Let {
            pattern: pattern.clone(),
            type_annotation: type_annotation.clone(),
            value: Box::new(replace_subtree(value, canonical, pp, replacement)),
            body: Box::new(replace_subtree(body, canonical, pp, replacement)),
            span: span.clone(),
        },
        Expression::List(items) => Expression::List(
            items
                .iter()
                .map(|i| replace_subtree(i, canonical, pp, replacement))
                .collect(),
        ),
        _ => expr.clone(),
    }
}

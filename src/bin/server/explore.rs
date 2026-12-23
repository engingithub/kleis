//! Breadth-first exploration of deterministic discrete Kleis theories (ADR-037).
//! The complete state is the integer vector. Only the theory interprets it.
use super::{VerifyGraphRequest, build_sim_structure};
use axum::{Json, http::StatusCode};
use kleis::{ast::Expression, evaluator::Evaluator, kleis_parser::parse_kleis_program};
use serde::{Deserialize, Serialize};
use std::{
    collections::HashMap,
    time::{Duration, Instant},
};
use tokio::sync::Semaphore;

// Bound both the search and the size of a response. A deadline is cooperative:
// a single in-progress Kleis evaluation cannot be preempted.
const MAX_STATES: usize = 4096;
const MAX_EDGES: usize = 32768;
const MAX_VALUE: u64 = (1 << 53) - 1; // exact in the editor's JS numbers
static WORKERS: Semaphore = Semaphore::const_new(2);

#[derive(Deserialize)]
pub(super) struct Request {
    #[serde(flatten)]
    graph: VerifyGraphRequest,
    state: Vec<i64>,
    max_states: usize,
}

#[derive(Serialize, Debug)]
pub(super) struct Report {
    // Only an exhausted queue proves the entire reachable space was visited.
    limit: Option<&'static str>,
    nodes: Vec<Node>,
    edges: Vec<Edge>,
}

#[derive(Serialize, Debug)]
struct Node {
    state: Vec<i64>,
    // First discovery in BFS gives a shortest trace, even with cycles.
    via: Option<usize>,
    expanded: bool,
    halt_reason: Option<String>,
}

#[derive(Serialize, Debug)]
struct Edge {
    from: usize,
    action: usize,
    to: usize,
}

pub(super) async fn handler(
    Json(req): Json<Request>,
) -> Result<Json<Report>, (StatusCode, String)> {
    let permit = WORKERS
        .try_acquire()
        .map_err(|_| (StatusCode::TOO_MANY_REQUESTS, "Exploration busy".to_owned()))?;
    tokio::task::spawn_blocking(move || {
        let _permit = permit;
        run(req)
    })
    .await
    .map_err(|_| {
        (
            StatusCode::INTERNAL_SERVER_ERROR,
            "Exploration worker failed".to_owned(),
        )
    })?
    .map(Json)
    .map_err(|e| (StatusCode::UNPROCESSABLE_ENTITY, e))
}

fn run(req: Request) -> Result<Report, String> {
    let g = &req.graph;
    let n = g.components.len();
    if !(1..=MAX_STATES).contains(&req.max_states)
        || !(1..=128).contains(&n)
        || g.incidence.v > 256
        || g.incidence.p != g.port_labels.len()
        || g.incidence.p > 2048
        || g.incidence.entries.len() > 4096
    {
        return Err(
            "Expected 1–4096 states, 1–128 components, ≤256 nets, ≤2048 ports and ≤4096 entries"
                .into(),
        );
    }
    if req.state.len() != n || req.state.iter().any(|v| v.unsigned_abs() > MAX_VALUE) {
        return Err("Provide one exact JS integer per component".into());
    }
    if g.port_labels.iter().any(|label| {
        !label
            .split_once(':')
            .and_then(|(i, _)| i.parse::<usize>().ok())
            .is_some_and(|i| i < n)
    }) || g.incidence.entries.iter().any(|e| {
        e.net >= g.incidence.v || e.port >= g.incidence.p || i32::try_from(e.value).is_err()
    }) {
        return Err("Invalid incidence coordinates, weight or port label".into());
    }
    // These names become a file stem or a Kleis identifier in the preamble.
    let name = |s: &str| !s.is_empty() && s.bytes().all(|c| c.is_ascii_alphanumeric() || c == b'_');
    if !name(&g.domain)
        || g.components
            .iter()
            .any(|c| c.component_type.as_deref().is_some_and(|t| !name(t)))
    {
        return Err("Invalid theory or component type name".into());
    }
    let base = std::path::Path::new("std_template_lib").join(&g.domain);
    let templates = kleis::kleist_parser::parse_kleist_file(&base.with_extension("kleist"))
        .map_err(|e| e.to_string())?;
    if !templates.templates.iter().any(|t| {
        t.name.starts_with("__domain_")
            && t.metadata.get("sim_mode").is_some_and(|v| v == "discrete")
    }) {
        return Err("Exploration requires a discrete domain".into());
    }
    let theory =
        std::fs::read_to_string(base.with_extension("kleis")).map_err(|e| e.to_string())?;
    let structure = build_sim_structure(&g.components, &g.incidence, &g.port_labels, &theory);
    search(
        &format!("{structure}\n{theory}"),
        req.state,
        req.max_states,
        MAX_EDGES,
        Duration::from_secs(60),
    )
}

fn call(eval: &Evaluator, name: &str, indices: &[usize]) -> Result<Expression, String> {
    eval.eval_concrete(&Expression::Operation {
        name: name.into(),
        args: indices
            .iter()
            .map(|i| Expression::Const(i.to_string()))
            .collect(),
        span: None,
    })
    .map_err(|e| format!("{name}{indices:?}: {e}"))
}

// A symbolic result or evaluator failure is never an absent transition.
fn boolean(eval: &Evaluator, name: &str, indices: &[usize]) -> Result<bool, String> {
    match call(eval, name, indices)? {
        Expression::Const(s) | Expression::Object(s) if s == "true" => Ok(true),
        Expression::Const(s) | Expression::Object(s) if s == "false" => Ok(false),
        _ => Err(format!(
            "{name}{indices:?} did not return a concrete Boolean"
        )),
    }
}

fn fire(eval: &Evaluator, action: usize, c: usize) -> Result<i64, String> {
    if let Expression::Const(s) = call(eval, "sim_fire", &[action, c])? {
        if let Ok(v) = s.parse::<i64>() {
            if v.unsigned_abs() <= MAX_VALUE {
                return Ok(v);
            }
        }
    }
    Err(format!(
        "sim_fire({action}, {c}) must return an exact JS integer"
    ))
}

fn state_definition(state: &[i64]) -> String {
    format!("define sim_state = {state:?}\n")
}

fn search(
    source: &str,
    initial: Vec<i64>,
    max_states: usize,
    max_edges: usize,
    budget: Duration,
) -> Result<Report, String> {
    let start = Instant::now();
    let width = initial.len();
    let mut eval = Evaluator::new();
    let program =
        parse_kleis_program(&(state_definition(&initial) + source)).map_err(|e| e.to_string())?;
    eval.load_program(&program)?;
    let mut seen = HashMap::from([(initial.clone(), 0)]);
    let mut report = Report {
        limit: None,
        nodes: vec![Node {
            state: initial,
            via: None,
            expanded: false,
            halt_reason: None,
        }],
        edges: vec![],
    };
    // Appending discoveries to nodes makes the unexpanded suffix a FIFO.
    let mut from = 0;
    while from < report.nodes.len() {
        if from > 0 {
            let update = parse_kleis_program(&state_definition(&report.nodes[from].state))
                .map_err(|e| e.to_string())?;
            eval.load_program(&update)?;
        }
        let first_edge = report.edges.len();
        for action in 0..width {
            if start.elapsed() >= budget {
                report.limit = Some("time");
                return Ok(report);
            }
            if !boolean(&eval, "sim_enabled", &[action])? {
                continue;
            }
            if report.edges.len() == max_edges {
                report.limit = Some("edges");
                return Ok(report);
            }
            // All outputs of a firing read the same source, including when
            // another enabled action was just explored from this state.
            let mut next = Vec::with_capacity(width);
            for c in 0..width {
                if start.elapsed() >= budget {
                    report.limit = Some("time");
                    return Ok(report);
                }
                next.push(fire(&eval, action, c)?);
            }
            let to = if let Some(&id) = seen.get(&next) {
                id
            } else {
                if seen.len() == max_states {
                    report.limit = Some("states");
                    return Ok(report);
                }
                let id = report.nodes.len();
                seen.insert(next.clone(), id);
                report.nodes.push(Node {
                    state: next,
                    via: Some(report.edges.len()),
                    expanded: false,
                    halt_reason: None,
                });
                id
            };
            report.edges.push(Edge { from, action, to });
        }
        let halted = first_edge == report.edges.len();
        if boolean(&eval, "sim_halted", &[])? != halted {
            return Err(format!(
                "sim_halted disagrees with enabled actions at state {from}"
            ));
        }
        if halted {
            match call(&eval, "sim_halt_reason", &[])? {
                Expression::String(reason) if !reason.is_empty() => {
                    report.nodes[from].halt_reason = Some(reason)
                }
                _ => return Err("sim_halt_reason must return a nonempty string".into()),
            }
        }
        report.nodes[from].expanded = true;
        from += 1;
    }
    Ok(report)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn linear() -> Request {
        let s = super::super::simulate_graph_tests::linear_workflow();
        Request {
            graph: VerifyGraphRequest {
                domain: s.domain,
                components: s.components,
                incidence: s.incidence,
                port_labels: s.port_labels,
            },
            state: vec![1, 0, 0, 0, 0],
            max_states: 3,
        }
    }

    #[test]
    fn linear_workflow_and_deadlock() {
        let r = run(linear()).unwrap();
        assert_eq!(r.limit, None);
        assert_eq!(r.nodes.len(), 3);
        assert_eq!(r.nodes[2].state, [0, 0, 0, 0, 1]);
        assert_eq!(r.nodes[2].halt_reason.as_deref(), Some("completed"));
        assert_eq!(r.edges.iter().map(|e| e.action).collect::<Vec<_>>(), [1, 3]);
        let mut empty = linear();
        empty.state.fill(0);
        let r = run(empty).unwrap();
        assert_eq!(r.nodes[0].halt_reason.as_deref(), Some("deadlock"));
        assert!(r.edges.is_empty());
    }

    // An independent discrete domain: two choices converge on the same
    // state. The first component is the location, the second is unchanged.
    const DIAMOND: &str = r#"
define here = nth(sim_state,0)
define sim_enabled(t) = (here = 0) ∨ ((here < 3) ∧ (t = 0))
define sim_fire(t,c) = if c = 1 then nth(sim_state,1) else (if here = 0 then t + 1 else 3)
define sim_halted() = here = 3
define sim_halt_reason() = "finished"
"#;
    const LOOP: &str = r#"
define sim_enabled(t) = true
define sim_fire(t,c) = 1 - nth(sim_state,c)
define sim_halted() = false
"#;
    const TIME: Duration = Duration::from_secs(10);

    #[test]
    fn branches_share_destinations_and_keep_first_shortest_trace() {
        let r = search(DIAMOND, vec![0, 9], 4, 4, TIME).unwrap();
        assert_eq!(r.limit, None);
        assert_eq!(
            r.edges
                .iter()
                .map(|e| (e.from, e.action, e.to))
                .collect::<Vec<_>>(),
            [(0, 0, 1), (0, 1, 2), (1, 0, 3), (2, 0, 3)]
        );
        assert_eq!(r.nodes.len(), 4);
        assert_eq!(r.nodes[3].via, Some(2));
        assert_eq!(r.nodes[3].halt_reason.as_deref(), Some("finished"));
        for (i, n) in r.nodes.iter().enumerate() {
            assert_eq!(n.state, [i as i64, 9]);
            assert!(n.expanded);
        }
    }

    #[test]
    fn exact_limits_still_allow_back_edges_and_parallel_actions() {
        let r = search(LOOP, vec![0, 0], 2, 4, TIME).unwrap();
        assert_eq!(r.limit, None);
        assert_eq!(r.nodes.len(), 2);
        assert_eq!(r.edges.len(), 4);
        assert!(
            r.nodes
                .iter()
                .all(|s| s.expanded && s.halt_reason.is_none())
        );
        assert_eq!(r.edges[3].to, 0);
        assert_eq!(r.nodes[0].via, None);
    }

    #[test]
    fn truncation_never_manufactures_a_terminal() {
        let unbounded = LOOP.replace("1 - nth(sim_state,c)", "1 + nth(sim_state,c)");
        for (limit, r) in [
            ("states", search(&unbounded, vec![0], 3, 10, TIME).unwrap()),
            ("edges", search(LOOP, vec![0, 0], 2, 1, TIME).unwrap()),
            ("time", search(LOOP, vec![0], 2, 2, Duration::ZERO).unwrap()),
        ] {
            assert_eq!(r.limit, Some(limit));
            assert!(r.nodes.iter().any(|n| !n.expanded));
            assert!(r.nodes.iter().all(|n| n.halt_reason.is_none()));
            assert!(r.edges.iter().all(|e| e.to < r.nodes.len()));
        }
    }

    #[test]
    fn symbolic_fractional_or_inconsistent_theories_are_errors() {
        for (before, after) in [
            ("= true", "= missing(t)"),
            ("1 - nth(sim_state,c)", "missing(c)"),
            ("1 - nth(sim_state,c)", "1.5"),
            ("1 - nth(sim_state,c)", "9007199254740992"),
            ("= false", "= true"),
            ("= true", "= false"),
        ] {
            assert!(
                search(&LOOP.replace(before, after), vec![0], 2, 2, TIME).is_err(),
                "{after}"
            );
        }
        assert!(search("define broken(", vec![0], 2, 2, TIME).is_err());
        assert!(
            search(
                &DIAMOND.replace("\"finished\"", "missing()"),
                vec![3, 9],
                3,
                3,
                TIME
            )
            .is_err()
        );
    }

    #[test]
    fn reject_invalid_inputs_before_evaluation() {
        let mutations: &[fn(&mut Request)] = &[
            |q| q.max_states = 0,
            |q| q.max_states = 4097,
            |q| q.graph.domain = "../petri_net".into(),
            |q| q.graph.domain = "bond_graph".into(),
            |q| q.graph.incidence.entries[0].net = 4,
            |q| q.graph.incidence.entries[0].port = 5,
            |q| q.graph.port_labels[0] = "5:bad".into(),
            |q| q.graph.components[0].component_type = Some("Bad\nidentifier".into()),
            |q| q.state.clear(),
            |q| q.state[0] = i64::MIN,
        ];
        for mutation in mutations {
            let mut q = linear();
            mutation(&mut q);
            assert!(run(q).is_err());
        }
    }

    #[test]
    fn step_and_exploration_agree_on_successor_and_halt() {
        let report = run(linear()).unwrap();
        for edge in report.edges {
            let mut request = super::super::simulate_graph_tests::linear_workflow();
            request.action = super::super::SimulateAction::Step;
            request.state = report.nodes[edge.from]
                .state
                .iter()
                .map(|v| *v as f64)
                .collect();
            let response = super::super::simulate_graph_core(request);
            assert!(response.error.is_none());
            assert_eq!(response.fired, Some(edge.action));
            let target = &report.nodes[edge.to];
            assert_eq!(
                response.state,
                target.state.iter().map(|v| *v as f64).collect::<Vec<_>>()
            );
            assert_eq!(response.halt_reason, target.halt_reason);
            assert_eq!(
                response.enabled,
                if edge.to == 1 { vec![3] } else { vec![] }
            );
        }
    }
}

# Current Kleis Working-Tree Status

**Reviewed:** 2026-12-11  
**Scope:** local implementation and documentation, including untracked additions; not a release announcement.

This snapshot distinguishes source code present in the working tree from completed
validation. No Rust build, Rust test suite, solver acceptance run, or publication
build was run for this documentation update. Earlier dated test results remain
historical evidence, not a fresh pass for this combined working tree.

## Commit preparation validation — 2026-12-11

After the documentation-only review, commit preparation ran formatting and
strict Clippy successfully. `cargo test --all` passed: **2,669 passed, zero
failed, 67 ignored** across 173 result groups, including vendored Z3 doctests.
All 79 tests in the three new regression files passed. Strict manual validation
parsed 259 eligible blocks across 43 files (559 total blocks); the link checker
checked 319 links with none broken. The sitemap was regenerated.

Lint preparation removed unused helpers and a never-read field, grouped internal
walker limits, and applied compiler-suggested style fixes. No test assertions
were removed. These results supersede the pending software-test status of the
initial documentation review below; they do not settle the listed mathematical
soundness questions or establish research-corpus/publication acceptance.

## Implemented in the working tree

| Area | Implementation | Evidence |
|---|---|---|
| Equality saturation | Optional `egg` dependency, enabled by the default `egg-simplify` feature; AST conversion, rewrite rules, extraction, integer/Boolean/bit-vector constant folding | [Cargo.toml](../../Cargo.toml), [simplifier](../../src/theory_mcp/egg_simplify.rs) |
| Simplification pipeline | Vacuous-quantifier elimination, Skolem witness tracking, repeated saturation, common-subexpression recovery into `let` bindings | [simplifier](../../src/theory_mcp/egg_simplify.rs) |
| Deep simplification | Definition expansion, branch decomposition, opaque functions, cache, traversal statistics and depth limit | [theory engine](../../src/theory_mcp/engine.rs) |
| Theory tools | `simplify` and `simplify_deep`; proposition/value routing and verification-error reporting | [server](../../src/theory_mcp/server.rs), [manual](../manual/src/chapters/27-theory-building.md) |
| Bit-vector inference | Static checks for concrete widths in definitions, calls and examples | [type inference](../../src/type_inference.rs) |
| Bit-vector solver translation | Parametric quantifier types, literal coercion, signed/unsigned comparisons, extraction, extension, concatenation and multiplexer | [backend](../../src/solvers/z3/backend.rs), [manual](../manual/src/chapters/16-bit-vectors.md) |
| Bit-vector library | Multiplexer identities and extraction/extension round-trip axioms | [library](../../stdlib/bitvector.kleis) |
| Solver controls | Composed tactics, optional pre-simplification, timeout clamping, debug diagnostics; opt-in consistency-check bypass | [configuration](../config.md) |
| Datatype matching | Z3 accessor/recognizer-based translation, including nested constructor and constant patterns | [backend](../../src/solvers/z3/backend.rs) |
| Parser | Right-associative implication and iterative parsing of `else if` chains | [parser](../../src/kleis_parser.rs) |
| Printer | Precedence-aware parentheses and expanded round-trip regression coverage | [printer](../../src/pretty_print.rs), [tests](../../tests/operator_precedence_test.rs) |
| Evaluator | Unsupported compound equality can remain symbolic; substitution/shadowing regression coverage | [helpers](../../src/evaluator/helpers.rs), [engine](../../src/theory_mcp/engine.rs) |
| CLI | Main execution runs on a 64 MiB thread stack | [CLI](../../src/bin/kleis.rs) |
| Publishing | KDP trade-book template; unnumbered arXiv headings; paper-source deployment and sitemap additions | [trade-book template](../../stdlib/templates/kdp_trade_book.kleis), [scripts](../../scripts/README.md) |
| Supporting scripts | Simplifier formatting/runners, Bellman regeneration, Podman Linux build and backup scripts | [scripts index](../../scripts/README.md) |

## Regression coverage present, not rerun

The three new test files contain 79 `#[test]` functions:

- [Bit-vector/Z3 evaluation](../../tests/bv_z3_evaluation_test.rs): 52.
- [Common-subexpression elimination](../../tests/cse_pass_test.rs): 22.
- [Datatype matching](../../tests/match_datatype_regression.rs): 5.

There are also additions to existing bit-vector and operator-precedence tests and
the theory engine's unit tests. Counts describe source declarations, not passing
results. The new simplifier and these three test files were untracked at review;
include them with their dependent code when preparing commits.

## Partial implementation and unresolved questions

1. **Width enforcement** remains partial. [Static width checks](../../src/type_checker/widths.rs)
   reject conflicting concrete widths in top-level definitions and example expressions.
   Symbolic widths and expressions without inferred widths can still pass `kleis check`
   and require further validation.
2. **Quantifier soundness:** the implementation includes Skolemization and
   post-walk quantifier transformations. Review dependencies, scope and the
   intended equivalence/equisatisfiability contract before relying on transformed
   quantified formulas as proof certificates.
3. **Resource limits:** e-graph limits apply per saturation run; deep traversal,
   expansion, caching and output construction are not covered by a global memory
   or wall-clock bound. Output can grow.
4. **MCP schema drift:** `simplify` advertises 10,000 nodes / 5 seconds, but its
   handler defaults to 100,000 / 30. The handler accepts `keep_opaque`, absent from
   the advertised schema. Documentation describes handler behavior; source schema
   reconciliation remains code work.
5. **Deployment cleanup:** `scripts/deploy-site.sh` repeats the paper-source copy
   block. Publishing changes have not been exercised in this review.
6. **Validation:** the combined working tree still needs the checks in
   [quality gates](../QUALITY_GATES.md). This documentation edit establishes no
   new runtime, mathematical, numerical or publication acceptance result.

## Research corpus and plans

The untracked inventory at review included 94 `theories/*.kleis` files, 53 Kleis
paper sources and 31 PDFs under `docs/papers`. These counts exclude ignored files
and are a dated inventory, not release metrics.

The corpus includes Bellman/Krylov game models and pipeline policies; causal and
conformal reconstruction; projection/gauge admissibility; Riesz dynamics;
renormalization bridges; QED identifiability audits; gravity and nonlocal radial
models; books, essays and supporting figures.

Existence of an encoding or PDF does not establish its premises, physical
interpretation or claimed theorem. In particular, Bessel-order rigidity,
`pot_tangent_space_step1.kleis`, and the Riesz causal-realization development
contain retracted, rejected or abandoned routes. Preserve those negative results.
Standard Model realizability is not a uniqueness/selection result.

The plans in [plans/](../plans/) retain their proposed acceptance criteria.
Available infrastructure does not establish Bellman saturation, completion of a
compilation pipeline, or resolution of an analytic research gap. Dated research
progress and its obstructions remain in [NEXT_SESSION](../NEXT_SESSION.md).

## Documentation validation — 2026-12-11

- Repository Markdown link checker: 319 checked links, no broken links across
  its 375-file scan (its scope includes additional ignored Markdown).
- Manual pattern validator: 43 files and 559 code blocks passed. This was the
  lightweight pattern mode, not strict Kleis parser or solver validation.
- Newly added local links were also checked separately for target existence.

## Repository and documentation maintenance

Ignore rules and staged removal of previously tracked generated/game artifacts
are housekeeping, not deletion of product functionality. Untracked implementation
files must be distinguished from deliberately ignored experiments and outputs.
Editor settings and generated PDFs/HTML are separate from language changes.

The Markdown review scanned repository-visible `.md` files, including hidden
project documentation, while excluding build/dependency output directories.
Relevant current guides were reconciled with source. Historical sessions,
versioned grammar notes, research records, third-party documentation and unrelated
component guides were retained rather than rewritten as current acceptance claims.
Generated manual HTML was not rebuilt; the Markdown manual is the edited source.

Commit messages must be ASCII. Run the required quality/link checks before
committing; pushing requires explicit authorization. No commit or push was made
as part of this documentation update.

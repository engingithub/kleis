# Kleis Documentation

**Current software snapshot:** [Working-tree status](development/CURRENT_STATUS.md)
(2026-12-11), including implemented features, incomplete work and validation limits.

Comprehensive documentation for the Kleis symbolic language and computational framework.

---

## 📚 Quick Links

| Document | Description |
|----------|-------------|
| [NEXT_SESSION.md](NEXT_SESSION.md) | **Start here** - Current priorities and context |
| [adr/README.md](adr/README.md) | Architecture Decision Records (including ADR-038 and ADR-039) |
| [grammar/kleis_grammar_v100.ebnf](grammar/kleis_grammar_v100.ebnf) | Current grammar specification (v1.00 — converged) |
| [../README.md](../README.md) | Project overview |

---

## 🏗️ Architecture Decision Records (ADRs)

**Directory:** [`adr/`](adr/README.md)

Architecture records documenting key design choices:

| Key ADRs | Description |
|----------|-------------|
| [ADR-011](adr/adr-011-notebook-environment.md) | Kleis Notebook Environment |
| [ADR-015](adr/adr-015-text-as-source-of-truth.md) | Text as Source of Truth |
| [ADR-016](adr/adr-016-operations-in-structures.md) | Operations in Structures |
| [ADR-021](adr/adr-021-algebraic-data-types.md) | Algebraic Data Types |
| [ADR-022](adr/adr-022-z3-integration-for-axiom-verification.md) | Z3 Integration |

---

## 📂 Directory Structure

```
docs/
├── NEXT_SESSION.md          # ⭐ Current priorities and context
├── QUALITY_GATES.md         # Quality standards
│
├── adr/                     # Architecture Decision Records (including ADR-038 and ADR-039)
├── grammar/                 # Grammar specs (v03-v08, EBNF, ANTLR4)
├── guides/                  # Implementation guides
├── type-system/             # Type inference documentation
├── parser-implementation/   # Parser status and compatibility
├── notation/                # Notation design documents
├── solver-abstraction/      # Z3 solver architecture
├── testing/                 # Test strategies
│
├── vision/                  # Future roadmap documents
├── theory/                  # Mathematical theory
├── mathematics/             # Research papers (TeX + PDF)
├── hont/                    # HONT/POT papers (TeX + PDF)
├── LLMs/                    # LLM integration research
│
├── proposals/               # Proposed features
├── reference/               # Reference documentation
│
├── session-2025-12-13/      # Current session (only active session)
│
└── archive/                 # Historical documents
    └── sessions/            # All past sessions (12-03 through 12-12)
```

---

## 📝 Current Session

### Session 2025-12-13 (Active)
**Focus:** Palette Kleis coverage, AST translation

**Files:**
- `PALETTE_KLEIS_COVERAGE.md` - Analysis of palette button coverage
- `AST_TRANSLATION_PROBLEM.md` - Editor AST → Kleis translation
- `SESSION_SUMMARY.md` - Session summary

**Next:** Kleis Notebook development (ADR-011)

---

## 📖 Key References

### Grammar (Current: v1.00 — converged with parser)
- [`grammar/kleis_grammar_v100.ebnf`](grammar/kleis_grammar_v100.ebnf) - Formal EBNF specification (v1.00)
- [`manual/src/appendix/grammar.md`](manual/src/appendix/grammar.md) - Annotated grammar reference with examples
- `grammar/kleis_grammar_v09*.md` - Historical versions (v0.91–v0.99)
- `grammar/archive/` - Legacy grammar versions (v03-v08)

### Type System
- [`type-system/FORMAL_SPECIFICATION.md`](type-system/FORMAL_SPECIFICATION.md) - Formal spec
- [`type-system/HINDLEY_MILNER_STATUS.md`](type-system/HINDLEY_MILNER_STATUS.md) - HM implementation

### Guides
- [`guides/PALETTE_GUIDE.md`](guides/PALETTE_GUIDE.md) - Equation Editor palette
- [`guides/TEST_GUIDE.md`](guides/TEST_GUIDE.md) - Testing guide

---

## 🔬 Research Papers

### Projected Ontology Theory (POT)
- `hont/projected_ontology_theory.pdf`
- `hont/projected_ontology_theory_naive_questions.pdf`

### Mathematics
- `mathematics/` - 15+ research papers (TeX + PDF)

### LLM Integration
- `LLMs/Tracer_Framework_Report_fixed.pdf`

---

## 📦 Archive

Past sessions and deprecated documents are in [`archive/`](archive/).

| Archived | Content |
|----------|---------|
| `archive/sessions/` | Sessions 2025-12-03 through 2025-12-12 |
| `archive/type-system-roadmaps/` | Historical type system plans |
| `archive/grammar/` | Old grammar versions |

---

**Last Updated:** December 15, 2025

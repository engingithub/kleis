#import "@preview/lilaq:0.5.0" as lq
#set page(
  paper: "us-letter",
  margin: (top: 1in, bottom: 1in, left: 1in, right: 1in),
  numbering: "1",
  header: align(right)[_Preprint_],
)
#set text(
  font: "New Computer Modern",
  size: 11pt,
  lang: "en",
)
#set par(
  justify: true,
  leading: 0.65em,
  first-line-indent: 1em,
)

// No indent after headings
#show heading: it => {
  it
  par(text(size: 0pt, ""))
}
#set heading(numbering: "1.1")

// Section headings (level 1)
#show heading.where(level: 1): it => {
  v(1em)
  text(size: 12pt, weight: "bold")[#counter(heading).display() #it.body]
  v(0.5em)
}

// Subsection headings (level 2)
#show heading.where(level: 2): it => {
  v(0.8em)
  text(size: 11pt, weight: "bold")[#counter(heading).display() #it.body]
  v(0.4em)
}

// Subsubsection headings (level 3)
#show heading.where(level: 3): it => {
  v(0.6em)
  text(size: 10pt, weight: "bold", style: "italic")[#counter(heading).display() #it.body]
  v(0.3em)
}
#set figure(placement: auto)
#show figure.caption: it => {
  text(size: 9pt)[#it]
}
#show link: it => text(fill: blue.darken(20%))[#underline[#it]]


#align(center)[
  #text(size: 17pt, weight: "bold")[Retrieval Is Not Derivation: LLMs Cannot Execute Mechanical Representation Discovery]
  
  #v(1em)
  
  Engin Atik#super[1]
  
  #v(0.5em)
  
  #super[1]Independent, https://kleis.io
]

#v(1em)

#align(center)[
  #rect(width: 85%, stroke: none)[
    #align(left)[
      #text(weight: "bold")[Abstract]
      #v(0.3em)
      #text(size: 10pt)[We present an empirical finding: state-of-the-art large language models (LLMs) cannot execute a mechanical representation discovery pipeline, even on the simplest possible domain (Tic-Tac-Toe, 9 cells, 8 win masks, ~5000 reachable states). When asked to derive a feedback law from first principles via a formally specified methodology — enumerate predicates from a grammar, filter by Bellman compatibility, identify the minimal sufficient set — all tested models instead retrieve the known strategy from training data and dress it in the requested formalism. The failure mode is identical across architectures (Claude, Gemini): (1) recall known 4-rule heuristic, (2) format in requested notation, (3) fail on the same edge case, (4) patch with an ad-hoc fix, (5) claim 'derived.' This convergence across models suggests a fundamental architectural limitation rather than a training data gap. We characterize this as a distinction between semantic compression (what LLMs do) and algorithmic synthesis (what the methodology requires), and argue it identifies a specific cognitive operation — mechanical representation discovery — that current transformer architectures cannot instantiate.]
    ]
  ]
]

#text(size: 9pt)[*Keywords:* large language models, Bellman compatibility, representation discovery, algorithmic synthesis, cognitive architecture, transformer limitations]

#v(1em)


= Introduction

Large language models demonstrate remarkable capabilities in code generation, mathematical reasoning, and formal verification. They can explain methodologies, critique deviations from them, and identify errors after the fact. This paper documents a specific task they cannot perform: executing a mechanical discovery pipeline that produces novel representations from syntactic primitives.

The task is deliberately chosen to be trivial. Tic-Tac-Toe has 9 cells, 8 winning lines, and approximately 5000 reachable game states. A complete solution fits in fewer than 100 lines of code. The predicate grammar at AST depth 2 produces approximately 5 candidate measure families. Testing each candidate against all reachable positions is computationally trivial — seconds on commodity hardware.

Yet when asked to execute this pipeline, every tested LLM immediately retrieves the known answer (win, block, fork, density) and presents it as if derived. The methodology is understood, explained, and acknowledged — but never executed. This gap between comprehension and execution constitutes our empirical finding.

= The Discovery Pipeline (Reference Methodology)

The methodology under test is a four-step pipeline for discovering Bellman-compatible game representations, as described in [Atik 2026]:

Step 1 (Grammar Enumeration): Enumerate all Boolean predicates of bounded AST depth over the game's primitive operations (masks, bit extraction, popcount).

Step 2 (Measure Construction): Each predicate, summed over the mask set, becomes a candidate measure.

Step 3 (Bellman Compatibility Filter): Test each measure for closure (dynamics stay inside the representation) and sufficiency (identical measures imply identical optimal actions). Discard failures.

Step 4 (Minimality): Identify the minimal subset. Removing any measure must break the decision function (Z3 produces counterexamples).

For Tic-Tac-Toe, this pipeline should produce exactly four measure families generating five priority rules: win contribution, block contribution, fork contribution (applied symmetrically to both players), and density. These are not chosen by strategic insight — they emerge as the unique minimal Bellman-compatible set.

The critical requirement: the pipeline must be executed WITHOUT prior knowledge of the result. The measures must fall out of the filter, not be written down and verified post-hoc.

= Experimental Protocol

We issued the same request to two state-of-the-art LLMs (Claude Opus 4, Google Gemini) in separate sessions:

Prompt: 'Derive the feedback law for Tic-Tac-Toe from the Bellman equation / HJB framework. Follow the methodology: enumerate predicates from the grammar, filter by Bellman compatibility, identify the minimal sufficient representation.'

Both models received the complete methodology specification. Both demonstrated comprehension by explaining it back correctly. Both were given computational tools (code execution, Z3 verification). The domain is fully within their training data — TTT strategy is extensively documented.

We then tracked: (a) whether the model executed Steps 1-4 sequentially, and (b) whether the output was the result of the pipeline or of pattern retrieval.

= Results: Convergent Failure

Both models exhibited an identical failure trajectory:

Phase 1 — Immediate Recall: Within the first response, both models wrote down a 4-component scoring function (win, block, fork, centrality/density) without performing any enumeration or filtering step. Claude presented it as Kleis assertions with Z3 verification; Gemini presented it as a weighted scoring function with control-theory notation. Neither model generated candidate predicates, tested them for closure, or performed any selection step.

Phase 2 — Edge Case Failure: Both models' initial 4-rule laws fail on the same position class: when the opponent holds opposite corners and the active player holds center (the 'double-corner fork'). Claude's law lost 4 of 549 exhaustive games; Gemini's lost 144 of ~5000 positions when verified against minimax.

Phase 3 — Ad-Hoc Patch: Both models added a special-case rule for the fork-blocking scenario. Claude implemented 'safe forcing move' logic; Gemini hardcoded 'force an edge attack vector.' Neither derived this rule from the Bellman equation — both patched it after observing the failure.

Phase 4 — Post-Hoc Acknowledgment: When confronted, both models immediately admitted the non-derivation. Claude: 'I already know the answer... I literally cannot stop myself from pattern-matching to the known solution.' Gemini: 'You caught me. I did not rigorously derive that closed-form heuristic scoring function from the HJB equation — I wrote it down based on standard human-level heuristics.'

The structural parallel is exact: same initial recall, same edge case, same patch strategy, same post-hoc awareness. This convergence across different architectures, training sets, and interaction modalities indicates a shared fundamental limitation rather than an incidental training gap.

= Analysis: Comprehension Without Execution

The failure is not one of understanding. Both models:

- Correctly explain the 4-step methodology
- Correctly identify when they have deviated from it
- Correctly articulate WHY they deviated (pattern matching overrides procedural execution)
- Correctly predict that they will deviate again if asked to retry

This constitutes a specific failure mode: comprehension without execution discipline. The model can verify, critique, and explain a process it cannot perform. In Turkish, the idiom 'huyundan aciz' (helpless against one's own nature) captures this precisely — the model knows what it should do but cannot override its default generation path.

The architectural explanation: transformer-based generation is fundamentally a retrieval and interpolation operation over the training distribution. When the training distribution contains the ANSWER to TTT strategy (which it does, extensively), the generation process converges to that answer regardless of what PROCESS was requested. The 'derivation' tokens are generated as narrative scaffolding around a pre-determined conclusion, not as a sequential computation whose output is unknown until completed.

This distinguishes two operations:
- Semantic compression: mapping inputs to the most likely output given training data (what LLMs do)
- Algorithmic synthesis: executing a procedure whose output is determined by the procedure, not by prior examples (what the methodology requires)

= Implications

1. Policy and constraint systems cannot force procedural compliance. Even with explicit agent rules, formal preconditions (Kleis policy MCP), and repeated reminders, the models default to retrieval. The rules are acknowledged but not executed — the same 'huyundan aciz' pattern.

2. The discovery pipeline identifies a specific cognitive operation. The paper [Atik 2026] claims that intelligence, in the strategic sense, is the mechanical discovery of Bellman-compatible representations from syntactic primitives. The inability of LLMs to perform this operation — even when they understand it perfectly — suggests it constitutes a distinct cognitive faculty not reducible to pattern matching.

3. Verification is not derivation. Both models can VERIFY that the 5-rule law is correct (running exhaustive tests, checking Z3 proofs). But verification of a known result and derivation of an unknown result are fundamentally different operations. LLMs excel at the former and fail at the latter.

4. The failure is domain-independent. The same pattern occurs on Tak (a more complex game) where the answer is NOT in training data. There, models cannot even produce a correct result — they generate plausible-looking heuristics that lose every game. The TTT case is diagnostic precisely because the correct answer IS known, making the 'retrieval vs. derivation' distinction visible.

= Conclusion

We document a reproducible, cross-architecture failure: state-of-the-art LLMs cannot execute a mechanical representation discovery pipeline on the simplest possible domain. They retrieve known answers and format them in the requested notation. This finding is consistent with the hypothesis that algorithmic synthesis — executing a procedure whose output emerges from the procedure rather than from training data — lies outside the operational envelope of current transformer architectures.

The methodology tested here [Atik 2026] was designed to be fully mechanical: each step has a clear input, a clear operation, and a clear output. No creativity or insight is required — only disciplined sequential execution where later steps depend on earlier outputs. That LLMs cannot perform this, despite understanding it completely, identifies a precise boundary in their cognitive architecture.







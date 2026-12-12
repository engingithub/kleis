#set document(title: "On Specifications, Skolemization, and the Limits of Automated Development")
#set page(margin: (x: 2.5cm, y: 2.5cm))
#set text(font: "New Computer Modern", size: 11pt)
#set par(justify: true, leading: 0.65em)
#set heading(numbering: "1.")

#align(center)[
  #text(size: 18pt, weight: "bold")[On Specifications, Skolemization, and\ the Limits of Automated Development]
  #v(0.8em)
  #text(size: 12pt)[Engin Atik]
  #v(0.3em)
  #text(size: 10pt, style: "italic")[July 2026]
]

#v(1.5em)

#text(style: "italic")[
This essay examines why natural-language specifications cannot, in principle, drive automated software development for novel domains. The argument proceeds through three stages: first, that understanding flows bidirectionally between specification and implementation; second, that specifications are existentially quantified over design decisions the reader must Skolemize; and third, that this Skolemization requires an axiom system that procedural skill files cannot encode. The essay draws on the experience of building Kleis, a formally verified knowledge production language, and on the tenets of the Comparison School (Conparian philosophy) — in particular the Axiom of Deferred Naming and the Principle of Projection Purity.
]

#v(1em)

= The Bidirectional Flow of Understanding

A common vision in automated software engineering holds that if one writes a sufficiently precise specification, an automated pipeline — orchestrated through agent skills, SDLC loops, and iterative refinement — can produce the correct product. This vision assumes that understanding flows in one direction: from specification to implementation.

In practice, understanding flows uphill too. Implementation reveals that the specification was wrong, incomplete, or optimizing for the wrong thing. Consider a concrete example from the development of a bitvector type system: reading the inference code revealed that bitvector widths were _erased_ during unification — a fact not derivable from any specification document, because the specification didn't know it was a problem until the code was read. The architectural decision record (ADR) that emerged from that session wasn't a spec handed down from outside; it was a _crystallization of understanding_ that emerged from reading code, correcting misinterpretations, and iterating until the mental model was accurate.

The ADR serves as a checkpoint — a serialized snapshot of mutual understanding — not a requirements document written by someone who hasn't touched the code. When the implementer returns to it, they aren't interpreting a foreign spec; they're re-activating a representation that was built from the same codebase.

= The Non-Linearity of Research

The SDLC loop assumes a linear workflow: specify, design, implement, test, deploy. This assumes you know where you're going before you start walking. For novel domains, you are building a map as you walk.

Consider the path taken to solve a single sub-problem — formula simplification for a game-playing controller:

+ Start with equality saturation (flat, all functions opaque) — out of memory.
+ Try layered onion-peeling (different opaque sets per pass) — theoretically sound, but unclear how to partition.
+ Literature survey on partial evaluation, BDDs, direct path enumeration — interesting but not directly applicable.
+ A flash of intuition: "bottom-up, stay on one branch" — that's the key insight.
+ Implement the deep walker — it works, but the communication layer kills it.
+ Discover the real problem is a client-side timeout — not the algorithm.
+ Shell pipe workaround — now it runs for hours without interference.

That path isn't plannable. Step 6 wasn't in any design document. Step 4 came from intuition about tree traversal, not from a requirements gathering session. The literature survey (step 3) didn't give the answer but excluded dead ends. This is how hard problems actually get solved: you wander, hit walls, backtrack, have a flash of insight in the middle of debugging something unrelated, and the whole framing shifts.

= Well-Known Domains vs. Novel Domains

The automated approach _genuinely works_ for well-known domains. An insurance claims system has well-understood entities (Policy, Claim, Adjuster), known rules (coverage limits, deductibles, regulations), established patterns (state machines, event sourcing), and existing standards. The hard part was solved decades ago by actuaries and domain experts. What remains is translation — and translation is exactly what automated agents with skills and loops are good at.

But even there, the interesting problems aren't the CRUD. They're questions like: "Our fraud detection model has a 2% false positive rate on claims from low-income zip codes — is that a fairness bug or a statistical artifact?" That's not a feature request. That's a representation question about what the model considers relevant.

The skill-loop approach automates the _solved_ part of software engineering. For domains with stable ontologies and known patterns, that's 90% of the work. For genuinely novel systems — where the ontology is being invented as you go — it's maybe 10%. The ratio depends on how much of the problem is _construction_ versus _discovery_.

= Verified Code and the Representation Problem

There is a crucial distinction between "code that works" and "verified code." The former passes tests — it does what someone _thought_ to test. The latter satisfies a property for _all_ inputs — which means you had to formalize what "correct" means before you could even ask the question.

Formalizing correctness is itself a representation problem. When we declare that bitvectors form a Boolean algebra (De Morgan, absorption, distributivity), a vector space over GF(2), and a strict total order (trichotomy, transitivity), those aren't test cases — they're the _mathematical identity_ of what a bitvector is.

The automated pipeline can generate code that satisfies tests. It cannot generate the axioms. It cannot decide that $"BitVec"(n)$ should not promote to $ZZ$ because that would violate modular arithmetic semantics. It cannot decide that width mismatches should be type errors rather than silent zero-extensions because mathematical intent matters more than convenience.

Verified code requires stating what you believe to be true and then submitting that belief to a machine that can find counterexamples. That cycle — _believe, formalize, verify, revise_ — is discovery, not construction. The solver is a collaborator in finding truth, not a compiler that translates intent to executable.

= The Comparison School and Its Computational Manifestation

The philosophical framework underlying this analysis is the Comparison School (Conparian philosophy), whose central axiom is _Conparor, Ergo Est_ — "I relate, therefore it is." This asserts that relation is the first reality, ontologically prior to substance, mind, or language. What we call an "object" is merely a persistent residue of underlying relations that achieve structural integrity.

Several tenets bear directly on automated development:

*The Axiom of Deferred Naming* (Tenet 4) warns against premature naming. Naming is a secondary, derivative act that often masks underlying structure beneath human utility. The school advocates waiting until structural integrity or persistence is observed before assigning a name to a mode or entity.

*The Principle of Projection Purity* (Tenet 8) states that no structure derived through projection should introduce purpose, optimization, or agency into the projection operator itself. The projection must remain a neutral interpretive mechanism.

*The Parmenidean Constraint* (Tenet 7) holds that what cannot be relationally coherent cannot exist. In computational terms: if Z3 returns UNSAT, the proposed structure doesn't just fail a test — it _cannot coherently exist_.

In the Kleis language — a formally verified knowledge production substrate built on these principles — these tenets manifest directly:

- `structure` definitions declare relational identity before any instance exists. The structure IS the relations.
- `axiom` declarations assert relational coherence: "I state a relation, therefore the structure exists."
- The `define` keyword enacts deferred naming: an expression receives a name only when its structural role is established.
- The AST (abstract syntax tree) functions as the modal substrate; Z3, Typst, and the game player are different _projections_ of the same underlying structure — each many-to-one and non-invertible.

= Intelligence as Representation Choice

If we mechanize everything that can be mechanized — Bellman iteration for strategy synthesis, Z3 for verification, equality saturation for simplification — what remains is _representation choice_. The irreducible residue is: finding the right encoding, the right opaque boundary, the right level at which to name things.

If intelligence has a structure, it is the structure of _that_ — the capacity to select among relationally equivalent formulations the one that makes the next step tractable. Not the computation itself (that's just projection), not consciousness (that's a subjective artifact), but the navigation of representation space.

This can be isolated by subtraction: remove everything mechanical and see what remains. And if what remains turns out to have a formal, articulable structure — then it could itself be formalized. This recursion either terminates at a fixed point (when the relator and the related achieve structural coherence) or it doesn't (infinite regress). The Comparison School predicts a fixed point.

= Specifications as Inscriptions on Marble

Ancient Egyptian scribes compressed their inscriptions: implied subjects, elided verbs, contextual disambiguation. Marble is expensive, and every glyph must earn its place. The philologist, centuries later, acts as the _Skolem witness_ — providing concrete values for the existentially quantified content that was omitted. "There exists a reading such that this inscription means X." The Skolem function IS the philologist's reconstruction, made explicit.

Natural language specifications are inscriptions on marble. They are compressed, elided, relying on the reader to Skolemize correctly — to fill in the existentially quantified design decisions that the author omitted. The people who write specs and expect an automated pipeline to produce the right product are assuming there is a _philologist_ at the other end.

But there isn't one. The pipeline doesn't have the axioms. It doesn't know _which_ representation to choose, _which_ boundary to draw, _when_ to name. It fills in the existential witnesses randomly — or worse, by statistical frequency from training data. It violates the Axiom of Deferred Naming at every step: naming before structure, choosing before understanding.

The spec-driven approach mistakes _deflation for precision_. It looks economical (like the marble) but it is actually hiding an enormous implicit Skolem function that only works if the reader shares the writer's ontological commitments.

The scribes _could_ afford to compress because the philologist community preserves the axioms across millennia. The SDLC pipeline has no such continuity — it is a new reader every time, with no shared ontology.

= The Limits of Procedural Encoding

The hope, in the automated development community, is that all ontological commitments can be captured in procedural skill files — SKILL.md documents, JSON configurations, rule systems. These capture _procedures_: "do X, then Y, check Z." They capture the transactional part of development. What they cannot capture is the _axiom system_ that decides when to apply the procedure and when to deviate.

A skill file gives you the philologist's dictionary but not their trained intuition about which reading is structurally coherent. It encodes the _what_ but not the _when_ — and the _when_ depends on seeing the whole relational picture at once.

Procedural skills work for well-known domains precisely because those domains have a _shared ontology_ that has already been Skolemized by decades of practice. Everyone agrees on what "user" means, what "session" means, what "deploy" means. The witnesses are communal.

For genuinely novel work — where the ontology is still being discovered — you cannot write it into a JSON file because you haven't finished finding it yet. The Axiom of Deferred Naming applies to the methodology itself.

= Conclusion

The argument is not that automation is useless — it is indispensable for the mechanical 90% of well-understood domains. The argument is that for novel domains, the hard part is not translation from spec to code; the hard part is _producing the spec itself_, and that production requires the bidirectional collision of intent with implementation, guided by an axiom system that procedural files cannot encode.

The formalist alternative is: make the Skolemization explicit. Don't compress and hope — formalize and verify. Let the specification and the product be the same artifact. Mark what is existentially quantified, and let the solver extract the witnesses mechanically.

This is what formally verified languages enable: the "spec" is not a natural-language document that hides its ontological commitments behind economical prose. It is a formal structure whose every commitment is visible, verifiable, and — when Z3 returns UNSAT — demonstrably incoherent.

#v(1em)
#align(center)[◊]
#v(1em)

_He searched for the structure before the name._

#v(2em)
#line(length: 100%, stroke: 0.5pt)
#v(0.5em)
#text(size: 9pt)[
*Note on terminology.* _Kleis_ is a programming language for formalized knowledge production with Z3 verification and Typst rendering. _Hont_ is the modal substrate in Conparian metaphysics from which spacetime is projected. _Skolemization_ is the logical operation of replacing existential quantifiers with witness functions. The _SDLC loop_ refers to automated software development lifecycle pipelines. _Equality saturation_ (egg) is a technique for discovering all equivalent representations of an expression simultaneously. _Bellman iteration_ computes exact strategic pre-images for game-playing controllers.
]

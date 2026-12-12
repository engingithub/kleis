#set document(title: "The Discovery Problem: When Automated Filters Meet Real Projects", author: "Engin Atik")
#set page(margin: (x: 2.5cm, y: 2.5cm))
#set text(font: "New Computer Modern", size: 11pt)
#set par(justify: true, leading: 0.8em)

#align(center)[
  #text(size: 18pt, weight: "bold")[The Discovery Problem]
  #v(4pt)
  #text(size: 14pt, fill: rgb("#555"))[When Automated Filters Meet Real Projects]
  #v(12pt)
  #text(size: 11pt)[Engin Atik]
  #v(4pt)
  #text(size: 10pt, fill: rgb("#888"))[April 26, 2026]
]

#v(20pt)

I released Kleis v1.0 today. It's a formal verification platform written in Rust with Z3, Hindley-Milner type inference, and Typst integration for publication-ready output. I've spent the past year building it and used it to write and verify a series of research papers in mathematical physics, number theory, and spectral analysis.

I tried to share it on a major tech forum. It was immediately flagged by an automated spam filter and hidden from public view.

This is a growing problem. As AI-generated projects flood submission platforms, the filters designed to catch low-effort content are also catching real work. The heuristics are simple: new account, link to your own domain, no prior engagement history. That's enough to trigger suppression.

The suggested path is to spend weeks or months building "community credibility" before you're allowed to share what you built. Comment on other people's work. Submit links to other people's sites. Prove you're a real person with real taste. Then, eventually, you might be permitted to show your own project.

There's a logic to this. Platforms are drowning in promotional noise and they need some signal. But the effect is that independent developers who build in isolation --- the ones who spend their time writing code instead of posting comments --- are the ones most likely to be filtered out.

#block(
  fill: rgb("#f8f9fa"),
  inset: 16pt,
  radius: 4pt,
  stroke: (left: 3pt + rgb("#2c3e50")),
  width: 100%,
)[
  _The irony of a formal verification platform being rejected by an unverifiable heuristic is not lost on me._
]

#v(8pt)

== What Kleis v1.0 Actually Is

Since the forum won't show you, here's what I built:

- A language with Hindley-Milner type inference and a formal EBNF grammar
- Structures and axioms that define domains --- physics, mathematics, policy, music --- with types and operations living in the language itself, not hardcoded in the compiler
- Z3-backed verification: write axioms, Kleis checks them
- Typst integration for producing publication-ready papers directly from verified source
- An LSP server, DAP debugger, Jupyter kernel, and equation editor
- MCP servers for AI-assisted policy enforcement, theory reasoning, and code review

Rust edition 2024, zero clippy warnings, 2500+ tests. The papers at #link("https://kleis.io/papers")[kleis.io/papers] were all produced and verified by Kleis. Every theorem was checked by Z3 before publication.

The philosophy is that knowledge production has a universal structure: Notation + Rules + Verification + Output. From Einstein's field equations to business rules --- same platform, same abstraction.

== The Broader Point

I'm not bitter about a spam filter. Filters exist for a reason. But there's something worth noticing: the current system optimizes for people who are good at being visible, not people who are good at building things. These are sometimes the same people. Often they're not.

The developers most likely to have something real to show are the ones least likely to have spent months cultivating a social media presence on the platform where they want to share it. They were busy building.

#v(20pt)
#line(length: 100%, stroke: 0.5pt + rgb("#ddd"))
#v(8pt)

_Kleis is at #link("https://kleis.io")[kleis.io]. The code is real. The papers are real. The theorems are verified. The filter disagreed._

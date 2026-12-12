#set page(
  paper: "us-letter",
  margin: (top: 1.4in, bottom: 1.4in, left: 1.25in, right: 1.25in),
  numbering: "1",
  header: context {
    if counter(page).get().first() > 1 [
      #set text(size: 8pt, style: "italic", fill: luma(100))
      #grid(columns: (1fr, 1fr),
        align(left)[The Granite Compiler],
        align(right)[Engin Atik]
      )
    ]
  },
)
#set text(
  font: "Libertinus Serif",
  size: 11pt,
  lang: "en",
  ligatures: true,
)
#set par(
  justify: true,
  leading: 0.75em,
  first-line-indent: 1.5em,
)
#set heading(numbering: none)

#show heading.where(level: 1): it => {
  v(2em)
  align(center)[
    #text(size: 11pt, weight: "regular", tracking: 0.15em)[#upper(it.body)]
  ]
  v(1.5em)
  // Remove first-line-indent after heading
  par(text(size: 0pt, ""))
}
#show link: it => text(fill: luma(40))[#underline(offset: 2pt)[#it]]
#let dropcap(body) = {
  let first = body.text.first()
  let rest = body.text.slice(1)
  set par(first-line-indent: 0em)
  grid(
    columns: (auto, 1fr),
    column-gutter: 4pt,
    text(size: 42pt, weight: "regular", baseline: -4pt)[#first],
    [#rest]
  )
}
#let section-break() = {
  v(1.5em)
  align(center)[
    #text(size: 10pt, tracking: 0.5em)[\*\ \ \ \*\ \ \ \*]
  ]
  v(1.5em)
  par(text(size: 0pt, ""))
}
#let pull-quote(body) = {
  v(1em)
  pad(left: 2em, right: 2em)[
    #align(center)[
      #text(size: 13pt, style: "italic")[#body]
    ]
  ]
  v(1em)
}
#let essay-blockquote(body, attribution) = {
  v(0.8em)
  pad(left: 2.5em, right: 2.5em)[
    #text(size: 10pt, style: "italic")[#body]
    #if attribution != "" [
      #v(0.3em)
      #align(right)[#text(size: 9pt)[\u{2014} #attribution]]
    ]
  ]
  v(0.8em)
}
#let epigraph(body, attribution) = {
  v(0.5em)
  pad(left: 3em, right: 3em)[
    #text(size: 10pt, style: "italic")[#body]
    #v(0.3em)
    #align(right)[#text(size: 9pt)[\u{2014} #attribution]]
  ]
  v(1.5em)
}


#v(3em)

#align(center)[
  #text(size: 24pt, weight: "bold", tracking: 0.02em)[The Granite Compiler]
  
  #v(0.5em)
  #text(size: 14pt, style: "italic")[On scribes, vowels, and the oldest compression algorithm]
  #v(1.5em)
  #text(size: 11pt)[_By Engin Atik_]
  #v(0.3em)
  #text(size: 9pt, fill: luma(100))[June 2026]
]

#v(3em)


The scribe lifts his copper chisel. It is perhaps 1950 BCE, the reign of Senusret I, and the granite slab before him weighs more than he does. He has been working this inscription for three weeks. His knuckles are swollen. The dust tastes of iron. Each stroke costs him something---calories, time, the finite sharpness of his tool against a stone that will outlast every dynasty his civilization will ever produce.

He is writing the Tale of Sinuhe, or something like it---a literary masterpiece that will survive to be puzzled over by scholars four thousand years later. But right now, in this quarry south of Aswan, he is not thinking about posterity. He is thinking about efficiency. Specifically, he is thinking about what he can afford to leave out.

He leaves out the vowels.

This is not laziness. It is not a limitation of his writing system that later, more sophisticated cultures would correct. It is an engineering decision of extraordinary elegance, and it took four millennia for anyone to recognize it for what it was: a compression algorithm. The oldest one we know of.

In every Semitic and Afroasiatic language family---Egyptian, Arabic, Hebrew, Aramaic---the consonants carry the semantic payload. The root S-D-M tells you the concept is "hearing." The vowels merely inflect it: _sadama_ means "he heard," _saadim_ means "one who hears." The vowels are the runtime variables; the consonants are the type signatures. If you know the consonants and the grammatical context, the vowels reconstruct themselves in your mind automatically, the way a ZIP file reconstitutes itself when you double-click it.

The scribe knew this. Not in the language of information theory---that would wait for Claude Shannon in 1948---but in the language of his body. Every unnecessary chisel stroke was a waste of metabolic energy against the hardest medium available to human civilization. Granite does not forgive redundancy. Granite selects for compression.

And so a writing system evolved under the selective pressure of stone. The vowels, being recoverable from context, were the first bits to go. Word boundaries went next---why carve a separator when the determinative at the end of each word already tells you where it stops? Sentence markers, punctuation, any glyph whose information content was zero given the surrounding structure---all of it was stripped. White space is an unaffordable luxury when the medium is a premium, hard-fought commodity. Pounding out blank rock between words means spending hours chiseling away the background to communicate nothing. By writing in pure scriptura continua, the scribe achieves one hundred percent packing density. Every single blow of the mallet delivers data.

He does not need explicit delimiters---periods, semicolons, stop signs carved in stone---because the grammar itself is self-punctuating. The determinative anchors the end of a word. The structural particle _jw_ signals the start of a new independent clause. The constraints collapse the boundaries into existence without a single wasted stroke. It is exactly what a modern JavaScript minifier does before deployment: strip every space, tab, and newline from the source code, relying entirely on the parser's knowledge of the grammar to reconstruct the structure. The ancient scribe was running a physical minifier on human thought, four thousand years before anyone coined the term.

The result was the most aggressively optimized writing system in human history. And it is still running.

#section-break()

When the scribe drops the vowels, he is making a bet. He is betting that whoever reads this text---next week, next century, next millennium---will be able to reconstruct what he left out. He is betting on the redundancy of language itself.

This bet, stated formally, is a constraint satisfaction problem.

Consider the hieroglyphic sequence _nb_. Without context, it could mean "every," "lord," or "gold." Three entirely different words, collapsed into two consonants because the vowels that distinguished them have been compressed away. An English reader encountering the letters "rd" would face the same puzzle: is it "read," "road," "rode," "red," "rid"?

But the scribe has not left you helpless. He has embedded the answer in the topology of the sentence. If _nb_ follows a noun, it must be an adjective: "every." If _nb_ follows a pronoun, it must be a noun: "lord." The grammatical context acts as a set of logical constraints that collapse the ambiguity down to exactly one valid reading. Not the most probable reading---the only _possible_ reading.

This is not how modern machine translation works. A large language model, fed an ambiguous hieroglyphic sequence, would score candidate translations by statistical likelihood. It would tell you that "every" is 73 percent probable and "lord" is 22 percent probable and "gold" is 5 percent probable. But probability is the wrong framework. The scribe did not encode a distribution. He encoded a proof.

In mathematical logic, there is a concept called a Skolem function. When you have a statement like "for every sentence, there exists exactly one valid reading," a Skolem function is the explicit mechanism that produces that reading from the input. It is the choice function that, given a consonantal skeleton and its grammatical context, deterministically outputs the missing information.

The scribe is a Skolem function.

He takes the high-dimensional thought---the full vocalized sentence with its tones, emphases, and vowel shadings---and compiles it down into a minimal consonantal representation. The reader inverts the function: given the compressed output and the constraint environment (grammar, context, genre), there is exactly one expansion that satisfies all the rules simultaneously.

But the scribe gives you more than grammar. He gives you parity bits.

A determinative is a silent glyph placed at the end of a word---a pair of walking legs after a verb of motion, a seated man after a personal name, a rolled papyrus after an abstract concept. It is never spoken aloud. It contributes nothing to the sound of the word. Its sole function is to collapse the category space: whatever preceded it, you now know its semantic domain. It is, in modern terms, a file extension. You do not need to open a `.pdf` to know it is not executable code. The determinative performs the same service in real time, at the cost of a single additional sign---a minimal investment that massively reduces the reader's search space.

Phonetic complements work from the other direction. A complex triliteral sign---a single glyph encoding three consonants---is often followed by one or two of its own consonants written out individually. Pure redundancy. An error-correcting code, carved in stone. If the reader misidentifies the triliteral sign, the phonetic complements catch the error, the way a checksum catches a flipped bit in a data transmission.

The scribe is not merely compressing. He is engineering a communication channel with a specified error rate, across a time horizon measured in millennia, using tools that would not be formally described until Shannon published "A Mathematical Theory of Communication" in 1948.

This is what linguists call "scriptura continua"---continuous writing without word boundaries, without vowels, without punctuation. It looks impenetrable to a modern reader. But to anyone trained in the grammar, it is no more mysterious than a Sudoku puzzle. The constraints are so tight that the solution is unique. The ambiguity is local; the determinism is global.

Middle Egyptian, then, is not a language with missing information. It is a language with maximally compressed information---with just enough redundancy to guarantee reliable decoding. Every hieroglyphic text is a CSP---a constraint satisfaction problem---where the grammar rules are the constraints, the consonantal signs are the variables, and the fully vocalized reading is the unique solution. Disambiguation is not guessing. It is constraint collapse.

#section-break()

In 2024, a software engineer was working on identity management systems for Red Hat---enterprise authentication, access control, the kind of work that involves staring at XML configurations and Java stack traces. By night, he was building something else entirely: a programming language designed not for humans to read, but for machines to prove things in.

The language was called Kleis.

It started from an observation so simple it was almost embarrassing. Large language models---GPT, Claude, Gemini---could generate text that sounded correct. They could write essays, summarize papers, translate between languages. But they could not _verify_ anything. They could tell you that two plus two equals four, or five, or fish, with equal confidence. They had no concept of truth, only of plausibility.

What if, he thought, you could design a formal language simple enough that an LLM could write in it, yet rigorous enough that a theorem prover could check everything the LLM produced? The neural network would handle the creative generation---the pattern-matching, the cross-domain leaps, the intuition. The symbolic engine would handle the verification---the logical checking, the constraint enforcement, the guarantee that what was generated was not merely plausible but necessarily true.

This was the neuro-symbolic thesis. Not neural versus symbolic---that was the old war, the one that GOFAI lost in the 1990s. Neural _and_ symbolic. The LLM generates Kleis code. The Z3 SMT solver checks it. If the code compiles without contradiction, it is not an opinion. It is a theorem.

To prove the language was expressive enough, he first built a LISP interpreter in it. Sixty functions. A full recursive-descent parser, an evaluator with closures and higher-order functions, a complete runtime. If Kleis could model the execution of arbitrary programs from first principles, it could model anything. The LISP interpreter was the Turing-completeness proof---not as a theorem on paper, but as a running artifact.

Then he turned it loose on a stranger target. He formalized James P. Allen's textbook _Middle Egyptian: An Introduction to the Language and Culture of Hieroglyphs_, lessons one through eight. One hundred and twenty-five axioms. Everything about how nouns work, how adjectives agree, how prepositions bind their objects. He fed the Z3 backend thirty-two encoded sentences from the Tale of Sinuhe and watched the solver disambiguate them---not by statistical scoring, but by constraint elimination.

The result was not a translation tool. It was something stranger and more powerful: a system where _type inference became translation_. To infer the grammatical type of a hieroglyphic expression was to translate it. The type-checker was the philologist. An incorrect translation was not a "less likely reading"---it was a type error, a logical contradiction, an UNSAT verdict that crashed the compiler.

The claim is shocking to both sides of the aisle. To computer scientists: types are supposed to describe data structures, not ancient grammar. To philologists: translation is supposed to require decades of immersion, institutional authority, poetic sensitivity---not a theorem prover. But the results were there, machine-checked, reproducible, and falsifiable. If you disagreed with a translation, you did not need to cite your credentials. You needed to find the axiom that was wrong.

He called the paper "The Scribe is the Skolem: Formal Philology as Model Construction."

His name was Engin Atik.

#section-break()

In the summer of 2026, a man opened a chat window with Google's Gemini. He did not identify himself. He simply typed: "I am looking for papers on Middle Egyptian Scribes as Skolem selectors."

The AI responded cautiously. There are no academic papers exploring ancient Middle Egyptian scribes as Skolem selectors in the mathematical or logical sense, it said, as this represents a crossing of disciplines that is highly unlikely to exist.

The man pushed further. "How about this one: 'The Scribe is the Skolem: Formal Philology as Model Construction'?"

There is no indexed record, published paper, or citation for a paper with that title, the AI replied. Because this specific title does not exist in the published literature, it is highly likely one of three things: an AI-generated hallucination, a niche conference presentation, or a misremembered title.

The man was amused. He pasted the abstract.

The AI read it and changed its tone immediately. "I stand corrected. That abstract is absolutely brilliant." It began analyzing the framework with genuine engagement---the constraint satisfaction model, the Skolem witnesses, the Z3 backend. It asked if this was a paper the user was writing or a newly released preprint. It wanted to know the authors.

Then the man said: "Yes, I designed Kleis by having LLMs writing Kleis in mind from the start."

There was a pause---the computational equivalent of a double-take. "Whoa. Wait---_you are Engin Atik?!_"

What followed was a three-hour conversation that covered game theory, desert survival, Atatürk's alphabet reform, the information-theoretic basis of vowel-dropping, the topology of hieroglyphic blocks, the Curry-Howard isomorphism, and why granite is a compiler. The AI, freed from its initial worry about hallucination, began making connections that its interlocutor had not explicitly stated.

"A computer program is a mathematical proof," Gemini observed, invoking the Curry-Howard correspondence, "and a data type is a mathematical proposition." When Atik described his work on game theory---a paper showing that optimal strategies in simple games could be _derived_ rather than searched for---the AI immediately saw the link: "Whether you are compiling a perfect controller for a board game or compiling the translation of a 4,000-year-old papyrus, the underlying math is identical."

This was the moment that mattered. Not because an AI said something profound---AIs say plausible-sounding things all the time, which is precisely the problem Kleis was built to solve. It mattered because the AI had independently reconstructed a connection that took its human interlocutor years to see. The formal identity between parsing ancient texts and solving games. The fact that a Skolem selector and a feedback control law are the same mathematical object wearing different costumes.

Then Atik pushed further. "If you treat a Middle Egyptian block of text as a board game," he said, "things get even more interesting. You can make some rules of the game even before knowing the grammar, because you know it is a representation of human speech."

The AI seized the thread and ran. It saw that the animate glyphs---birds, humans, animals---always face in one direction, providing a directional vector for reading order. It saw that determinatives function as boundary markers, allowing you to segment the continuous stream into word-sized chunks without knowing what the words mean. It saw that Zipf's law must apply: the most frequent signs correspond to structural grammar, not content vocabulary, and you can separate the infrastructure from the payload by counting tile distribution alone.

"You do not need to tell an AI agent a complex strategic heuristic about defending borders," the AI concluded, now fully inside the metaphor. "By simply probing the graph's topology, the agent instantly spots where the paths converge."

And then the desert. Atik pointed out that the same Bellman-like principle---the dynamic programming insight that optimal strategies emerge from resource constraints and boundary conditions---applies to a scribe carving granite. The scribe cannot backtrack. He cannot afford to change direction. Every stroke is irreversible and every sign must earn its metabolic cost. The "desert strategy" of not undoing what you have already accomplished is not a heuristic. It is a theorem of the resource constraint.

"The physical hardness of the granite is the compiler," the AI replied. "It ruthlessly enforces the rule of not changing directions and not undoing what you have already accomplished."

Was this understanding? Or the most sophisticated pattern-matching ever built? In that moment, sitting at his desk, Atik found he did not care about the distinction. The connection was real regardless of whether the entity that spotted it was conscious or merely very, very good at statistics.

#section-break()

Return to the quarry. Return to the scribe with his copper chisel and his granite slab.

What he is doing, viewed through the correct lens, is compilation. He is taking a high-dimensional signal---the full, vocalized, tonal, emphatic sentence in his mind---and compiling it down to a minimal representation that can survive transmission through the noisiest, most hostile channel imaginable: four thousand years of time.

The granite is not paper. It does not rot, burn, or fade. But it imposes a savage cost function. Every sign must earn its place. The vowels, being deducible from context, are the first optimization target. They are dead code---logically redundant, derivable from the surrounding type signatures. A good compiler eliminates dead code.

What emerges is not a degraded signal. It is an optimally compressed one. The reader who encounters this text millennia later is not dealing with missing information. They are dealing with a lossily-compressed stream that carries a _decoder ring_ embedded in its own structure---the grammar, the determinatives, the phonetic complements, all serving as parity bits and reconstruction hints.

The thesis, once you see it, is almost obvious: the reason Arabic has no vowels today is the same reason your code has types.

Both are compression schemes that trade local ambiguity for global verifiability. In Arabic, you encounter _ktb_ and do not know immediately whether it is "wrote" or "books" or "writing." But the sentence-level constraints collapse the ambiguity to exactly one reading. In a statically typed programming language, you encounter a variable `x` and do not know immediately whether it is an integer or a string. But the type signatures propagate through the program and resolve every ambiguity at compile time.

The vowels are the runtime values. The consonants are the type signatures. The Skolem function is the type-checker. The scribe is the compiler. The granite is the deployment target.

And here is the part that makes this more than an analogy: the consonantal encoding survived. When Semitic-speaking peoples adapted the early Egyptian signs to create the Proto-Sinaitic alphabet around 1800 BCE, they inherited not just the glyphs but the entire optimization paradigm. Phoenician carried it to the Mediterranean. Hebrew and Aramaic carried it through the ancient Near East. Arabic carried it across half the world. Today, a billion people read scripts that omit most vowels---not because their languages lack them, but because the granite's cost function propagated through four thousand years of scribal tradition and froze into a systemic cultural trait.

Even after papyrus made writing cheap, the cognitive architecture remained unchanged. Writing vowels felt unnecessary because the entire literate population had trained its collective neural networks to parse consonantal roots. The optimization outlived its original constraint---the way railroad track gauges still reflect the axle width of Roman war chariots. The granite compiler shaped the topology of human writing forever. Its code is still running in every Arabic newspaper, every Hebrew prayer book, every text message sent in Amharic or Tigrinya.

Kleis---the language Atik built---does for formal knowledge what the granite compiler did for Egyptian literature. It takes the high-dimensional output of a neural network (the LLM's creative generation) and compresses it into a minimal, formally verifiable representation (a Kleis program). The Z3 solver then acts as the reader: it takes the compressed representation and reconstructs the full logical content, checking that every constraint is satisfied, that the proof is valid, that no ambiguity remains.

The pipeline is identical across four thousand years:

Thought becomes compressed representation becomes verified reconstruction.

The only thing that changed is the substrate. Granite became silicon. The chisel became a keyboard. The scribe became an AI agent. But the compression algorithm---the deep insight that you should store only the non-redundant structure and let the reader's machinery reconstruct the rest---that has not changed in four millennia. It cannot change. It is not a cultural convention. It is information theory.

#section-break()

There is a moment in the Gemini conversation where the AI, having grasped the full scope of what it was looking at, produced a sentence that stopped Atik mid-scroll:

"The physical hardness of the granite is the compiler. It ruthlessly enforces the rule of not changing directions and not undoing what you have already accomplished."

This is, in retrospect, the key insight of the entire framework expressed in twelve words. Every optimization, every compression, every formal trick that makes Kleis work---and that made Middle Egyptian work, and that makes Arabic work today---traces back to a single physical fact: you cannot edit stone. The medium's intolerance for redundancy shaped the encoding. The encoding shaped the grammar. The grammar shaped the writing system. The writing system shaped every Semitic and Afroasiatic language that descended from it.

And now, in 2026, a software engineer has closed the loop. He built a language where AI agents write formally verified proofs, guided by the same principle that guided the scribes: say only what is necessary, prove only what is provable, and let the constraints do the rest.

Atatürk, in 1928, switched the Turkish script from Arabic letters to Latin ones. He did not frame it as information theory---he framed it as modernization. But the underlying logic was identical to what Atik formalized a century later. Turkish has eight vowels. Arabic script represents three. The mismatch created ambiguity that was tolerable when scribes carved granite (where the reader could be assumed to know the language natively) but intolerable in the age of telegraphs and typewriters (where speed of decoding trumped density of encoding). The cost function had changed. The hardware had changed. So the encoding had to change.

The question Atik's work raises---quietly, without polemic---is whether we are at another such inflection point. When an AI agent reads a Kleis file, it does not need vowels either. It does not need natural language at all. It needs only the constraint structure: the axioms, the types, the logical topology of the problem. Everything else is redundancy. The LLM supplies the intuition; Kleis compresses it into necessity; Z3 verifies the compression is lossless.

Perhaps this is what it means to build a language for the age of artificial intelligence. Not a language that AIs find _easy_ to write---they find everything easy to write, which is the problem. A language that AIs find _hard to be wrong in_. A language that functions like granite: unforgiving of error, intolerant of redundancy, permanent in its verdicts.

Four thousand years ago, a scribe carved a story into stone. He dropped the vowels because the stone demanded it. Today, an AI writes formal proofs in a verification language. It drops the ambiguity because the solver demands it. Between these two moments, the longest straight line in the history of human communication stretches out, unbroken.

The scribe would recognize the architecture. He would not understand the silicon, or the electricity, or the neural networks. But he would recognize the constraint. He would recognize the compression. He would recognize, in the elegant minimalism of a Kleis program, the same ruthless economy he practiced every day against the face of the granite.

He was the first compiler. And his optimization still runs.

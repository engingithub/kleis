#!/usr/bin/env python3
"""
Collect like terms in Kleis AST output containing fiber_prod expressions.

Parses the S-expression-like AST from kleis test output, extracts all terms
as (scalar_coefficient, fiber_word) pairs, groups by fiber_word, sums
coefficients, and prints the collected result.

Usage:
    python3 scripts/collect_fiber_terms.py theories/pi2_mixing_output_20260906.txt "O_(01) CC"
"""

import re
import sys
from collections import defaultdict


def find_labeled_value(text: str, label: str) -> str:
    """Extract the AST line following a labeled output."""
    idx = text.find(f'"{label}')
    if idx < 0:
        raise ValueError(f"Label '{label}' not found in output")
    rest = text[idx:]
    lines = rest.split("\n")
    if len(lines) < 2:
        raise ValueError(f"No value line after label '{label}'")
    return lines[1].strip()


def tokenize(s: str):
    """Simple tokenizer for Kleis AST output."""
    tokens = []
    i = 0
    while i < len(s):
        if s[i] in "(),":
            tokens.append(s[i])
            i += 1
        elif s[i] == '"':
            j = i + 1
            while j < len(s) and s[j] != '"':
                j += 1
            tokens.append(s[i : j + 1])
            i = j + 1
        elif s[i].isspace():
            i += 1
        else:
            j = i
            while j < len(s) and s[j] not in "(), \t\n\"":
                j += 1
            tokens.append(s[i:j])
            i = j
    return tokens


def parse(tokens, pos=0):
    """Parse tokenized Kleis AST into nested Python structure."""
    tok = tokens[pos]

    if tok == "ENumber":
        assert tokens[pos + 1] == "("
        val = float(tokens[pos + 2])
        assert tokens[pos + 3] == ")"
        return ("ENumber", val), pos + 4

    if tok == "EVariable":
        assert tokens[pos + 1] == "("
        name = tokens[pos + 2].strip('"')
        assert tokens[pos + 3] == ")"
        return ("EVariable", name), pos + 4

    if tok == "EOperation":
        assert tokens[pos + 1] == "("
        op_name = tokens[pos + 2].strip('"')
        assert tokens[pos + 3] == ","
        # Parse the Cons list
        args, pos = parse_list(tokens, pos + 4)
        assert tokens[pos] == ")"
        return ("EOperation", op_name, args), pos + 1

    if tok == "Cons":
        assert tokens[pos + 1] == "("
        head, pos = parse(tokens, pos + 2)
        assert tokens[pos] == ","
        tail, pos = parse_list_tail(tokens, pos + 1)
        assert tokens[pos] == ")"
        return ("Cons", head, tail), pos + 1

    if tok == "Nil":
        return ("Nil",), pos + 1

    raise ValueError(f"Unexpected token at pos {pos}: {tok}")


def parse_list(tokens, pos):
    """Parse a Cons/Nil list."""
    if tokens[pos] == "Nil":
        return [], pos + 1
    if tokens[pos] == "Cons":
        assert tokens[pos + 1] == "("
        head, pos = parse(tokens, pos + 2)
        assert tokens[pos] == ","
        pos += 1
        tail_items, pos = parse_list(tokens, pos)
        assert tokens[pos] == ")"
        return [head] + tail_items, pos + 1
    raise ValueError(f"Expected Cons or Nil at pos {pos}, got {tokens[pos]}")


def parse_list_tail(tokens, pos):
    """Parse the tail of a Cons list (after the comma)."""
    return parse_list(tokens, pos)


def extract_terms(node, coeff=1.0):
    """
    Walk AST, extract all terms as (coefficient, word_key) pairs.
    
    word_key is a string representation of the non-scalar part.
    For fiber_prod terms: "fp(C_02,C_12)"
    For DDC variables: "DDC_1202"
    For plain numbers: "1"
    """
    if node[0] == "ENumber":
        return [(coeff * node[1], "1")]

    if node[0] == "EVariable":
        return [(coeff, node[1])]

    if node[0] == "EOperation":
        op = node[1]
        args = node[2]

        if op == "plus" and len(args) == 2:
            left = extract_terms(args[0], coeff)
            right = extract_terms(args[1], coeff)
            return left + right

        if op == "times" and len(args) == 2:
            # Check if one arg is a number
            if args[0][0] == "ENumber":
                return extract_terms(args[1], coeff * args[0][1])
            if args[1][0] == "ENumber":
                return extract_terms(args[0], coeff * args[1][1])
            # Both non-numeric: treat as opaque
            key = ast_to_key(node)
            return [(coeff, key)]

        if op == "negate" and len(args) == 1:
            return extract_terms(args[0], -coeff)

        if op == "fiber_prod" and len(args) == 2:
            key = f"fp({ast_to_key(args[0])},{ast_to_key(args[1])})"
            return [(coeff, key)]

        # Opaque operation
        key = ast_to_key(node)
        return [(coeff, key)]

    return [(coeff, str(node))]


def ast_to_key(node):
    """Convert AST node to a canonical string key."""
    if node[0] == "ENumber":
        v = node[1]
        if v == int(v):
            return str(int(v))
        return str(v)
    if node[0] == "EVariable":
        return node[1]
    if node[0] == "EOperation":
        op = node[1]
        args = node[2]
        arg_strs = [ast_to_key(a) for a in args]
        return f'{op}({",".join(arg_strs)})'
    return str(node)


def collect_terms(terms):
    """Group terms by word key and sum coefficients."""
    collected = defaultdict(float)
    for coeff, key in terms:
        collected[key] += coeff
    # Remove zero-coefficient terms
    return {k: v for k, v in collected.items() if abs(v) > 1e-12}


def main():
    if len(sys.argv) < 3:
        print("Usage: python3 collect_fiber_terms.py <output_file> <label>")
        print('Example: python3 collect_fiber_terms.py theories/pi2_mixing_output_20260906.txt "O_(01) CC"')
        sys.exit(1)

    filename = sys.argv[1]
    label = sys.argv[2]

    with open(filename) as f:
        text = f.read()

    ast_str = find_labeled_value(text, label)

    if ast_str in ("ENumber(0)", "ENumber(0.0)"):
        print(f"{label}: ZERO")
        return

    tokens = tokenize(ast_str)
    tree, _ = parse(tokens)
    terms = extract_terms(tree)
    collected = collect_terms(terms)

    print(f"=== {label} ===")
    print(f"Raw term count: {len(terms)}")
    print(f"Collected term count: {len(collected)}")
    print()

    # Separate by type
    fp_terms = {k: v for k, v in collected.items() if k.startswith("fp(")}
    ddc_terms = {k: v for k, v in collected.items() if k.startswith("DDC_")}
    other_terms = {k: v for k, v in collected.items()
                   if not k.startswith("fp(") and not k.startswith("DDC_")}

    if fp_terms:
        print(f"Fiber-product terms ({len(fp_terms)}):")
        for k in sorted(fp_terms.keys()):
            v = fp_terms[k]
            if v == int(v):
                v = int(v)
            print(f"  {v:+10.6f}  {k}" if isinstance(v, float) else f"  {v:+10d}  {k}")
        # Check commutator/anticommutator structure
        words = {}
        for k, v in fp_terms.items():
            m = re.match(r"fp\((\w+),(\w+)\)", k)
            if m:
                a, b = m.group(1), m.group(2)
                pair = tuple(sorted([a, b]))
                if pair not in words:
                    words[pair] = {}
                words[pair][(a, b)] = v
        print()
        print("Commutator/anticommutator analysis:")
        for pair, orientations in sorted(words.items()):
            vals = list(orientations.values())
            keys = list(orientations.keys())
            if len(vals) == 2:
                s = vals[0] + vals[1]
                d = vals[0] - vals[1]
                print(f"  {pair}: {keys[0]}={vals[0]:+.6f}, {keys[1]}={vals[1]:+.6f}")
                print(f"    anticommutator coeff = {s:+.6f}")
                print(f"    commutator coeff     = {d:+.6f}")
            elif len(vals) == 1:
                print(f"  {pair}: {keys[0]}={vals[0]:+.6f} (single orientation)")
        print()

    if ddc_terms:
        print(f"DDC terms ({len(ddc_terms)}):")
        for k in sorted(ddc_terms.keys()):
            v = ddc_terms[k]
            print(f"  {v:+.6f}  {k}")
        print()

    if other_terms:
        print(f"Other terms ({len(other_terms)}):")
        for k, v in sorted(other_terms.items()):
            print(f"  {v:+.6f}  {k}")
        print()

    # Summary
    total_coeff = sum(abs(v) for v in collected.values())
    print(f"Total |coeff| = {total_coeff:.6f}")
    if total_coeff < 1e-10:
        print("*** EXPRESSION VANISHES after collection ***")
    else:
        print("*** Expression is NON-ZERO after collection ***")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Format egg simplify output into Kleis define statements.

Reads a simplify output file (from theory MCP), extracts:
- The Skolem witnesses
- The expression body
Wraps the body with existential quantifiers for each witness and outputs
a Kleis define statement.

Usage: python3 format_simplified.py <output_file> <define_name>
"""
import sys
import re

def process_output(filepath, define_name):
    with open(filepath, 'r') as f:
        lines = f.readlines()

    # Extract Skolem witnesses
    witnesses = []
    body_start = None
    in_witnesses = False
    for i, line in enumerate(lines):
        if line.strip() == "Skolem witnesses:":
            in_witnesses = True
            continue
        if in_witnesses:
            if line.strip() == "":
                body_start = i + 1
                break
            # Parse "  var_name → sk_name"
            m = re.match(r'\s+\S+\s+→\s+(\S+)', line)
            if m:
                witnesses.append(m.group(1))

    if body_start is None:
        # No Skolem witnesses - body starts after first blank line
        for i, line in enumerate(lines):
            if i > 0 and line.strip() == "":
                body_start = i + 1
                break
        if body_start is None:
            body_start = 1

    # Extract body (everything from body_start onward)
    body = ''.join(lines[body_start:]).rstrip()

    # Build the define with existential wrappers
    existentials = ''.join(f'∃({w} : ℤ). ' for w in witnesses)
    print(f'define {define_name} = {existentials}{body}')

if __name__ == '__main__':
    if len(sys.argv) != 3:
        print(f"Usage: {sys.argv[0]} <output_file> <define_name>", file=sys.stderr)
        sys.exit(1)
    process_output(sys.argv[1], sys.argv[2])

#!/bin/bash
# Test simplify_deep with small ASTs to verify cache behavior and memory usage
# before running on the full K2 formula.

set -e

KLEIS="${HOME}/bin/kleis"
SEMANTICS="examples/games/tak4_full_semantics_bv_v3.kleis"
OPAQUE='["depth_bv","stack_bv","surface_bv","reserve_bv","ply_count_bv","to_move_bv"]'

echo "=== Test 1: Trivial expression (no expansion needed) ==="
echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}' | $KLEIS theory-mcp 2>/dev/null | head -1 > /dev/null
# Use a pipe-based approach
(
  echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}'
  echo '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"load_theory","arguments":{"imports":["'"$SEMANTICS"'"]}}}'
  sleep 1
  echo '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"simplify_deep","arguments":{"expression":"bvadd(bvconst(3, 5), bvconst(4, 5))","opaque":'"$OPAQUE"'}}}'
  sleep 2
) | $KLEIS theory-mcp 2>&1 | while IFS= read -r line; do
  if echo "$line" | grep -q '"id":3'; then
    echo "Result: $(echo "$line" | python3 -c "import sys,json; r=json.load(sys.stdin); print(r.get('result',{}).get('final_nodes','?'), 'nodes,', r.get('result',{}).get('cache_hits','?'), 'cache hits')" 2>/dev/null || echo "$line" | head -c 200)"
    break
  fi
done
echo ""

echo "=== Test 2: Single function expansion (neighbor_bv) ==="
(
  echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}'
  echo '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"load_theory","arguments":{"imports":["'"$SEMANTICS"'"]}}}'
  sleep 1
  echo '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"simplify_deep","arguments":{"expression":"neighbor_bv(bvconst(5, 5), bvconst(0, 5))","opaque":'"$OPAQUE"'}}}'
  sleep 5
) | $KLEIS theory-mcp 2>&1 | while IFS= read -r line; do
  if echo "$line" | grep -q '"id":3'; then
    echo "Result: $(echo "$line" | python3 -c "import sys,json; r=json.load(sys.stdin); print(r.get('result',{}).get('final_nodes','?'), 'nodes,', r.get('result',{}).get('egg_calls','?'), 'egg calls,', r.get('result',{}).get('cache_hits','?'), 'cache hits,', r.get('result',{}).get('expansions','?'), 'expansions')" 2>/dev/null || echo "$line" | head -c 200)"
    break
  fi
done
echo ""

echo "=== Test 3: Medium expression (owner_bv) ==="
(
  echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}'
  echo '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"load_theory","arguments":{"imports":["'"$SEMANTICS"'"]}}}'
  sleep 1
  echo '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"simplify_deep","arguments":{"expression":"owner_bv(bvconst(0, 5), depth_bv, stack_bv, surface_bv)","opaque":'"$OPAQUE"'}}}'
  sleep 10
) | $KLEIS theory-mcp 2>&1 | while IFS= read -r line; do
  if echo "$line" | grep -q '"id":3'; then
    echo "Result: $(echo "$line" | python3 -c "import sys,json; r=json.load(sys.stdin); print(r.get('result',{}).get('initial_nodes','?'), '->', r.get('result',{}).get('final_nodes','?'), 'nodes,', r.get('result',{}).get('egg_calls','?'), 'egg calls,', r.get('result',{}).get('cache_hits','?'), 'cache hits,', r.get('result',{}).get('expansions','?'), 'expansions,', 'depth', r.get('result',{}).get('max_depth','?'))" 2>/dev/null || echo "$line" | head -c 300)"
    break
  fi
done
echo ""

echo "=== Test 4: Cache deduplication test (same function called twice) ==="
(
  echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}'
  echo '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"load_theory","arguments":{"imports":["'"$SEMANTICS"'"]}}}'
  sleep 1
  echo '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"simplify_deep","arguments":{"expression":"logical_and(owner_bv(bvconst(0, 5), depth_bv, stack_bv, surface_bv), owner_bv(bvconst(0, 5), depth_bv, stack_bv, surface_bv))","opaque":'"$OPAQUE"'}}}'
  sleep 10
) | $KLEIS theory-mcp 2>&1 | while IFS= read -r line; do
  if echo "$line" | grep -q '"id":3'; then
    echo "Result: $(echo "$line" | python3 -c "import sys,json; r=json.load(sys.stdin); print(r.get('result',{}).get('initial_nodes','?'), '->', r.get('result',{}).get('final_nodes','?'), 'nodes,', r.get('result',{}).get('egg_calls','?'), 'egg calls,', r.get('result',{}).get('cache_hits','?'), 'cache hits (expect >0),', r.get('result',{}).get('expansions','?'), 'expansions')" 2>/dev/null || echo "$line" | head -c 300)"
    break
  fi
done
echo ""

echo "=== All tests complete ==="

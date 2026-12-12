#!/usr/bin/env python3
"""
Exhaustive TTT Verification: Kleis-Evaluated Feedback Law vs Perfect Minimax

Plays all reachable game continuations where the Kleis feedback law (executed
by the Kleis interpreter) faces a perfect minimax opponent. Verifies that the
law NEVER loses from any reachable position.

The feedback law is in ttt_feedback.kleis and called via:
    kleis eval -f ttt_feedback.kleis "compute_move(bx, bo)"
"""
import subprocess
import sys
import os

WIN_MASKS = [7, 56, 448, 73, 146, 292, 273, 84]
KLEIS_BIN = os.environ.get("KLEIS_BIN", os.path.expanduser("~/bin/kleis"))
KLEIS_FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                          "..", "ttt_feedback.kleis")


def kleis_compute_move(my_board, their_board):
    """Call Kleis to compute the optimal move. Returns cell index 0..8."""
    expr = f"compute_move({my_board}, {their_board})"
    result = subprocess.run(
        [KLEIS_BIN, "eval", "-f", KLEIS_FILE, expr],
        capture_output=True, text=True,
        cwd=os.path.dirname(KLEIS_FILE),
    )
    if result.returncode != 0:
        print(f"  [ERROR] kleis eval failed: {result.stderr.strip()}", file=sys.stderr)
        return -1
    try:
        return int(float(result.stdout.strip()))
    except ValueError:
        print(f"  [ERROR] non-integer: '{result.stdout.strip()}'", file=sys.stderr)
        return -1


def check_winner(bx, bo):
    for mask in WIN_MASKS:
        if (mask & bx) == mask:
            return 1
        if (mask & bo) == mask:
            return -1
    return 0


def board_full(bx, bo):
    return bin((bx | bo) & 0x1FF).count('1') == 9


def minimax(bx, bo, is_x_turn, memo={}):
    """Perfect minimax. Returns best score for the current player."""
    key = (bx, bo, is_x_turn)
    if key in memo:
        return memo[key]

    w = check_winner(bx, bo)
    if w == 1:
        score = 1 if is_x_turn else -1
        memo[key] = score
        return score
    if w == -1:
        score = -1 if is_x_turn else 1
        memo[key] = score
        return score
    if board_full(bx, bo):
        memo[key] = 0
        return 0

    best = -2
    for i in range(9):
        if (bx | bo) & (1 << i) == 0:
            if is_x_turn:
                score = -minimax(bx | (1 << i), bo, False, memo)
            else:
                score = -minimax(bx, bo | (1 << i), True, memo)
            if score > best:
                best = score
    memo[key] = best
    return best


def minimax_move(bx, bo, is_x_turn):
    """Return the best move for the current player (minimax)."""
    best_score = -2
    best_cell = -1
    for i in range(9):
        if (bx | bo) & (1 << i) == 0:
            if is_x_turn:
                score = -minimax(bx | (1 << i), bo, False)
            else:
                score = -minimax(bx, bo | (1 << i), True)
            if score > best_score:
                best_score = score
                best_cell = i
    return best_cell


def play_all_games(kleis_is_x):
    """
    Exhaustively play all reachable games from Kleis's perspective.
    Kleis always uses the feedback law. The opponent tries ALL legal moves
    (not just minimax-optimal ones) to stress-test the law.

    Returns (wins, draws, losses, total_games, failing_positions).
    """
    wins = 0
    draws = 0
    losses = 0
    total = 0
    failing = []

    def play(bx, bo, is_x_turn, move_history):
        nonlocal wins, draws, losses, total, failing

        w = check_winner(bx, bo)
        if w != 0:
            total += 1
            result = w if kleis_is_x else -w
            if result > 0:
                wins += 1
            else:
                losses += 1
                failing.append((move_history[:], bx, bo))
            return
        if board_full(bx, bo):
            total += 1
            draws += 1
            return

        kleis_turn = (is_x_turn and kleis_is_x) or (not is_x_turn and not kleis_is_x)

        if kleis_turn:
            if kleis_is_x:
                cell = kleis_compute_move(bx, bo)
            else:
                cell = kleis_compute_move(bo, bx)

            if cell < 0:
                total += 1
                losses += 1
                failing.append((move_history[:], bx, bo))
                return

            move_history.append(cell)
            if is_x_turn:
                play(bx | (1 << cell), bo, False, move_history)
            else:
                play(bx, bo | (1 << cell), True, move_history)
            move_history.pop()
        else:
            for i in range(9):
                if (bx | bo) & (1 << i) == 0:
                    move_history.append(i)
                    if is_x_turn:
                        play(bx | (1 << i), bo, False, move_history)
                    else:
                        play(bx, bo | (1 << i), True, move_history)
                    move_history.pop()

    play(0, 0, True, [])
    return wins, draws, losses, total, failing


def main():
    print("=" * 60)
    print("  EXHAUSTIVE: KLEIS-EVALUATED FEEDBACK LAW vs ALL OPPONENTS")
    print("=" * 60)
    print()
    print(f"  Kleis file: {os.path.abspath(KLEIS_FILE)}")
    print(f"  Kleis bin:  {KLEIS_BIN}")
    print("  Method: kleis eval (no Python reimplementation)")
    print()

    # Kleis as X
    print("  Testing Kleis as X (first mover)...")
    wx, dx, lx, tx, fx = play_all_games(kleis_is_x=True)
    print(f"    Results: {wx}W / {dx}D / {lx}L (out of {tx} games)")
    if fx:
        print(f"    FAILURES: {len(fx)} games lost!")
        for hist, bx, bo in fx[:5]:
            print(f"      moves={hist} bx={bin(bx)} bo={bin(bo)}")

    # Kleis as O
    print("  Testing Kleis as O (second mover)...")
    wo, do_, lo, to_, fo = play_all_games(kleis_is_x=False)
    print(f"    Results: {wo}W / {do_}D / {lo}L (out of {to_} games)")
    if fo:
        print(f"    FAILURES: {len(fo)} games lost!")
        for hist, bx, bo in fo[:5]:
            print(f"      moves={hist} bx={bin(bx)} bo={bin(bo)}")

    print()
    print("-" * 60)
    total_losses = lx + lo
    total_games = tx + to_
    print(f"  TOTAL: {wx+wo}W / {dx+do_}D / {total_losses}L  ({total_games} games)")
    print()
    if total_losses == 0:
        print("  VERIFIED: Kleis-evaluated feedback law never loses against")
        print("  ANY legal opponent sequence. The Bellman-derived strategy is")
        print("  correct — executed natively by the Kleis interpreter.")
    else:
        print(f"  FAILED: {total_losses} losses found.")
    print("-" * 60)


if __name__ == "__main__":
    main()

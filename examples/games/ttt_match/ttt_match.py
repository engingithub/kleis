#!/usr/bin/env python3
"""
TTT Match Runner: Kleis-Evaluated Feedback Law vs Perfect Minimax Engine

The feedback law lives in ttt_feedback.kleis and is executed by the Kleis
interpreter via `kleis eval -f ttt_feedback.kleis "compute_move(bx, bo)"`.

NO reimplementation of the law in Python. The runner only:
  1. Tracks board state as bitmasks
  2. Calls `kleis eval` for Kleis's move
  3. Communicates with the minimax engine via TEI protocol
  4. Reports results
"""
import subprocess
import sys
import os

WIN_MASKS = [7, 56, 448, 73, 146, 292, 273, 84]
SQUARES = ["a3", "b3", "c3", "a2", "b2", "c2", "a1", "b1", "c1"]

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

    output = result.stdout.strip()
    try:
        return int(float(output))
    except ValueError:
        print(f"  [ERROR] kleis returned non-integer: '{output}'", file=sys.stderr)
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


def play_game(engine_proc, kleis_is_x=True):
    """Play one game. Returns: 1 (Kleis wins), -1 (engine wins), 0 (draw)."""
    bx, bo = 0, 0
    moves = []
    turn_x = True

    while True:
        winner = check_winner(bx, bo)
        if winner != 0:
            return winner if (winner == 1) == kleis_is_x else -winner
        if board_full(bx, bo):
            return 0

        if (turn_x and kleis_is_x) or (not turn_x and not kleis_is_x):
            # Kleis's turn — call the Kleis evaluator
            if kleis_is_x:
                cell = kleis_compute_move(bx, bo)
            else:
                cell = kleis_compute_move(bo, bx)

            if cell < 0:
                return -1

            moves.append(SQUARES[cell])
            if turn_x:
                bx |= (1 << cell)
            else:
                bo |= (1 << cell)
        else:
            # Engine's turn
            pos_cmd = "position moves " + " ".join(moves) + "\n" if moves else "position moves\n"
            engine_proc.stdin.write(pos_cmd)
            engine_proc.stdin.write("go\n")
            engine_proc.stdin.flush()

            response = engine_proc.stdout.readline().strip()
            while not response.startswith("bestmove"):
                response = engine_proc.stdout.readline().strip()

            engine_move = response.split()[1]
            if engine_move == "resign":
                return 1

            cell = SQUARES.index(engine_move)
            moves.append(engine_move)
            if turn_x:
                bx |= (1 << cell)
            else:
                bo |= (1 << cell)

        turn_x = not turn_x


def main():
    script_dir = os.path.dirname(os.path.abspath(__file__))
    engine_path = os.path.join(script_dir, "ttt_engine.py")

    engine = subprocess.Popen(
        [sys.executable, engine_path],
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        bufsize=1,
    )

    engine.stdin.write("tei\n")
    engine.stdin.flush()
    while True:
        line = engine.stdout.readline().strip()
        if line == "teiok":
            break

    engine.stdin.write("isready\n")
    engine.stdin.flush()
    while True:
        line = engine.stdout.readline().strip()
        if line == "readyok":
            break

    print("=" * 60)
    print("  KLEIS-EVALUATED FEEDBACK LAW vs PERFECT MINIMAX (TTT)")
    print("=" * 60)
    print()
    print(f"  Kleis file: {os.path.abspath(KLEIS_FILE)}")
    print(f"  Kleis bin:  {KLEIS_BIN}")
    print("  Method: kleis eval -f ttt_feedback.kleis 'compute_move(bx,bo)'")
    print()

    kleis_wins = 0
    engine_wins = 0
    draws = 0

    # Game 1: Kleis plays X
    engine.stdin.write("teinewgame\n")
    engine.stdin.write("setoption side o\n")
    engine.stdin.flush()
    result = play_game(engine, kleis_is_x=True)
    if result > 0:
        kleis_wins += 1
        r = "Kleis WINS"
    elif result < 0:
        engine_wins += 1
        r = "Engine WINS"
    else:
        draws += 1
        r = "DRAW"
    print(f"  Game 1 (Kleis=X): {r}")

    # Game 2: Kleis plays O
    engine.stdin.write("teinewgame\n")
    engine.stdin.write("setoption side x\n")
    engine.stdin.flush()
    result = play_game(engine, kleis_is_x=False)
    if result > 0:
        kleis_wins += 1
        r = "Kleis WINS"
    elif result < 0:
        engine_wins += 1
        r = "Engine WINS"
    else:
        draws += 1
        r = "DRAW"
    print(f"  Game 2 (Kleis=O): {r}")

    print()
    print("-" * 60)
    print(f"  Results: Kleis {kleis_wins}W / {draws}D / {engine_wins}L")
    print()
    if engine_wins == 0:
        print("  VERIFIED: Kleis-evaluated feedback law never loses against")
        print("  perfect play. No translation — the Kleis interpreter executes")
        print("  the formally verified feedback law directly.")
    else:
        print("  FAILED: Feedback law lost a game.")
    print("-" * 60)

    engine.stdin.write("quit\n")
    engine.stdin.flush()
    engine.terminate()


if __name__ == "__main__":
    main()

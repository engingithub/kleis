//! Kleis-native Tak player: minimal Rust bridge to Tiltak.
//!
//! The strategy lives entirely in Kleis (tak5_knowledge.kleis).
//! This bridge encodes board state, calls `kleis eval`, and converts
//! the returned action into a legal Tiltak move.
//!
//! Action format from Kleis: [action_type, param1, param2, param3]
//!   Placement: [0, cell, 0, 0]
//!   Movement:  [1, source, direction, distance]
//!     direction: 0=North(+1), 1=South(-1), 2=West(-5), 3=East(+5)

use board_game_traits::{Color, GameResult, Position as PositionTrait};
use pgn_traits::PgnPosition;
use tiltak::position::{ExpMove, Move, Piece, Position, Role, Square, Direction};
use tiltak::search;

use std::process::Command;

const KLEIS_FILE: &str = "tak5_knowledge.kleis";
const KLEIS_BIN: &str = "/Users/eatik_1/bin/kleis";

// ==========================================================================
// STATE ENCODING: Position → (surface, heights) for Kleis
// ==========================================================================

fn encode_surface(pos: &Position<5>) -> [i8; 25] {
    let mut surface = [0i8; 25];
    for cell in 0..25 {
        let sq = Square::<5>::from_u8(cell as u8);
        surface[cell] = match pos.top_stones()[sq] {
            None => 0,
            Some(Piece::WhiteFlat) => 1,
            Some(Piece::WhiteWall) => 2,
            Some(Piece::WhiteCap) => 3,
            Some(Piece::BlackFlat) => -1,
            Some(Piece::BlackWall) => -2,
            Some(Piece::BlackCap) => -3,
        };
    }
    surface
}

fn encode_heights(pos: &Position<5>) -> [u8; 25] {
    let mut heights = [0u8; 25];
    let sh = pos.stack_heights();
    for cell in 0..25 {
        let sq = Square::<5>::from_u8(cell as u8);
        heights[cell] = sh[sq];
    }
    heights
}

fn to_kleis_list_i8(arr: &[i8; 25]) -> String {
    let elems: Vec<String> = arr.iter().map(|&v| v.to_string()).collect();
    format!("[{}]", elems.join(","))
}

fn to_kleis_list_u8(arr: &[u8; 25]) -> String {
    let elems: Vec<String> = arr.iter().map(|&v| v.to_string()).collect();
    format!("[{}]", elems.join(","))
}

// ==========================================================================
// KLEIS INVOCATION
// ==========================================================================

struct KleisAction {
    action_type: u8,  // 0 = placement, 1 = movement
    param1: usize,    // cell (placement) or source (movement)
    param2: usize,    // 0 (placement) or direction (movement)
    param3: usize,    // 0 (placement) or distance (movement)
}

fn kleis_compute_move(pos: &Position<5>, color: i8, half_moves: u32) -> Option<KleisAction> {
    use std::sync::atomic::{AtomicBool, Ordering};
    static FIRST_CALL: AtomicBool = AtomicBool::new(true);

    let surface = encode_surface(pos);
    let heights = encode_heights(pos);

    let expr = format!(
        "compute_move({}, {}, {}, {})",
        to_kleis_list_i8(&surface),
        to_kleis_list_u8(&heights),
        color,
        half_moves
    );

    let kleis_dir = std::env::var("KLEIS_DIR")
        .unwrap_or_else(|_| {
            let manifest = env!("CARGO_MANIFEST_DIR");
            format!("{}/..", manifest)
        });

    if FIRST_CALL.swap(false, Ordering::Relaxed) {
        eprintln!("[debug] kleis_dir={}", kleis_dir);
        eprintln!("[debug] expr_len={}", expr.len());
    }

    let output = Command::new(KLEIS_BIN)
        .arg("eval")
        .arg("-f")
        .arg(KLEIS_FILE)
        .arg(&expr)
        .current_dir(&kleis_dir)
        .output()
        .expect("Failed to invoke kleis binary");

    let stdout = String::from_utf8_lossy(&output.stdout);
    let stderr = String::from_utf8_lossy(&output.stderr);

    if !output.status.success() {
        eprintln!("kleis eval failed (exit {}): stdout='{}' stderr='{}'",
            output.status.code().unwrap_or(-1),
            stdout.trim(), stderr.trim());
        return None;
    }

    // Parse output: [action_type, param1, param2, param3]
    let s = stdout.trim();
    let s = s.trim_start_matches('[').trim_end_matches(']');
    let parts: Vec<&str> = s.split(',').map(|p| p.trim()).collect();
    if parts.len() < 4 {
        eprintln!("kleis returned unexpected format: '{}'", stdout.trim());
        return None;
    }

    let action_type = parts[0].parse::<f64>().ok()? as u8;
    let param1 = parts[1].parse::<f64>().ok()? as usize;
    let param2 = parts[2].parse::<f64>().ok()? as usize;
    let param3 = parts[3].parse::<f64>().ok()? as usize;

    Some(KleisAction { action_type, param1, param2, param3 })
}

// ==========================================================================
// MOVE CONVERSION: KleisAction → legal Tiltak Move
// ==========================================================================

fn dir_to_tiltak(d: usize) -> Direction {
    // Kleis DIRS = [+1, -1, -5, +5] (step on inner value)
    // Tiltak: North=inner-1, South=inner+1, West=inner-5, East=inner+5
    // Kleis dir 0 (+1) = rank increases = Tiltak South
    // Kleis dir 1 (-1) = rank decreases = Tiltak North
    // Kleis dir 2 (-5) = file decreases = Tiltak West
    // Kleis dir 3 (+5) = file increases = Tiltak East
    match d {
        0 => Direction::South,
        1 => Direction::North,
        2 => Direction::West,
        _ => Direction::East,
    }
}

fn action_to_move(pos: &Position<5>, action: &KleisAction) -> Move<5> {
    let mut legal = Vec::new();
    pos.generate_moves(&mut legal);

    if action.action_type == 0 || action.action_type == 2 || action.action_type == 3 {
        let sq = Square::<5>::from_u8(action.param1 as u8);
        let role = match action.action_type {
            2 => Role::Wall,
            3 => Role::Cap,
            _ => Role::Flat,
        };
        let mv = Move::placement(role, sq);
        if legal.contains(&mv) {
            return mv;
        }
        if role != Role::Flat {
            let fallback = Move::placement(Role::Flat, sq);
            if legal.contains(&fallback) {
                return fallback;
            }
        }
        eprintln!("  [bridge] {:?} at {} not legal, trying alternatives", role, action.param1);
    } else {
        // Movement: source, direction, distance
        let src = Square::<5>::from_u8(action.param1 as u8);
        let dir = dir_to_tiltak(action.param2);
        let n = action.param3;

        // Find legal move from src in dir that covers n cells
        // Prefer "drop 1 per cell" pattern (maximal coverage)
        let mut best_match: Option<Move<5>> = None;
        for mv in &legal {
            match mv.expand() {
                ExpMove::Move(msrc, mdir, ref sm) => {
                    if msrc == src && mdir == dir {
                        let move_len = sm.len();
                        if move_len == n {
                            return *mv;
                        }
                        if best_match.is_none() {
                            best_match = Some(*mv);
                        }
                    }
                }
                _ => {}
            }
        }

        if let Some(mv) = best_match {
            return mv;
        }

        eprintln!("  [bridge] Move from {} dir {} n {} not legal",
            action.param1, action.param2, action.param3);
    }

    // Fallback: first legal flat placement
    for c in 0..25 {
        let s = Square::<5>::from_u8(c as u8);
        let candidate = Move::placement(Role::Flat, s);
        if legal.contains(&candidate) {
            return candidate;
        }
    }
    legal[0].clone()
}

// ==========================================================================
// GAME LOOP
// ==========================================================================

fn play_single_game(f5_color: Color, mcts_nodes: u64, game_num: usize) -> GameResult {
    let mut position = Position::<5>::default();
    let mut ply = 0u32;

    print!("Game {} (F₅={:?}): ", game_num, f5_color);

    while position.game_result().is_none() {
        ply += 1;
        if ply > 200 { return GameResult::Draw; }

        let mv = if position.side_to_move() == f5_color {
            let color_val: i8 = if f5_color == Color::White { 1 } else { -1 };
            let half_moves = ply - 1;

            match kleis_compute_move(&position, color_val, half_moves) {
                Some(action) => action_to_move(&position, &action),
                None => {
                    let mut moves = Vec::new();
                    position.generate_moves(&mut moves);
                    moves[0].clone()
                }
            }
        } else {
            let (best_move, _score) = search::mcts::<5>(position.clone(), mcts_nodes);
            best_move
        };

        if ply % 2 == 1 {
            print!("{}.", ply / 2 + 1);
        }
        print!("{} ", position.move_to_san(&mv));

        position.do_move(mv);
    }
    println!();

    position.game_result().unwrap()
}

fn play_match(mcts_nodes: u64, games: usize) -> (usize, usize, usize) {
    let mut f5_wins = 0;
    let mut tiltak_wins = 0;
    let mut draws = 0;

    for game_num in 0..games {
        let f5_color = if game_num % 2 == 0 { Color::White } else { Color::Black };
        let result = play_single_game(f5_color, mcts_nodes, game_num + 1);

        match result {
            GameResult::WhiteWin if f5_color == Color::White => f5_wins += 1,
            GameResult::BlackWin if f5_color == Color::Black => f5_wins += 1,
            GameResult::Draw => draws += 1,
            _ => tiltak_wins += 1,
        }

        println!(
            "  Result: {:?} | Score: F₅ {}-{}-{} Tiltak",
            result, f5_wins, draws, tiltak_wins
        );
        println!();
    }

    (f5_wins, draws, tiltak_wins)
}

fn main() {
    println!("╔══════════════════════════════════════════════════════════════╗");
    println!("║  KLEIS-NATIVE TAK PLAYER v4 (Kinematic) vs TILTAK MCTS       ║");
    println!("╠══════════════════════════════════════════════════════════════╣");
    println!("║ Strategy: tak5_knowledge.kleis (feedback law F₅v4)           ║");
    println!("║ Actions: placements + stack movements (spread roads)         ║");
    println!("║ Opponent: Tiltak Monte Carlo Tree Search                     ║");
    println!("╚══════════════════════════════════════════════════════════════╝");
    println!();

    let mcts_nodes = 10_000;
    let num_games = 10;

    println!("Settings: Tiltak @ {} nodes/move, {} games", mcts_nodes, num_games);
    println!();

    let (f5_wins, draws, tiltak_wins) = play_match(mcts_nodes, num_games);

    println!("═══════════════════════════════════════");
    println!("FINAL RESULTS ({} games, Tiltak @ {} nodes):", num_games, mcts_nodes);
    println!("  Kleis F₅v4:  {} wins", f5_wins);
    println!("  Tiltak MCTS: {} wins", tiltak_wins);
    println!("  Draws:       {}", draws);
    println!("═══════════════════════════════════════");
}

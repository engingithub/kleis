//! Exercise the real check command without evaluating assertions or invoking Z3.
use std::fs;
use std::process::Command;

fn check(source: &str, imported: &str) -> (bool, String) {
    let dir = std::env::temp_dir().join(format!(
        "kleis-width-{}-{:?}",
        std::process::id(),
        std::thread::current().id()
    ));
    fs::create_dir(&dir).unwrap();
    fs::write(dir.join("types.kleis"), imported).unwrap();
    let file = dir.join("main.kleis");
    fs::write(&file, source).unwrap();
    let out = Command::new(env!("CARGO_BIN_EXE_kleis"))
        .arg("check")
        .arg(file)
        .output()
        .unwrap();
    fs::remove_file(dir.join("main.kleis")).unwrap();
    fs::remove_file(dir.join("types.kleis")).unwrap();
    fs::remove_dir(dir).unwrap();
    assert!(matches!(out.status.code(), Some(0 | 1)), "{out:?}");
    (out.status.success(), String::from_utf8(out.stderr).unwrap())
}

fn reject(source: &str, context: &str) {
    let (ok, err) = check(source, "");
    assert!(
        !ok && err.contains(context) && err.contains("256") && err.contains("8"),
        "{source}: {err}"
    );
}

#[test]
fn mismatched_definition_needs_no_example() {
    for (a, b) in [("BitVec(8)", "BitVec256"), ("BitVec8", "BitVec(256)")] {
        reject(&format!("define relay(y : {a}) : {b} = y"), "return");
    }
}

#[test]
fn calls_checked_in_quantifiers_and_forward_references() {
    reject(
        r#"example "bad" { assert(∀ x : BitVec256 . relay(x)=relay(x)) }
              define relay(y : BitVec8) : BitVec8 = y"#,
        "argument 1",
    );
    reject(
        "define useKey(x : BitVec8) = lookup(bvconst(0,64),x)\noperation lookup : BitVec64 × BitVec(256) → BitVec64",
        "argument 2",
    );
}

#[test]
fn imported_aliases_and_signatures() {
    let source = "import \"types.kleis\"\ndefine lookupKey(x : Short) = lookup(x)";
    let (ok, msg) = check(
        source,
        "type Bits(n) = BitVec(n)\ntype Short = Bits(8)\noperation lookup : Bits(256) → BitVec64",
    );
    assert!(
        !ok && msg.contains("argument 1") && msg.contains("256") && msg.contains("8"),
        "{msg}"
    );
}

#[test]
fn valid_program_does_not_run_examples() {
    let (ok, msg) = check(
        r#"import "stdlib/prelude.kleis"
        type Bits(n) = BitVec(n)
        operation lookup : Bits(256) × BitVec64 → BitVec64
        define relay(x : BitVec256) : Bits(256) = x
        example "static only" { assert(∀ x : Bits(256) . lookup(relay(x),bvconst(0,64))≠lookup(relay(x),bvconst(0,64))) }"#,
        "",
    );
    assert!(ok, "{msg}");
}

#[test]
fn imports_handle_cycles_and_skip_external_examples() {
    let (ok, msg) = check(
        "import \"types.kleis\"\ndefine good(x : Key) : BitVec8 = x",
        "import \"main.kleis\"\ntype Key = BitVec8\nexample \"external\" { assert(bvzero(8) = bvzero(256)) }",
    );
    assert!(ok, "{msg}");
    let (ok, msg) = check("import \"no-such-width-file.kleis\"", "");
    assert!(!ok && msg.contains("import error"), "{msg}");
}

#[test]
fn standalone_implementations_still_check_widths() {
    let snippet = "implements Matrix(m, n, ℝ) { operation transpose = builtin_transpose }\ntype Key = BitVec(256)";
    let (ok, msg) = check(snippet, "");
    assert!(ok, "{msg}");
    reject(
        &format!("{snippet}\ndefine bad(x : Key) : BitVec8 = x"),
        "return",
    );
}

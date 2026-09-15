use serde::Serialize;

#[derive(Serialize)]
struct ResultMessage<'a> { fixture: &'a str, ok: bool }

fn main() {
    println!("{}", serde_json::to_string(&ResultMessage { fixture: "cargo", ok: true }).unwrap());
}

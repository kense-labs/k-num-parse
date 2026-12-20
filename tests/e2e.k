import std;
import num_parse from "..";

fn main() {
    var v: i64 = 0;
    // 01: decimal with underscores, hex, binary, negative octal
    assert(num_parse::parse_number("1_024", v) == 0 && v == 1024);
    assert(num_parse::parse_number("0xFF_00", v) == 0 && v == 65280);
    assert(num_parse::parse_number("0b1010_0101", v) == 0 && v == 165);
    assert(num_parse::parse_number("-0o77", v) == 0 && v == -63);

    // 02: double underscore and empty prefix rejected
    let rc_u = num_parse::parse_number("1__0", v);
    assert(rc_u == 1 && v == 0 && num_parse::parse_diagnostic(rc_u) == "malformed number literal");
    assert(num_parse::parse_number("0x", v) == 1);

    // 03: "+0" yields 0
    assert(num_parse::parse_number("+0", v) == 0 && v == 0);

    // 04: lowercase hex, illegal character, and overflow diagnostics
    assert(num_parse::parse_number("0xab", v) == 0 && v == 171);
    assert(num_parse::parse_number("12z", v) == 1);
    let rc_ovf = num_parse::parse_number("999999999999999999", v);
    assert(rc_ovf == 2 && num_parse::parse_diagnostic(rc_ovf) == "number literal overflow");
    assert(num_parse::parse_diagnostic(0) == "ok");
    print("E2E OK");
}

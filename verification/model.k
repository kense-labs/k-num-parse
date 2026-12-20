import std;
import num_parse from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for i in 0..16 {
        var s: const u8[:] = "0";
        var want = true;
        var exp_v: i64 = 0;
        if i == 0 { s = "0"; exp_v = 0; }
        else if i == 1 { s = "42"; exp_v = 42; }
        else if i == 2 { s = "-1_000"; exp_v = -1000; }
        else if i == 3 { s = "+7_8"; exp_v = 78; }
        else if i == 4 { s = "0x1a"; exp_v = 26; }
        else if i == 5 { s = "0b11_01"; exp_v = 13; }
        else if i == 6 { s = "0o17"; exp_v = 15; }
        else if i == 7 { s = "-0x10"; exp_v = -16; }
        else if i == 8 { s = ""; want = false; }
        else if i == 9 { s = "1__2"; want = false; }
        else if i == 10 { s = "_12"; want = false; }
        else if i == 11 { s = "12_"; want = false; }
        else if i == 12 { s = "0x"; want = false; }
        else if i == 13 { s = "0b102"; want = false; }
        else if i == 14 { s = "0o88"; want = false; }
        else { s = "12a"; want = false; }

        var got: i64 = -999;
        let rc = num_parse::parse_number(s, got);
        var ok = true;
        if want {
            if rc != 0 || got != exp_v { ok = false; }
        } else {
            if rc == 0 || got != 0 { ok = false; }
        }
        law(k, want, rc == 0, ok);
        k += 1;
    }
}

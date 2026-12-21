namespace num_parse;
import std;
import .internal.num_parse_core;

struct ParseMeta {
    radix: i64 = 10,
}

inline fn parse_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "malformed number literal"; }
    return "number literal overflow";
}

inline fn parse_number(src: const u8[:], out: i64&) -> i64 {
    out = 0;
    if src.len == 0 { return 1; }
    var i: i64 = 0;
    var neg = false;
    if src[0] == 45 { neg = true; i = 1; }
    else if src[0] == 43 { i = 1; }
    if i >= src.len { return 1; }

    var radix: i64 = 10;
    if i + 1 < src.len && src[i] == 48 {
        let p = src[i + 1];
        if p == 120 || p == 88 { radix = 16; i += 2; }
        else if p == 98 || p == 66 { radix = 2; i += 2; }
        else if p == 111 || p == 79 { radix = 8; i += 2; }
    }
    if i >= src.len || src[i] == 95 || src[src.len - 1] == 95 { return 1; }

    var acc:    i64 = 0;
    var digits: i64 = 0;
    var prev_under = false;
    let max_abs: i64 = 1000000000000000;
    while i < src.len {
        let b = src[i];
        if b == 95 {
            if prev_under { return 1; }
            prev_under = true;
            i += 1;
            continue;
        }
        prev_under = false;
        let d = num_parse_core::parse_digit(b);
        if d < 0 || d >= radix { return 1; }
        acc = acc * radix + d;
        if acc > max_abs { return 2; }
        digits += 1;
        i += 1;
    }
    if digits == 0 { return 1; }
    out = if neg { -acc } else { acc };
    return 0;
}

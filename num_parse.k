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

inline fn parse_with_meta(src: const u8[:], out: i64&, meta: ParseMeta&) -> i64 {
    out = 0;
    meta = ParseMeta { radix: 10 };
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
    meta.radix = radix;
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

inline fn parse_number(src: const u8[:], out: i64&) -> i64 {
    var meta = ParseMeta { .. };
    return parse_with_meta(src, out, meta);
}

inline fn parse_u64(src: const u8[:], out: u64&) -> i64 {
    out = 0;
    if src.len == 0 { return 1; }
    var i: i64 = 0;
    if src[0] == 45 { return 1; }
    if src[0] == 43 { i = 1; }
    if i >= src.len { return 1; }

    var radix: u64 = 10;
    if i + 1 < src.len && src[i] == 48 {
        let p = src[i + 1];
        if p == 120 || p == 88 { radix = 16; i += 2; }
        else if p == 98 || p == 66 { radix = 2; i += 2; }
        else if p == 111 || p == 79 { radix = 8; i += 2; }
    }
    if i >= src.len || src[i] == 95 || src[src.len - 1] == 95 { return 1; }

    var acc: u64 = 0;
    var digits: i64 = 0;
    var prev_under = false;
    let u64_max: u64 = 18446744073709551615;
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
        if d < 0 || (d as u64) >= radix { return 1; }
        let du = d as u64;
        if acc > (u64_max - du) / radix { return 2; }
        acc = acc * radix + du;
        digits += 1;
        i += 1;
    }
    if digits == 0 { return 1; }
    out = acc;
    return 0;
}

inline fn parse_f64(src: const u8[:], out: f64&) -> i64 {
    out = 0.0;
    if src.len == 0 { return 1; }
    var i: i64 = 0;
    var neg = false;
    if src[0] == 45 { neg = true; i = 1; }
    else if src[0] == 43 { i = 1; }
    if i >= src.len { return 1; }

    var int_part: f64 = 0.0;
    var frac_part: f64 = 0.0;
    var frac_scale: f64 = 1.0;
    var digits: i64 = 0;
    var seen_dot = false;
    while i < src.len {
        let b = src[i];
        if b == 46 {
            if seen_dot { return 1; }
            seen_dot = true;
            i += 1;
            continue;
        }
        if b == 101 || b == 69 {
            i += 1;
            break;
        }
        if b < 48 || b > 57 { return 1; }
        let d = (b - 48) as f64;
        if !seen_dot {
            int_part = int_part * 10.0 + d;
        } else {
            frac_scale *= 0.1;
            frac_part += d * frac_scale;
        }
        digits += 1;
        i += 1;
    }
    if digits == 0 { return 1; }
    var val = int_part + frac_part;
    if i < src.len || (src[src.len - 1] == 101 || src[src.len - 1] == 69) {
        if i >= src.len { return 1; }
        var exp_neg = false;
        if src[i] == 45 { exp_neg = true; i += 1; }
        else if src[i] == 43 { i += 1; }
        if i >= src.len { return 1; }
        var exp_val: i64 = 0;
        while i < src.len {
            let b = src[i];
            if b < 48 || b > 57 { return 1; }
            exp_val = exp_val * 10 + (b - 48);
            if exp_val > 308 { return 2; }
            i += 1;
        }
        var p: f64 = 1.0;
        var base: f64 = if exp_neg { 0.1 } else { 10.0 };
        var e = exp_val;
        while e > 0 {
            if (e & 1) == 1 { p *= base; }
            base *= base;
            e >>= 1;
        }
        val *= p;
    }
    out = if neg { -val } else { val };
    return 0;
}

inline fn is_valid_number(src: const u8[:]) -> bool {
    var tmp: i64 = 0;
    return parse_number(src, tmp) == 0;
}

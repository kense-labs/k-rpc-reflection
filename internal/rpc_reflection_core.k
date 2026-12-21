namespace rpc_reflection_core;
import std;

inline fn _k_at(b: const u8[:], i: i64) -> u8 {
    return if i >= 0 && i < b.len { b[i] } else { 0 };
}
inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn valid_ident(s: const u8[:]) -> bool {
    if s.len == 0 || s.len > 64 { return false; }
    for i in s.len {
        let c = s[i];
        let ok = (c >= 97 && c <= 122) || (c >= 65 && c <= 90) || (c >= 48 && c <= 57) || c == 95 || c == 46;
        if !ok { return false; }
    }
    return true;
}

// Parse "service/Method:P" or "service/Method:I"
inline fn parse_desc(line: const u8[:], slash: i64&, colon: i64&, is_pub: bool&) -> bool {
    slash = -1;
    colon = -1;
    for i in line.len {
        if line[i] == 47 && slash < 0 { slash = i; }
        else if line[i] == 58 && colon < 0 { colon = i; }
    }
    if slash <= 0 || colon <= slash + 1 || colon + 2 != line.len { return false; }
    if !valid_ident(_k_sub(line[..], 0, slash)) || !valid_ident(_k_sub(line[..], slash + 1, colon)) { return false; }
    let flag = _k_at(line[..], colon + 1);
    if flag == 80 { is_pub = true; return true; } // 'P'
    if flag == 73 { is_pub = false; return true; } // 'I'
    return false;
}

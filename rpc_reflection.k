namespace rpc_reflection;
import std;
import .internal.rpc_reflection_core;

struct ReflectionResult {
    ok:           bool = false,
    rc:           i64  = 0,
    method_count: i64  = 0,
    hidden_count: i64  = 0,
}

inline fn reflection_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_service_filter"; }
    if rc == 2 { return "malformed_method_descriptor"; }
    if rc == 3 { return "service_not_found"; }
    return "unknown_reflection_error";
}

inline fn list_methods(
    registry:     const u8[:],
    service_name: const u8[:],
    public_only:  bool,
    out:          u8[>..]&,
) -> ReflectionResult {
    if !rpc_reflection_core::valid_ident(service_name) {
        return ReflectionResult { ok: false, rc: 1, .. };
    }
    var buf:   u8[>..] = [];
    var mcnt:  i64     = 0;
    var hcnt:  i64     = 0;
    var start: i64     = 0;
    for i in 0..registry.len + 1 {
        if i == registry.len || registry[i] == 10 {
            if i > start {
                let line = registry[start..i];
                var sl: i64 = -1;
                var cl: i64 = -1;
                var is_pub = false;
                if !rpc_reflection_core::parse_desc(line, sl, cl, is_pub) {
                    return ReflectionResult { ok: false, rc: 2, .. };
                }
                if rpc_reflection_core::_k_sub(line[..], 0, sl) == service_name {
                    if public_only && !is_pub {
                        hcnt += 1;
                    } else {
                        if mcnt > 0 { buf.push(44); }
                        buf.append(rpc_reflection_core::_k_sub(line[..], sl + 1, cl));
                        mcnt += 1;
                    }
                }
            }
            start = i + 1;
        }
    }
    if mcnt == 0 {
        return ReflectionResult { ok: false, rc: 3, hidden_count: hcnt, .. };
    }
    out.clear();
    out.append(buf[..]);
    return ReflectionResult { ok: true, rc: 0, method_count: mcnt, hidden_count: hcnt };
}

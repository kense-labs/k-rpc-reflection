import std;
import rpc_reflection from "..";

fn main() {
    let reg = "kense.Auth/Login:P\nkense.Auth/DebugDump:I\nkense.User/Get:P";
    // 01: public_only filters out internal DebugDump
    var out: u8[>..] = [];
    let r1 = rpc_reflection::list_methods(reg, "kense.Auth", true, out);
    assert(r1.ok && r1.method_count == 1 && r1.hidden_count == 1 && out[..] == "Login");
    let r2 = rpc_reflection::list_methods(reg, "kense.Auth", false, out);
    assert(r2.ok && r2.method_count == 2 && r2.hidden_count == 0 && out[..] == "Login,DebugDump");

    // 02: diagnostics for bad filter, malformed descriptor, unknown service
    var keep = str("keep");
    let e1 = rpc_reflection::list_methods(reg, "", true, keep);
    assert(!e1.ok && e1.rc == 1 && rpc_reflection::reflection_diagnostic(e1.rc) == "invalid_service_filter" && keep[..] == "keep");
    let e2 = rpc_reflection::list_methods("broken_line", "kense.Auth", true, keep);
    assert(!e2.ok && e2.rc == 2 && rpc_reflection::reflection_diagnostic(e2.rc) == "malformed_method_descriptor");
    let e3 = rpc_reflection::list_methods(reg, "kense.None", true, keep);
    assert(!e3.ok && e3.rc == 3 && rpc_reflection::reflection_diagnostic(e3.rc) == "service_not_found");

    // 03: isolated replay
    let r3 = rpc_reflection::list_methods(reg, "kense.User", true, out);
    assert(r3.ok && out[..] == "Get");
    // diagnostic coverage
    assert(rpc_reflection::reflection_diagnostic(0) == "ok");
    assert(rpc_reflection::reflection_diagnostic(1) == "invalid_service_filter");
    assert(rpc_reflection::reflection_diagnostic(2) == "malformed_method_descriptor");
    assert(rpc_reflection::reflection_diagnostic(3) == "service_not_found");
    assert(rpc_reflection::reflection_diagnostic(99) == "unknown_reflection_error");
    assert(rpc_reflection::reflection_diagnostic(-1) == "unknown_reflection_error");
    // edge coverage
    let e4 = rpc_reflection::list_methods("kense.Auth/Login:X", "kense.Auth", true, keep);
    assert(!e4.ok && e4.rc == 2);
    print("E2E OK");
}

import std;
import rpc_reflection from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let reg = "svc.A/Pub:P\nsvc.A/Int:I\nsvc.B/OnlyInt:I";
    let svcs = ["svc.A", "svc.B", "svc.C", ""];
    for si in 4 {
        for po in 2 {
            var out = str("keep");
            let r = rpc_reflection::list_methods(reg, svcs[si], po == 1, out);
            let exp = (si == 0) || (si == 1 && po == 0);
            let post = if exp {
                r.rc == 0 && r.method_count == (if si == 0 && po == 0 { 2 } else { 1 }) && out[..] != "keep"
            } else {
                r.rc != 0 && out[..] == "keep"
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}

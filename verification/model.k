import std;
import distributed_gossip from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for ri0 in -1..3 {
        for rh0 in 1..4 {
            for li0 in 1..3 {
                if ri0 == -1 && rh0 > 1 { continue; }
                var li: i64[2] = [li0, 1]; var lh: i64[2] = [2, 5];
                let ri: i64[2] = [ri0, 1]; let rh: i64[2] = [rh0, 5];
                let exp = ri0 >= 0;
                let newer = exp && (ri0 > li0 || (ri0 == li0 && rh0 > 2));
                let whb0 = if newer { rh0 } else { 2 };
                let r = distributed_gossip::merge_view(li[..], lh[..], ri[..], rh[..], 2);
                let post = if exp { r.rc == 0 && r.updated_peers == (if newer { 1 } else { 0 }) && r.hb_sum == (whb0 + 5) } else { r.rc > 0 && lh[0] == 2 };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}

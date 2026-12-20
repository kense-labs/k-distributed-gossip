import std;
import distributed_gossip from "..";

fn main() {
    var li: i64[3] = [1, 2, 1]; var lh: i64[3] = [10, 5, 3];
    let ri: i64[3] = [2, 1, 1]; let rh: i64[3] = [1, 99, 8];
    // peer 0: inc 2>1 updates to hb=1; peer 1: inc 1<2 ignored; peer 2: hb 8>3 updates to 8
    let r = distributed_gossip::merge_view(li[..], lh[..], ri[..], rh[..], 3);
    assert(r.ok && r.updated_peers == 2 && lh[0] == 1 && lh[1] == 5 && lh[2] == 8);

    let bad = distributed_gossip::merge_view(li[..], lh[..], ri[..], rh[..], 0);
    assert(!bad.ok && bad.rc == 1);
    assert(distributed_gossip::gossip_diagnostic(bad.rc) == "negative incarnation or heartbeat rejected");
    print("E2E OK");
}

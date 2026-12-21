namespace distributed_gossip;

import std;
import .internal.distributed_gossip_core;

struct GossipReport {
    ok:            bool = false,
    rc:            i64  = 0,
    updated_peers: i64  = 0,
    hb_sum:        i64  = 0,
}

inline fn gossip_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "negative incarnation or heartbeat rejected";
}

inline fn merge_view(l_inc: i64[:], l_hb: i64[:], r_inc: const i64[:], r_hb: const i64[:], n: i64) -> GossipReport {
    if n <= 0 || n > 8 || n > l_inc.len || n > l_hb.len || n > r_inc.len || n > r_hb.len {
        return GossipReport { ok: false, rc: 1, updated_peers: 0, hb_sum: 0 };
    }
    for i in 0..n {
        if l_inc[i] < 0 || l_hb[i] < 0 || r_inc[i] < 0 || r_hb[i] < 0 {
            return GossipReport { ok: false, rc: 1, updated_peers: 0, hb_sum: 0 };
        }
    }
    var upd:  i64 = 0;
    var hsum: i64 = 0;
    for i in 0..n {
        if distributed_gossip_core::is_newer(r_inc[i], r_hb[i], l_inc[i], l_hb[i]) {
            l_inc[i] = r_inc[i];
            l_hb[i] = r_hb[i];
            upd += 1;
        }
        hsum += l_hb[i];
    }
    return GossipReport { ok: true, rc: 0, updated_peers: upd, hb_sum: hsum };
}

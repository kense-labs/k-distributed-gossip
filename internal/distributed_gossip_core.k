namespace distributed_gossip_core;

import std;

inline fn is_newer(ri: i64, rh: i64, li: i64, lh: i64) -> bool {
    if ri != li { return ri > li; }
    return rh > lh;
}

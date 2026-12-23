import { scrape } from 'snmp-scraper';

export function pick_counters(res, target_if) {
let rf_tx = res.rf_sta_tx_bytes || {};
let rf_rx = res.rf_sta_rx_bytes || {};
let if_tx = res.if_tx_bytes || {};
let if_rx = res.if_rx_bytes || {};

if (target_if) {
if (exists(rf_tx, target_if) || exists(rf_rx, target_if)) {
return { label: target_if, tx: rf_tx[target_if] || 0, rx: rf_rx[target_if] || 0 };
}
if (exists(if_tx, target_if) || exists(if_rx, target_if)) {
return { label: target_if, tx: if_tx[target_if] || 0, rx: if_rx[target_if] || 0 };
}
return null;
}

let tx_tbl = (length(keys(rf_tx)) > 0) ? rf_tx : if_tx;
let rx_tbl = (length(keys(rf_rx)) > 0) ? rf_rx : if_rx;

let best_key = null;
let best_sum = -1;
for (let k, v in tx_tbl) {
if (match(k, /^(lo|bridge|br[0-9]|mesh|mgmt)/i)) continue;
let total = (v || 0) + (rx_tbl[k] || 0);
if (total > best_sum) {
best_sum = total;
best_key = k;
}
}

if (!best_key && length(keys(tx_tbl)) > 0)
best_key = keys(tx_tbl)[0];

return best_key
? { label: best_key, tx: tx_tbl[best_key], rx: rx_tbl[best_key] }
: null;
};

export function create_tracker(targets, max_points) {
let limit = max_points || 40;
return map(targets, t => ({
host: t.host,
iface: t.iface,
hostname: t.host,
label: t.iface || '-',
max_points: limit,
start_t: null,
prev_tx: null,
prev_rx: null,
prev_t: null,
session_tx_bytes: 0,
session_rx_bytes: 0,
peak_tx_mbps: 0.0,
peak_rx_mbps: 0.0,
sample_count: 0,
tx_hist: [],
rx_hist: []
}));
};

export function sample_target(st, profiles, opts) {
let now_parts = clock(true);
let now = now_parts[0] + (now_parts[1] / 1000000000.0);

let res = scrape(st.host, profiles, opts);
if (!res || res.error) {
return { error: res ? res.error : "unknown", host: st.host };
}

let cur = pick_counters(res, st.iface);
if (!cur || cur.tx == null || cur.rx == null) {
return {
error: sprintf("%s (%s) — no matching tx_bytes/rx_bytes found (try --list)",
res.hostname || st.host, res._device_profile),
host: st.host
};
}

st.hostname = res.hostname || st.host;
st.label = cur.label;

let tx_mbps = 0.0;
let rx_mbps = 0.0;

if (st.start_t == null) {
st.start_t = now;
} else if (st.prev_t != null && st.prev_tx != null && st.prev_rx != null) {
let dt = now - st.prev_t;
if (dt > 0) {
let d_tx = cur.tx - st.prev_tx;
let d_rx = cur.rx - st.prev_rx;
if (d_tx < 0) d_tx += 4294967296;
if (d_rx < 0) d_rx += 4294967296;

st.session_tx_bytes += d_tx;
st.session_rx_bytes += d_rx;
st.sample_count++;

tx_mbps = (d_tx * 8.0) / (dt * 1000000.0);
rx_mbps = (d_rx * 8.0) / (dt * 1000000.0);

if (tx_mbps > st.peak_tx_mbps) st.peak_tx_mbps = tx_mbps;
if (rx_mbps > st.peak_rx_mbps) st.peak_rx_mbps = rx_mbps;

push(st.tx_hist, tx_mbps);
push(st.rx_hist, rx_mbps);
if (length(st.tx_hist) > st.max_points) shift(st.tx_hist);
if (length(st.rx_hist) > st.max_points) shift(st.rx_hist);
}
}

st.prev_tx = cur.tx;
st.prev_rx = cur.rx;
st.prev_t = now;

let max_tx = 0.1;
let max_rx = 0.1;
for (let v in st.tx_hist) if (v > max_tx) max_tx = v;
for (let v in st.rx_hist) if (v > max_rx) max_rx = v;

return {
host: st.host,
hostname: st.hostname,
model: res.model || 'unknown',
profile: res._device_profile,
label: cur.label,
total_tx_mb: cur.tx / 1048576.0,
total_rx_mb: cur.rx / 1048576.0,
has_data: length(st.tx_hist) > 0,
tx_mbps,
rx_mbps,
max_tx,
max_rx,
tx_hist: st.tx_hist,
rx_hist: st.rx_hist
};
};

export function summarize_tracker(states) {
return map(states, st => {
let elapsed = (st.start_t != null && st.prev_t != null) ? (st.prev_t - st.start_t) : 0.0;
let avg_tx_mbps = (elapsed > 0) ? (st.session_tx_bytes * 8.0) / (elapsed * 1000000.0) : 0.0;
let avg_rx_mbps = (elapsed > 0) ? (st.session_rx_bytes * 8.0) / (elapsed * 1000000.0) : 0.0;

return {
host: st.host,
hostname: st.hostname,
label: st.label,
elapsed,
samples: st.sample_count,
tx_bytes: st.session_tx_bytes,
rx_bytes: st.session_rx_bytes,
avg_tx_mbps,
avg_rx_mbps,
peak_tx_mbps: st.peak_tx_mbps,
peak_rx_mbps: st.peak_rx_mbps
};
});
};

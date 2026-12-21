namespace render_gpu;
import std;
// Operation 1 opens the target, 2 releases it, 3 draws and waits, 4 reads RGBA.
struct Command { op: i64 = 0, width: i64 = 0, height: i64 = 0, x: i64 = 0, y: i64 = 0, side: i64 = 0, }
struct Adapter { driver: u8[..64] = "", width: i64 = 0, height: i64 = 0, bytes: i64 = 0, }
struct State { epoch: i64 = 0, online: bool = false, submitted: i64 = 0, finished: i64 = 0, }
root struct Device { info: Adapter = Adapter { .. }, state: State = State { .. }, }
var current: i64 = 0;
var serial:  i64 = 0;
inline fn gpu_diagnostic(rc: i64) -> const u8[:] {
    if rc == -1 { return "invalid request"; } if rc == -2 { return "unavailable"; } if rc == -3 { return "device lost"; } if rc == -4 { return "not synchronized"; } return "ok";
}
fn enumerate_adapters<Backend>(width: i64, height: i64, budget: i64, d: Device&) -> i64 {
    if width < 48 || height < 48 || width > 4096 || height > 4096 || width * height * 4 > budget { return -1; }
    if current != 0 || d.state.online || serial == 9223372036854775807 { return -2; }
    var name = str("");
    if !Backend(Command { op: 1, width: width, height: height, .. }, name) { return -2; }
    if name.len < 1 || name.len > 64 { Backend(Command { op: 2, .. }, name); return -2; }
    serial += 1; current = serial;
    d.info = Adapter { driver: name, width: width, height: height, bytes: width * height * 4 };
    d.state = State { epoch: current, online: true, .. }; return current;
}
inline fn ready(s: State, ticket: i64, fence: i64) -> bool {
    return s.online && ticket == s.epoch && ticket > 0 && fence > 0 && fence == s.submitted && fence == s.finished;
}
fn lose<Backend>(d: Device&, ticket: i64) -> bool {
    if !d.state.online || ticket != current || ticket != d.state.epoch { return false; }
    d.state.online = false; d.info.bytes = 0; current = 0; var unused = str(""); return Backend(Command { op: 2, .. }, unused);
}
fn draw<Backend>(d: Device&, ticket: i64, x: i64, y: i64, side: i64) -> i64 {
    if !d.state.online || ticket != current || ticket != d.state.epoch { return -3; }
    if x < 8 || y < 8 || side < 1 || x > d.info.width - 8 - side || y > d.info.height - 8 - side || d.state.submitted == 9223372036854775807 { return -1; }
    var unused = str(""); d.state.submitted += 1;
    if !Backend(Command { op: 3, width: d.info.width, height: d.info.height, x: x, y: y, side: side }, unused) { lose(d, ticket, Backend); return -3; }
    d.state.finished = d.state.submitted; return d.state.finished;
}
fn readback<Backend>(d: Device&, ticket: i64, fence: i64, out: u8[>..]&) -> i64 {
    if ticket != current || !d.state.online { return -3; }
    if !ready(d.state, ticket, fence) { return -4; }
    var pixels = str(""); if !Backend(Command { op: 4, .. }, pixels) { lose(d, ticket, Backend); return -3; }
    if pixels.len != d.info.bytes { return -2; } out.append(pixels); return 0;
}

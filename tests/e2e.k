import std;
import os;
import render_gpu from "..";
// The bundled gfx and ui packages resolve only in standalone K programs.
// Compile the exact library source with the standard-library driver.
fn main() {
    var tmp = str(""); assert(temp_dir(tmp));
    let dir = str(tmp, "/k-headless-", clock_ns()); assert(make_dir(dir)); defer delete_dir(dir);
    let source = str(dir, "/render_gpu.k"); let test = str(dir, "/headless.k");
    var core = str(""); var adapter = str("");
    assert(read_file("render_gpu.k", core) && read_file("internal/headless.k", adapter));
    assert(write_file(source, core)); defer delete_file(source);
    assert(write_file(test, adapter)); defer delete_file(test);
    let cmd = str("k\0run\0", test, "\0\0");
    let id = proc_spawn_ex(cmd, "", "", true, "", false, false);
    assert(id > 0); defer proc_close(id); assert(proc_wait(id) == 0);
    print("E2E OK");
}

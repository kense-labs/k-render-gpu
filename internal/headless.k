import gfx;
import gfx.ui;
import std;
import vec;
import render_gpu;
inline fn run(cmd: render_gpu::Command, out: u8[>..]&) -> bool {
    if cmd.op == 1 { if !gfx::open_headless(cmd.width, cmd.height) { return false; } out.append(gfx::driver()); return true; }
    if cmd.op == 2 { gfx::close(); return true; }
    if cmd.op == 4 { out.append(gfx::read_pixels(gfx::screen())); return true; }
    if cmd.op != 3 || !gfx::frame() { return false; }
    let x = cmd.x; let y = cmd.y; let side = cmd.side;
    let ctx = ui::create(13.0); defer ui::destroy(ctx);
    ui::input_from_gfx(ctx);
    if ui::begin(ctx, "target", ui::rect(0, 0, cmd.width, cmd.height), ui::WINDOW_NO_SCROLLBAR) {
        ui::fill_triangle(ctx, x, y, (x + side), y, x, (y + side), ui::rgb(255, 0, 0));
    }
    ui::end(ctx);
    gfx::begin_screen(float4 { 0.0, 0.0, 0.0, 1.0 }); gfx::end_pass();
    ui::render(ctx, gfx::screen(), ui::ConvertConfig { line_aa: false, shape_aa: false, .. });
    gfx::flush(); return true;
}
fn main() {
    var d = render_gpu::Device { .. }; var b = render_gpu::Device { .. };
    assert(render_gpu::gpu_diagnostic(render_gpu::enumerate_adapters(64, 64, 1, d, run)) == "invalid request");
    let h = render_gpu::enumerate_adapters(64, 64, 16384, d, run); assert(h > 0 && d.info.driver.len > 0);
    assert(render_gpu::enumerate_adapters(64, 64, 16384, b, run) == -2);
    var first = str(""); assert(render_gpu::readback(d, h, 1, first, run) == -4);
    let f = render_gpu::draw(d, h, 16, 16, 32, run); assert(f == 1 && render_gpu::readback(d, h, f, first, run) == 0);
    var red = 0; var wrong = 0;
    for y in 64 { for x in 64 { let i = 4 * (y * 64 + x); let on = first[i] >= 254 && first[i + 1] <= 1 && first[i + 2] <= 1; if on { red += 1; }
        if x + y != 63 && on != (x >= 16 && y >= 16 && x + y < 63) { wrong += 1; }
    } }
    print(d.info.driver[..], " red=", red, " wrong=", wrong);
    assert(wrong == 0 && red >= 496 && red <= 528);
    var second = str(""); assert(render_gpu::draw(d, h, 16, 16, 32, run) == 2 && render_gpu::readback(d, h, 1, second, run) == -4);
    assert(render_gpu::readback(d, h, 2, second, run) == 0 && second[..] == first[..]);
    assert(render_gpu::lose(d, h, run) && d.info.bytes == 0 && render_gpu::draw(d, h, 16, 16, 32, run) == -3);
    let next = render_gpu::enumerate_adapters(64, 64, 16384, d, run);
    assert(next > h && render_gpu::readback(d, h, 2, second, run) == -3 && !render_gpu::lose(d, h, run) && render_gpu::lose(d, next, run));
    print("E2E OK");
}

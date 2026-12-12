import std;
import render_gpu from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for state in 3 { for sent in 3 { for done in 3 { for h in 3 { for f in 4 {
        let s = render_gpu::State { epoch: if state == 2 { 2 } else { 1 }, online: state != 1, submitted: sent, finished: done };
        let want = ((state == 0 && h == 1) || (state == 2 && h == 2)) && ((sent == 1 && done == 1 && f == 1) || (sent == 2 && done == 2 && f == 2));
        law(k, want, render_gpu::ready(s, h, f), s.submitted == sent && s.finished == done); k += 1;
    } } } } }
}

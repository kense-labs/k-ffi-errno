import std;
import ffi_errno from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let codes = [-5, -1, 0, 1, 2, 4, 11, 13, 22, 99, 255, 256, 512];
    for i in 0..13 {
        let code = codes[i];
        for prev in 0..2 {
            var slot = ffi_errno::ErrorSlot { last_errno: prev * 7, .. };
            let exp = code >= 0 && code <= 255;
            let want_retry = code == 4 || code == 11;
            let r = ffi_errno::capture_error(slot, code);
            let post = if exp {
                r.rc == 0 && r.code == code && r.retryable == want_retry && slot.last_errno == 0 && slot.captured_count == 1
            } else {
                r.rc == 1 && slot.captured_count == 0
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}

import std;
import ffi_errno from "..";

fn main() {
    var slot = ffi_errno::ErrorSlot { last_errno: 11, .. };
    let e1 = ffi_errno::capture_error(slot, 11); // EAGAIN
    assert(e1.ok && e1.retryable && e1.kind == 3 && slot.last_errno == 0);
    let e0 = ffi_errno::capture_error(slot, 0);
    assert(e0.ok && e0.kind == 0 && !e0.retryable);

    let bad = ffi_errno::capture_error(slot, -3);
    assert(!bad.ok && bad.rc == 1);
    assert(ffi_errno::errno_diagnostic(bad.rc) == "errno value out of valid POSIX range");
    print("E2E OK");
}

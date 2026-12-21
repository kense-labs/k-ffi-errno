namespace ffi_errno;

import std;
import .internal.ffi_errno_core;

struct ErrorSlot {
    last_errno:     i64 = 0,
    captured_count: i64 = 0,
}

struct CapturedError {
    ok:        bool = false,
    rc:        i64  = 0,
    code:      i64  = 0,
    kind:      i64  = 0,
    retryable: bool = false,
}

inline fn errno_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "errno value out of valid POSIX range";
}

inline fn capture_error(slot: ErrorSlot&, raw_errno: i64) -> CapturedError {
    if raw_errno < 0 || raw_errno > 255 {
        return CapturedError { ok: false, rc: 1, .. };
    }
    let kind = ffi_errno_core::classify_errno(raw_errno);
    slot.last_errno = 0;
    slot.captured_count += 1;
    return CapturedError {
        ok:        true,
        rc:        0,
        code:      raw_errno,
        kind:      kind,
        retryable: kind == 3,
    };
}

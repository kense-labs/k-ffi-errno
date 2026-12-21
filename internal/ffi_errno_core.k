namespace ffi_errno_core;

import std;

// 0=ok, 1=perm, 2=not_found, 3=retryable, 4=invalid, 5=other
inline fn classify_errno(code: i64) -> i64 {
    if code == 0 { return 0; }
    if code == 1 || code == 13 { return 1; }
    if code == 2 { return 2; }
    if code == 4 || code == 11 { return 3; }
    if code == 22 { return 4; }
    return 5;
}

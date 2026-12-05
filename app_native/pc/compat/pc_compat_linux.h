// MH4U for PC (Linux): the counterpart of pc_compat.h for POSIX systems. Included before every C++ source of
// MH4U (pc.cmake: -include). On Linux the native POSIX declarations are used directly, so this header only
// fills the few gaps the shared sources expect (a couple of names MinGW spells otherwise).
#pragma once

#ifdef __cplusplus
#include <ctype.h>
#include <dirent.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <time.h>
#include <unistd.h>

// mkdir(path, mode): POSIX mkdir already takes a mode; the shared sources pass one.
inline int mkdir(const char* path, unsigned mode) { return ::mkdir(path, static_cast<mode_t>(mode)); }
// a FILE's lock (diag.cpp's log cap): POSIX has flockfile in <stdio.h>.
// localtime_r is native on POSIX.
// pc_replace_file is defined in pc_platform.cpp (rename()).
// strcasestr is native on glibc with _GNU_SOURCE; provide a fallback otherwise.
#ifndef _GNU_SOURCE
inline const char* strcasestr(const char* hay, const char* needle) {
    const size_t n = strlen(needle);
    for (; *hay; ++hay)
        if (strncasecmp(hay, needle, n) == 0) return hay;
    return n == 0 ? hay : nullptr;
}
#endif

// The few MSVC/Win32 spellings the shared and PC sources use, over the POSIX ones.
#ifndef localtime_s
inline int localtime_s(struct tm* out, const time_t* t) { return localtime_r(t, out) == nullptr ? -1 : 0; }
#endif
#ifndef GetEnvironmentVariableA
inline unsigned GetEnvironmentVariableA(const char* name, char* out, unsigned size) {
    const char* v = getenv(name);
    if (v == nullptr) return 0;
    const size_t n = strlen(v);
    if (out != nullptr && size > 0) {
        const size_t keep = n < size - 1 ? n : size - 1;
        memcpy(out, v, keep);
        out[keep] = '\0';
    }
    return static_cast<unsigned>(n);
}
#endif
#ifndef SetEnvironmentVariableA
inline int SetEnvironmentVariableA(const char* name, const char* value) {
    if (value == nullptr) return unsetenv(name) == 0 ? 1 : 0;
    return setenv(name, value, 1) == 0 ? 1 : 0;
}
#endif
#endif
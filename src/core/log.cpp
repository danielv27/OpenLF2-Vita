// SPDX-License-Identifier: MIT
// Copyright (c) 2026 OpenLF2 contributors

#include "openlf2/ports/log.hpp"
#include <iostream>
#ifdef __vita__
#include <cstdio>
#include <mutex>
#endif

namespace openlf2 {
// std::cerr rather than stderr: the Windows GUI build redirects the stream, not the C file.
void log_write(LogLevel level, std::string_view text) noexcept {
    if (level == LogLevel::debug) return;
    try {
        std::cerr << text << '\n';
    } catch (...) {
    }
#ifdef __vita__
    // A Vita app has no console: keep this run's log beside the game data. Lines are
    // rare (startup, warnings, track loads), so each is appended and closed at once.
    static std::mutex file_mutex;
    static bool started = false;
    const std::lock_guard lock(file_mutex);
    if (std::FILE* file = std::fopen("ux0:data/OpenLF2/openlf2.log", started ? "a" : "w")) {
        started = true;
        std::fwrite(text.data(), 1, text.size(), file);
        std::fputc('\n', file);
        std::fclose(file);
    }
#endif
}
} // namespace openlf2

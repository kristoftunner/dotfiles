// Force-included by clangd only (see ~/.config/clangd/config.yaml).
// GCC's <stddef.h> declares ::nullptr_t, clang 14's builtin one does not -> third-party headers (mts json.hpp) using bare
// nullptr_t fail to parse in clangd although they compile fine with g++.
#pragma once
#ifdef __cplusplus
#include <cstddef>
using std::nullptr_t;
#endif

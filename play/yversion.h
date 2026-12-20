#define Y_VERSION "2.2.04x"

/* Set defaults for Microsoft compiler */
#if defined(_MSC_VER)
#define Y_OSTYPE "windows"
#if defined(_M_X64)
#define Y_PLATFORM "x86_64-msvc-win64"
#endif
#if defined(_M_IX86)
#define Y_PLATFORM "i686-msvc-win32"
#endif
#else
/* Configure script with non-Microsoft compilers will
   create and define yplatform.h */
#include "yplatform.h"
#endif

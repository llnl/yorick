/*
 * $Id: plugin.h,v 1.1 2005-09-18 22:05:31 dhmunro Exp $
 * provide extern attribute for MSWindows DLLs
 */
/* Copyright (c) 2005, The Regents of the University of California.
 * All rights reserved.
 * This file is part of yorick (http://yorick.sourceforge.net).
 * Read the accompanying LICENSE file for details.
 */

#ifndef PLUGIN_H
#define PLUGIN_H

# if !defined(_WIN32) && !defined(__CYGWIN__) && !defined(__MINGW32__)
/* non-MSWindows platforms have more sophisticated dynamic linkers */
#define PLUG_EXPORT extern
#define PLUG_IMPORT extern
# else
#  ifdef __GNUC__
#define PLUG_EXPORT extern __attribute__((dllexport))
#define PLUG_IMPORT extern __attribute__((dllimport))
#  else
#define PLUG_EXPORT extern __declspec(dllexport)
#define PLUG_IMPORT extern __declspec(dllimport)
#  endif
# endif

# ifndef PLUG_IN
/* yorick/play source code uses this branch */
#define PLUG_API PLUG_EXPORT
# else
/* yorick/play plugins (MSWindows DLLs) use this branch */
#define PLUG_API PLUG_IMPORT
# endif

#define PLUG2_API PLUG_API

/* get this ugliness out of important header files */
#ifndef BEGIN_EXTERN_C
# if defined(__cplusplus) || defined(c_plusplus)
#  define BEGIN_EXTERN_C extern "C" {
#  define END_EXTERN_C }
# else
#  define BEGIN_EXTERN_C
#  define END_EXTERN_C
# endif
#endif

/*
   Additional platform dependence:
   
   p_handle_t abstracts the data type of graphics windows handles.  On
   WIN64 its type is pointer to void which requires 64-bit "unsigned
   long long" (LLP64 data model) different from all other
   platforms. p_handle_t is referenced in gist/xbasic.c,
   gist/xbasic.h, yorick/graph.c, play/play.h and play/win/pwin.c.
   
   Could use size_t for p_handle_t but then would need to include
   <stdlib.h> in play/play.h or in play/plugin.h (this file). Since
   <stdlib.h> is a platform-dependent header file its inclusion would
   violate the platform independence philosophy articulated in
   play/README.

   Only the lower 32-bits of a WIN64 handle are significant. See:
   https://learn.microsoft.com/en-us/windows/win32/winprog64/interprocess-communication
*/
# if defined(_WIN32) /* windows */
#   if defined(_WIN64)
typedef unsigned long long p_handle_t; /* 64-bit windows */
#   else
typedef unsigned long p_handle_t; /* 32-bit windows */
#   endif
# else  /* non-windows (unix, linux, macos etc), and also CYGWIN */
typedef unsigned long p_handle_t;
# endif
#endif

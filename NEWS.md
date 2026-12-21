# User visible changes in Yorick

- Default lower left and upper right corners in `pli` are such that coordinates of cells
  correspond to their 2-dimensional indices in the image array.

- Graphic window title can be specified by the `title` keyword of the `window` command.

## "win64" branch

 - many fixes to enable compilation as a native 64-bit windows
   application; most (but not all) fixes are in the play/, play/win/
   and win/ sub-directories and should not affect implementations on
   linux/unix/macos platforms. Fixes involved defining a new type
   p_handle_t as an abstraction for the "unsigned long long"
   declaration needed for win64 object handles (see play/plugin.h).

 - updated the configure script for compiling with MINGW-W64
   toolchains as well as CYGWIN; fixed bug where configure scripts
   failed to detect absence of HYPOT and/or EXP10 functions.

 - MINGW toolchains: yorick compiles as a 32-bit native console
   application or as a 64-bit native console application using
   play/win/cygmain.c and play/win/cygapp.c.  To build: "make install"
   within one of these MSYS2 environments: MINGW32, MINGW64 or UCRT64
   (recommended) (see https://www.msys2.org/docs/environments/ ). The
   clang compiler within the UCRT64 toolchain (or the MINGW64
   toolchain) is required for compiling one file: play/win/sigseh.c
   for exception handling, see below. 
   
 - Building within the CLANG64 or CLANG32 environments fails, and
   needs further investigation.

 - added a build script win/build-yorick.cmd to drive compilation with
   Microsoft MSBUILD tool. Run this from a windows CMD console.

 - MSVC visual studio: in the IDE open the yorick.sln solution file in
   the win subdirectory and use the IDE to build. Alternatively use
   the win/build-yorick.cmd command line script to compile either
   32-bit or 64-bit versions native windows versions.

 - The MSVC tools build both the console version (yorick.exe) and the
   windows subsystem version (yorickw.exe using mfcmain.cpp &
   mcfapp.cpp). The solution files have been updated to place the
   executables in sibling directories Win32-Release/, Win32-Debug/,
   x64-Release/ or x64-Debug/.  The build dependent intermediate files
   appear in the win/Win32/ and win/x64/ subdirectories.  An option
   provided in the win/build-yorick.cmd will create a relocatable
   installation in the relocate/ subdirectory, similar to the make
   install command on POSIX or MSYS2.  make distclean will remove all
   of the build-dependent subdirectories.

 - For exception handling the MSVC versions and the 64-bit MINGW
   version use play/win/sigseh.c. The 32-bit MINGW version uses
   play/win/sigansi.c. NOTE: sigseh.c does not compile with the
   x86_64_mingw-w64-gcc compiler (as of May 2026 does not support
   __try and __except).  It does compile with the UCRT64 and MINGW64
   CLANG compilers with "-fms-extensions" to produce a working binary.

 - Under CYGWIN yorick compiles as a 64-bit POSIX/X11 console
   application (requires CYGWIN/X server or other windwos X server
   application and X.org header files); minor changes in play/unix to
   accommodate this. To build: "make install" within a CYGWIN
   environment.

 - dynamically loaded plugins can be built with the MINGW or CYGWIN
   tools (but these two platforms cannot be mixed). Plug-ins built
   with MINGW are configured to link to the yorick.exe console
   applications. Tests indicate that these work as expected. Plug-ins
   built with MINGW are compatible with the yorick.exe built with the
   MSVC compiler.

 - several improvements/updates to the path handling functions
   (pathfun.i, yorick/pathfun.c and split_path() in std.i) to handle
   windows paths better.

 - added Y_OSTYPE, Y_PLATFORM global variables to identify OS as
   "windows" or "posix" and indicate compiler/architecture.

 - __LIMITATIONS OF THE NATIVE WINDOWS VERSION OF YORICK ON WIN64__
   Yorick's source code was designed to follow ANSI C standards for
   portability reasons. Its data types mirror the ANSI C types char,
   short, int and long; Yorick's largest native integer type is long.
   On modern 64-bit platforms long is usually a 64-bit integer;
   however, on Windows platforms (32-bit or 64-bit) the long type is
   defined as a 32-bit integer. To define a 64-bit integer on windows
   the "long long" type is needed. Yorick does not support the "long
   long" type natively.  This leads to several fundamental
   limitations: handling of large binary files and large array
   variables requiring more than 2 GB of memory; and, possible data
   loss when importing 64-bit integer data from binary data files
   generated on a different 64-bit platform.  Yorick's internal
   calculations of memory management and binary file operations use
   the long data type to compute buffer sizes and the like, which will
   limit such operations to sizes less than 2 GB; memory allocations
   will fail to create objects larger than 2 GB. For most use cases
   these limitations should not be an issue, but users should be aware
   of them. Use the CYGWIN version of Yorick or the WSL subsystem to
   get around these limitations.
   

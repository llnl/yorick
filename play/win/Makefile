# $Id: Makefile,v 1.1 2005-09-18 22:05:38 dhmunro Exp $
# for cygwin mingw

SHELL=/bin/sh
MAKE=make
include ../../Make.cfg

CFLAGS=$(COPTIONS) -I. -I..
COPTIONS=$(COPT) $(Y_CFLAGS)
LDOPTIONS=$(COPT) $(Y_LDFLAGS)
COPT=$(COPT_DEFAULT)

ifeq ($(Y_PLATFORM), i686-w64-mingw32)
# For 32-bit version compiled with MINGW use SETJMP/LONGJMP in SIGANSI.C
OBJS=dir.o files.o handler.o sigansi.o pathnm.o conterm.o timeu.o \
  timew.o usernm.o wpoll.o wdl.o wstdio.o cygapp.o cygmain.o \
  clips.o cursors.o ellipse.o feep.o getdc.o pals.o pcell.o pfill.o plines.o \
  points.o prect.o pscr.o ptext.o pwin.o wspawn.o wsock.o
else
# For 64-bit version or MSVC compiler use SEH exception handling in SIGSEH.C
OBJS=dir.o files.o handler.o sigseh.o pathnm.o conterm.o timeu.o \
  timew.o usernm.o wpoll.o wdl.o wstdio.o cygapp.o cygmain.o \
  clips.o cursors.o ellipse.o feep.o getdc.o pals.o pcell.o pfill.o plines.o \
  points.o prect.o pscr.o ptext.o pwin.o wspawn.o wsock.o
endif

all: libplay

../playwin.h: playwin.h
	rm -f ../playwin.h
	cp playwin.h ..

libplay: $(OBJS) ../playwin.h
	$(AR) rc ../libplay.a $(OBJS)
	$(RANLIB) ../libplay.a
	touch $@

config:
	echo DEFAULT_TGT=dll >> ../../Make.cfg
	echo DISTRIB_TGT='$$(DEFAULT_TGT)' >> ../../Make.cfg
	echo PLUG_UDL=-DPLUG_WDL >> ../../Make.cfg
	echo PLUG_SHARED=-shared >> ../../Make.cfg
	echo PLUG_SFX=.dll >> ../../Make.cfg
	echo X11LIB="-lgdi32 -luser32 -lws2_32" >> ../../Make.cfg

CLEANUP_LIST=cfg* config.0* fputest core* *.core a.out wdltest.??*
clean::
	rm -f *~ '#'* *.o *.a $(CLEANUP_LIST) libplay

distclean:: clean


PLUGEXT=../plugin.h

conterm.o: playw.h   ../play.h $(PLUGEXT)
cygapp.o: playw.h ../pstdlib.h   ../play.h $(PLUGEXT)
cygmain.o:
dir.o: config.h playw.h ../pstdio.h ../pstdlib.h   ../play.h $(PLUGEXT)
files.o: config.h playw.h ../pstdio.h ../pstdlib.h   ../play.h $(PLUGEXT)
handler.o: playw.h ../pstdlib.h   ../play.h $(PLUGEXT)
pathnm.o: playw.h ../pstdlib.h   ../play.h $(PLUGEXT)
sigansi.o: playw.h ../pstdlib.h   ../play.h $(PLUGEXT)

# The x86_64-mingw-w64-gcc compiler doesn't support __try, __except;
# need the clang compiler with -fms-extensions flag for sigseh.c
sigseh.o: playw.h ../pstdlib.h   ../play.h $(PLUGEXT)
	clang $(CFLAGS) -fms-extensions -c sigseh.c

timeu.o: ../play.h $(PLUGEXT)
timew.o: ../play.h $(PLUGEXT)
usernm.o: ../play.h ../pstdlib.h $(PLUGEXT)
wdl.o: config.h playw.h ../pstdlib.h   ../play.h $(PLUGEXT)
wpoll.o: playw.h ../pstdlib.h   ../play.h $(PLUGEXT)
wstdio.o: playw.h ../pstdlib.h   ../play.h $(PLUGEXT)
wspawn.o: playw.h ../pstdlib.h   ../play.h $(PLUGEXT)
wsock.o: playw.h ../pstdlib.h   ../play.h $(PLUGEXT)

clips: playw.h   ../play.h $(PLUGEXT)
cursors: playw.h   ../play.h $(PLUGEXT)
ellipse.o: playw.h   ../play.h $(PLUGEXT)
feep.o: playw.h   ../play.h $(PLUGEXT)
getdc.o: playw.h ../pstdlib.h   ../play.h $(PLUGEXT)
pals.o: playw.h ../pstdlib.h   ../play.h $(PLUGEXT)
pcell.o: playw.h   ../play.h $(PLUGEXT)
pfill.o: playw.h   ../play.h $(PLUGEXT)
plines.o: playw.h   ../play.h $(PLUGEXT)
points.o: playw.h   ../play.h $(PLUGEXT)
prect.o: playw.h   ../play.h $(PLUGEXT)
pscr.o: playw.h ../pstdlib.h   ../play.h $(PLUGEXT)
ptext.o: playw.h ../pstdlib.h   ../play.h $(PLUGEXT)
pwin.o: playw.h ../pstdlib.h   ../play.h $(PLUGEXT)

#	$(CC) $(CPPFLAGS) $(CFLAGS) $(D_UEVENT) -c uevent.c

# this is the DL config test used in config.sh
YORICK_EXE=./cfg
YORICK_DEF=wdltest.def
LDEXE_OPTS=$(LDOPTIONS) $(LDFLAGS) $(PLUG_EXPORT) -I.
CCSO_OPTS=$(CPPFLAGS) $(CFLAGS) $(PLUG_PIC)
LDSO_OPTS=$(LDOPTIONS) $(LDFLAGS) $(PLUG_SHARED)
wdltest: wdlmain.c wdltest.c Makefile
	$(CC) $(CPPFLAGS) $(CFLAGS) -c wdlmain.c
	$(CC) $(LDEXE_OPTS) -o cfg.exe wdlmain.o wdlmain.def
	$(CC) $(CCSO_OPTS) -c wdltest.c
	$(CC) $(LDSO_OPTS) -o wdltest$(PLUG_SFX) wdltest.o $(PLUG_DEF)
	./cfg

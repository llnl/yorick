@rem Compile yorick with MSBUILD tool
@setlocal
@echo off

@rem *** Edit this path to point to a current implementation of the MS build tools ***
set mssetupscript="C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvarsall.bat"

@rem Set platform (default is x64)
@set platform=""
@if /i "%1%"=="Win32" set platform=x86
@if /i "%1%"=="x86" set platform=x86
@if /i "%1%"=="Win64" set platform=x64
@if /i "%1%"=="x64" set platform=x64

:: Build acccording to platform and configuration
@if %platform%==x86 set pf=Win32
@if %platform%==x64 set pf=x64

@rem Set configuration (default is Release)
@set cfg=""
@if /i "%2%"=="D" set cfg=Debug
@if /i "%2%"=="Debug" set cfg=Debug
@if /i "%2%"=="R" set cfg=Release
@if /i "%2%"=="Release" set cfg=Release

@if %platform%=="" goto usage
@if %cfg%=="" goto usage

@rem Set target (default is Build, also possible is Clean, Rebuild)
set target=
@if "%3"=="" (set target=Build) else (set target=%3)

for /f "usebackq tokens=* delims=" %%i in (`echo %cd%`) do @set "wd=%%i"

@if /i "%target%" == "c" set target=Clean
@if /i "%target%" == "t" set target=test
@if /i "%target%" == "i" set target=install
@if /i "%target%" == "r" set target=relocate
@if /i "%target%" == "reloc" set target=relocate

echo target is %target%

@rem get working directory
for /f "usebackq tokens=* delims=" %%i in (`echo %cd%`) do @set "wd=%%i"
for /f "usebackq tokens=* delims=" %%i in (`echo %cd%`) do @set "bnm=%%~ni"
echo basename is %bnm%

if /i %bnm%==win (
  for %%i in (..\yorick, ..\play, ..\gist, ..\i) do if not exist "%%~i" echo Directory %%~i does not exist && exit /b 1
  cd ..
)
if /i %bnm%==yorick (
  for %%i in (yorick, play, gist, i) do if not exist "%%~i" echo Directory %%~i does not exist && exit /b 1
)

:: get the build directory path
for /f "usebackq tokens=* delims=" %%i in (`echo %cd%`) do @set "bdir=%%i"
for /f "usebackq tokens=*" %%i in (`echo %cd%`) do echo "current directory: %%i"

@rem see if we can find make.exe
for %%x in (make.exe) do @(set makex=%%~$PATH:x)

@rem Add the MSYS & CYGWIN path
if "%makex%"=="" set PATH=c:\msys64\usr\bin;c:\cygwin64\bin;%PATH%

for %%x in (make.exe) do @(set makex=%%~$PATH:x)
if "%makex%"=="" (
  echo Unable to find MAKE.EXE
) else (
  echo Found MAKE.EXE: %makex%
)

@if /i "%target%" == "test" (
 echo starting tests ...
 goto :test
)
@if /i "%target%" == "relocate" (
 echo making relocatable ...
 goto :reloc
)
@if /i "%target%" == "install" (
 echo starting install ...
 goto :install
)
@if /i "%target%" == "Build" (
 echo starting build ...
 goto :build
)
@if /i "%target%" == "Clean" (
 echo starting clean ...
 if not "%makex%"=="" make clean
 goto :build
)
goto :end

:build
@rem Set up MS Visual Studio build tools according to platform
if exist %mssetupscript% (
  @call %mssetupscript% %platform%
) else (
  echo Unable to find Microsoft's setup script VCVARSALL.BAT
  echo Expected path was: %mssetupscript%
  echo Please update line 6 of this script with the path to a current version.
  exit /b 1
)

cd win
msbuild /m yorick.sln /t:%target% /p:Platform=%pf% /p:Configuration=%cfg%
goto :end

:test
echo Working directory is %wd%
copy /y hex\hex.i .\i0
copy /y drat\drat.i .\i0
echo .\%pf%-%cfg%\yorick -batch testfull.i
.\%pf%-%cfg%\yorick -batch testfull.i
goto :end

:install
:reloc
echo Working directory is %wd%
echo copy /y win\Make.cfg-%pf% Make.cfg
copy /y win\Make.cfg-%pf% Make.cfg

if not "%makex%"=="" (
  echo Making yorapi.def ...
  cd yorick
  make yorapi.def
  cd ..
  echo Making docs ...
  copy /y hex\hex.i .\i0
  copy /y drat\drat.i .\i0
  copy /y .\%pf%-%cfg%\yorick.exe yorick\yorick.exe
  cd doc
  make docs
)

:: Install files in relocatable directory
cd ..
if exist relocate\ rmdir /q /s relocate
mkdir relocate
xcopy /y doc relocate\doc\
xcopy /y g relocate\g\
del prmtyp.h
xcopy /y i relocate\i\
xcopy /y i-start relocate\i-start\
xcopy /y i0 relocate\i0\
copy /y hex\ylmdec.i relocate\i
copy /y drat\dratt.i relocate\i
copy /y hex\hex.i relocate\i0
copy /y drat\drat.i relocate\i0
mkdir relocate\include
mkdir relocate\lib

copy /y play\*.h relocate\include\
copy /y play\win\playwin.h relocate\include\
copy /y play\win\config.h relocate\include\
copy /y gist\*.h relocate\include\
copy /y yorick\*.h relocate\include\

copy /y LICENSE.md relocate
copy /y Makedll relocate
copy /y Makeexe relocate
copy /y Makepkg relocate
copy /y win\Make.cfg-%pf% relocate\Make.cfg
if exist yorick\yorapi.def (
  copy /y yorick\yorapi.def relocate\lib\yorapi.def
) else (
  copy /y win\yorapi.def relocate\lib\yorapi.def
)

if exist %pf%-%cfg%\ (
:: Copying from %pf%-%cfg%
  mkdir relocate\bin
  copy /y %pf%-%cfg%\yorickw.exe relocate\bin\yorickw.exe
  copy /y %pf%-%cfg%\yorick.exe relocate\bin\yorick.exe
  copy /y %pf%-%cfg%\browser.exe relocate\bin\browser.exe
  copy /y %pf%-%cfg%\codger.exe relocate\lib\codger.exe
  copy /y %pf%-%cfg%\yorlib.lib relocate\lib\yorlib.lib
  copy /y %pf%-%cfg%\drat.lib relocate\lib\drat.lib
  copy /y %pf%-%cfg%\hex.lib relocate\lib\hex.lib
  copy /y win\%pf%\%cfg%\yorick\cygmain.obj relocate\lib\main.obj
  copy /y yorick\libdep.sh relocate\lib\
  copy /y yorick\install.sh relocate\lib\
  echo - > relocate\lib\install.grp
)

if not %target%==install goto :end

:: Move the relocatable into a platform-specific directory
if /i %pf%==x64 set Y_PLATFORM=x86_64-msvc-win64
if /i %pf%==Win32 set Y_PLATFORM=i686-msvc-win32
set YDIR=..\yorick-%Y_PLATFORM%
echo YDIR is %YDIR%
echo Current directory is %cd%
if exist %YDIR% rmdir /s /q %YDIR%
move /y relocate %YDIR%
endlocal

:: Undefine/revert back to initial state for
:end
cd %wd%

exit /b 0

:usage
echo:
echo Build Yorick with the Microsoft MSBUILD tool.
echo:
echo Syntax:
echo     %~nx0 [arch] [config] [target]
echo:
echo where :
echo     [arch]: x86 ^| Win32 ^| x64 ^| Win64
echo     [config]: Release ^| R ^| Debug ^| D
echo     [target] : {empty} ^| Build (default) ^| Clean ^| [ t ^| test] ^| [i ^| install]
echo:
echo targets :
echo     {empty}     : build [arch]-[config]
echo     t ^| test    : runs Yorick's test suite
echo     r ^| reloc   : generate relocatable installation in relocate\ subdirectory
echo     i ^| install : generates relocatable installation in ..\yorick-[machine]-msvc-[arch]
echo     c ^| clean   : runs the Clean target with the MSBUILD tool, also make clean if make command is in PATH
echo:
echo For example :
echo     %~nx0 x86 r
echo     %~nx0 x64 d test
echo     %~nx0 win32 r reloc
echo     %~nx0 x64 r install
echo:

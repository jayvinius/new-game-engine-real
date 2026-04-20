@echo off
setlocal

set LUAU_COMMIT=4ca11dbc3b31ddf27ee8ec1ab6c036676de9f240
set LUAU_REPO_URL=https://github.com/luau-lang/luau.git
set SCRIPT_DIR=%~dp0
if "%SCRIPT_DIR:~-1%"=="\" set SCRIPT_DIR=%SCRIPT_DIR:~0,-1%
set UPSTREAM_DIR=%SCRIPT_DIR%\upstream
set BUILD_ROOT=%SCRIPT_DIR%\build\wasm

if not exist "%UPSTREAM_DIR%\.git" git clone %LUAU_REPO_URL% "%UPSTREAM_DIR%"
if errorlevel 1 exit /b 1

git -C "%UPSTREAM_DIR%" fetch --depth 1 origin %LUAU_COMMIT%
if errorlevel 1 exit /b 1

git -C "%UPSTREAM_DIR%" checkout --force --detach %LUAU_COMMIT%
if errorlevel 1 exit /b 1

call :build_config Debug debug
if errorlevel 1 exit /b 1

call :build_config Release release
if errorlevel 1 exit /b 1

exit /b 0

:build_config
set CONFIG=%~1
set CONFIG_DIR=%~2
set BUILD_DIR=%BUILD_ROOT%\%CONFIG_DIR%
set OUT_DIR=%SCRIPT_DIR%\lib\wasm\%CONFIG_DIR%

emcmake cmake -S "%UPSTREAM_DIR%" -B "%BUILD_DIR%" -G "NMake Makefiles" -DCMAKE_BUILD_TYPE=%CONFIG% -DLUAU_BUILD_CLI=OFF -DLUAU_BUILD_TESTS=OFF -DLUAU_WERROR=OFF
if errorlevel 1 exit /b 1

cmake --build "%BUILD_DIR%" --target Luau.Compiler Luau.VM --config %CONFIG%
if errorlevel 1 exit /b 1

if not exist "%OUT_DIR%" mkdir "%OUT_DIR%"
copy /y "%BUILD_DIR%\libLuau.Compiler.a" "%OUT_DIR%\libLuau.Compiler.a" >nul
copy /y "%BUILD_DIR%\libLuau.Ast.a" "%OUT_DIR%\libLuau.Ast.a" >nul
copy /y "%BUILD_DIR%\libLuau.Common.a" "%OUT_DIR%\libLuau.Common.a" >nul
copy /y "%BUILD_DIR%\libLuau.VM.a" "%OUT_DIR%\libLuau.VM.a" >nul

if /I "%CONFIG%"=="Debug" (
	set WRAPPER_FLAGS=-g
) else (
	set WRAPPER_FLAGS=-O2 -DNDEBUG
)

em++ -std=c++17 %WRAPPER_FLAGS% -I "%UPSTREAM_DIR%\VM\include" -I "%UPSTREAM_DIR%\Compiler\include" -c "%SCRIPT_DIR%\odin_luau.cpp" -o "%BUILD_DIR%\odin_luau.o"
if errorlevel 1 exit /b 1

emar rcs "%OUT_DIR%\libodin_luau.a" "%BUILD_DIR%\odin_luau.o"
if errorlevel 1 exit /b 1

exit /b 0

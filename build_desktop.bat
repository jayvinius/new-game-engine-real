@echo off

echo Building shaders...
sokol-shdc\win32\sokol-shdc -i source/shader.glsl -o source/shader.odin -l glsl300es:hlsl4:metal_macos:glsl430 -f sokol_odin
IF %ERRORLEVEL% NEQ 0 exit /b 1

set OUT_DIR=build\desktop
if not exist %OUT_DIR% mkdir %OUT_DIR%

echo Building Luau libs...
call source\luau\build_clibs_windows.cmd
IF %ERRORLEVEL% NEQ 0 exit /b 1

odin build source -vet -strict-style -out:%OUT_DIR%\game_desktop.exe -debug
IF %ERRORLEVEL% NEQ 0 exit /b 1

xcopy /y /e /i assets %OUT_DIR%\assets >nul
IF %ERRORLEVEL% NEQ 0 exit /b 1

echo Desktop build created in %OUT_DIR%

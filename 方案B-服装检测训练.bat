
@echo off
echo ============================================================
echo     Plan B - YOLO Clothing Detection Training
echo ============================================================
echo.
echo What do you want to do?
echo.
echo   1. Run quick start wizard
echo   2. Check dataset status
echo   3. Open guide document
echo   4. Try LLM solution first (RECOMMENDED, ready now)
echo.
echo ============================================================
echo.
set /p choice="Enter your choice (1/2/3/4, default 4): "

if "%choice%"=="" set choice=4

if "%choice%"=="1" goto wizard
if "%choice%"=="2" goto check
if "%choice%"=="3" goto guide
goto llm

:wizard
echo.
python scripts/方案B快速开始.py
goto end

:check
echo.
python scripts/train_clothing_improved.py --mode check
goto end

:guide
echo.
echo Opening guide document...
start 服装检测方案2实战指南.md
goto end

:llm
echo.
echo ============================================================
echo     Great idea! Starting LLM solution NOW
echo ============================================================
echo.
python -m streamlit run scripts/app_agent.py --server.port 8501
goto end

:end
echo.
pause

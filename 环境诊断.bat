@echo off
chcp 65001 >nul
color 0B
cls

echo.
echo ================================================================
echo                    环境诊断工具
echo ================================================================
echo.

echo 本工具将帮助你检查为什么启动脚本会闪退。
echo.
pause

cls
echo.
echo ================================================================
echo 步骤 1: 检查 Python
echo ================================================================
echo.

python --version
if %errorlevel% neq 0 (
    color 0C
    echo.
    echo [X] Python 未安装或未添加到 PATH！
    echo.
    echo 请按以下步骤安装 Python:
    echo   1. 访问: https://www.python.org/downloads/
    echo   2. 下载最新版 Python
    echo   3. 安装时务必勾选 "Add Python to PATH"
    echo   4. 安装完成后，重启电脑
    echo   5. 重新运行此脚本
    echo.
    pause
    exit /b 1
) else (
    color 0A
    echo [√] Python 已正确安装！
)
echo.
pause

cls
echo.
echo ================================================================
echo 步骤 2: 检查 pip
echo ================================================================
echo.

pip --version
if %errorlevel% neq 0 (
    color 0C
    echo.
    echo [X] pip 未安装！
    echo.
    echo 请尝试重新安装 Python，并勾选 "pip" 组件。
    echo.
    pause
    exit /b 1
) else (
    color 0A
    echo [√] pip 已正确安装！
)
echo.
pause

cls
echo.
echo ================================================================
echo 步骤 3: 检查 Ollama
echo ================================================================
echo.

where ollama
if %errorlevel% neq 0 (
    color 0E
    echo.
    echo [!] Ollama 未安装！
    echo.
    echo 请按以下步骤安装 Ollama:
    echo   1. 访问: https://ollama.com/download/windows
    echo   2. 下载 OllamaSetup.exe
    echo   3. 安装完成后，重新运行此脚本
    echo.
    pause
    exit /b 1
) else (
    color 0A
    echo [√] Ollama 已安装！
)
echo.
pause

cls
echo.
echo ================================================================
echo 步骤 4: 检查 Ollama 服务
echo ================================================================
echo.

echo 正在检查 Ollama 服务...
curl -s http://localhost:11434/api/tags >nul 2>&1
if %errorlevel% neq 0 (
    color 0E
    echo.
    echo [!] Ollama 服务未运行！
    echo.
    echo 正在尝试启动 Ollama 服务...
    start /B ollama serve
    timeout /t 5 >nul
    
    curl -s http://localhost:11434/api/tags >nul 2>&1
    if %errorlevel% neq 0 (
        color 0C
        echo.
        echo [X] Ollama 服务启动失败！
        echo.
        echo 请手动启动 Ollama:
        echo   1. 打开新的命令行窗口（Win + R → cmd）
        echo   2. 输入: ollama serve
        echo   3. 保持此窗口打开
        echo   4. 回到此窗口，按任意键继续
        echo.
        pause
    ) else (
        color 0A
        echo [√] Ollama 服务已启动！
    )
) else (
    color 0A
    echo [√] Ollama 服务正在运行！
)
echo.
pause

cls
echo.
echo ================================================================
echo 步骤 5: 检查 AI 模型
echo ================================================================
echo.

ollama list | find "qwen2.5-vl:7b-instruct-q4_0"
if %errorlevel% neq 0 (
    color 0E
    echo.
    echo [!] AI 模型未安装！
    echo.
    echo 是否需要现在下载模型？（约 4.7GB，需要 5-15 分钟）
    echo.
    set /p answer=输入 Y 继续，输入 N 跳过: 
    if /i "%answer%"=="Y" (
        echo.
        echo 正在下载模型，请耐心等待...
        ollama pull qwen2.5-vl:7b-instruct-q4_0
        
        if %errorlevel% neq 0 (
            color 0C
            echo.
            echo [X] 模型下载失败！
            echo.
            pause
            exit /b 1
        )
        
        color 0A
        echo.
        echo [√] 模型下载完成！
    ) else (
        echo.
        echo [!] 跳过模型下载，应用可能无法运行
    )
) else (
    color 0A
    echo [√] AI 模型已安装！
)
echo.
pause

cls
color 0A
echo.
echo ================================================================
echo                    所有检查完成！
echo ================================================================
echo.
echo [√] Python 已安装
echo [√] pip 已安装
echo [√] Ollama 已安装
echo [√] Ollama 服务正在运行
echo.
echo 现在你可以:
echo   1. 双击 scripts\run_fixed.bat 启动应用
echo   2. 或者手动运行以下命令:
echo.
echo      cd scripts
echo      streamlit run app.py
echo.
echo 按任意键退出...
pause >nul

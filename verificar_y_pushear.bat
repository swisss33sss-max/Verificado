@echo off
cd /d "C:\Users\hesalinas\Desktop\Aplicaciones\Verificado-main (1)\Verificado-main"
echo.
echo ============================================
echo VERIFICACION Y PUSH A GITHUB
echo ============================================
echo.

echo [1/5] Estado actual del repositorio:
echo.
git status
echo.
echo.

echo [2/5] Archivos en el directorio local:
echo.
dir /b *.md *.json *.txt
echo.
echo.

echo [3/5] Agregando archivos faltantes...
echo.
git add DIAGRAMA_ALMACENAMIENTO.txt
git add README_GITHUB.md
git add RESUMEN_IMPLEMENTACION.md
git add equipos.json
git add estaciones.json
git add push_to_github.bat
git add verificar_y_pushear.bat
echo.

echo [4/5] Creando commit si hay cambios...
echo.
git commit -m "Agregar archivos faltantes: DIAGRAMA, README_GITHUB, RESUMEN, JSONs"
echo.
echo.

echo [5/5] Haciendo push a GitHub...
echo.
git push origin main
echo.
echo.

echo ============================================
echo VERIFICACION FINAL
echo ============================================
echo.
git log --oneline -3
echo.
echo.
echo ============================================
echo COMPLETADO
echo ============================================
pause

@echo off
REM سكريبت لتشغيل الاختبارات على Windows

cd /d "%~dp0.."

echo ================================
echo 🧪 تشغيل اختبارات E2E
echo ================================
echo.

REM تثبيت المكتبات المطلوبة للاختبار
echo 📦 تثبيت مكتبات الاختبار...
pip install -r requirements-test.txt

echo.
echo 🚀 تشغيل الاختبارات...
echo.

REM تشغيل الاختبارات مع التقارير
python -m pytest tests\ -v --tb=short -ra --html=test_report.html --self-contained-html

echo.
echo ✅ انتهت الاختبارات!
echo 📊 يمكنك فتح test_report.html لعرض التقرير
pause

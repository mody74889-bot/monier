#!/bin/bash
# سكريبت لتشغيل الاختبارات على Linux/macOS

cd "$(dirname "$0")/.."

echo "================================"
echo "🧪 تشغيل اختبارات E2E"
echo "================================"
echo ""

# تثبيت المكتبات المطلوبة للاختبار
echo "📦 تثبيت مكتبات الاختبار..."
pip install -r requirements-test.txt

echo ""
echo "🚀 تشغيل الاختبارات..."
echo ""

# تشغيل الاختبارات مع التقارير
python -m pytest tests/ -v --tb=short -ra --color=yes --html=test_report.html --self-contained-html

echo ""
echo "✅ انتهت الاختبارات!"
echo "📊 يمكنك فتح test_report.html لعرض التقرير"

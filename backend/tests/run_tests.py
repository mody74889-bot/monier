#!/usr/bin/env python
"""
سكريبت لتشغيل جميع اختبارات E2E للـ Backend
"""

import subprocess
import sys
from pathlib import Path

def run_tests():
    """تشغيل جميع الاختبارات مع التقارير"""
    
    print("=" * 80)
    print("🧪 اختبارات E2E للـ Backend - الكينج")
    print("=" * 80)
    print()
    
    # الحصول على مسار مجلد الاختبارات
    test_dir = Path(__file__).parent
    
    # تشغيل الاختبارات مع تقارير مفصلة
    cmd = [
        sys.executable,
        "-m",
        "pytest",
        str(test_dir),
        "-v",  # verbose
        "--tb=short",  # traceback قصير
        "-ra",  # ملخص النتائج
        "--color=yes",  # ألوان
        "--html=test_report.html",  # تقرير HTML
        "--self-contained-html",
    ]
    
    try:
        result = subprocess.run(cmd, cwd=test_dir.parent)
        
        print()
        print("=" * 80)
        if result.returncode == 0:
            print("✅ جميع الاختبارات نجحت!")
        else:
            print("❌ بعض الاختبارات فشلت")
        print("=" * 80)
        
        return result.returncode
        
    except Exception as e:
        print(f"❌ خطأ في تشغيل الاختبارات: {e}")
        return 1


def run_coverage():
    """تشغيل الاختبارات مع تقرير التغطية"""
    
    print()
    print("=" * 80)
    print("📊 تقرير التغطية - Coverage Report")
    print("=" * 80)
    print()
    
    test_dir = Path(__file__).parent
    
    cmd = [
        sys.executable,
        "-m",
        "pytest",
        str(test_dir),
        "--cov=app",
        "--cov-report=html",
        "--cov-report=term-missing",
        "-v",
    ]
    
    try:
        result = subprocess.run(cmd, cwd=test_dir.parent)
        return result.returncode
    except Exception as e:
        print(f"❌ خطأ في قياس التغطية: {e}")
        return 1


if __name__ == "__main__":
    import argparse
    
    parser = argparse.ArgumentParser(description="تشغيل اختبارات E2E")
    parser.add_argument(
        "--coverage",
        action="store_true",
        help="قياس التغطية (coverage)"
    )
    parser.add_argument(
        "--fast",
        action="store_true",
        help="تشغيل سريع بدون تقارير"
    )
    
    args = parser.parse_args()
    
    if args.coverage:
        exit_code = run_coverage()
    elif args.fast:
        # تشغيل سريع
        test_dir = Path(__file__).parent
        cmd = [sys.executable, "-m", "pytest", str(test_dir), "-q"]
        result = subprocess.run(cmd, cwd=test_dir.parent)
        exit_code = result.returncode
    else:
        exit_code = run_tests()
    
    sys.exit(exit_code)

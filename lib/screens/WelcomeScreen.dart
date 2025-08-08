// استيراد المكتبات والملفات المطلوبة
import 'package:flutter/material.dart'; // مكتبة واجهة المستخدم الأساسية
import 'package:doctime/screens/LoginScreen.dart'; // شاشة تسجيل الدخول
import 'package:doctime/screens/SignUpScreen.dart'; // شاشة التسجيل

// تعريف كلاس WelcomeScreen كـ StatelessWidget (لا تحتاج لإدارة حالة)
class WelcomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack( // ترتيب العناصر فوق بعضها
        children: [
          // خلفية الشاشة (صورة مع شفافية)
          Opacity(
            opacity: 0.3, // شفافية 30%
            child: Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("img/3.png"), // مسار الصورة
                  fit: BoxFit.cover, // تغطية كاملة للمساحة
                ),
              ),
            ),
          ),
          // محتوى الشاشة الرئيسي
          Center(
            child: SingleChildScrollView( // محتوى قابل للتمرير
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center, // توسيط عمودي
                children: [
                  // شعار التطبيق
                  Image.asset(
                    'img/7.png', // مسار صورة الشعار
                    width: 200, // عرض الصورة
                    height: 200, // ارتفاع الصورة
                  ),
                  SizedBox(height: 20), // مسافة فارغة

                  // بطاقة الترحيب
                  Container(
                    width: MediaQuery.of(context).size.width * 0.8, // عرض 80% من الشاشة
                    padding: EdgeInsets.all(25), // هامش داخلي
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9), // لون أبيض مع شفافية
                      borderRadius: BorderRadius.circular(25), // زوايا دائرية
                      boxShadow: [ // ظل للبطاقة
                        BoxShadow(
                          color: const Color.fromARGB(255, 0, 121, 107).withOpacity(0.80),
                          spreadRadius: 5, // انتشار الظل
                          blurRadius: 10, // ضبابية الظل
                          offset: Offset(0, 5), // إزاحة الظل
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // عنوان الترحيب
                        Text(
                          "Welcome to Doctime",
                          style: TextStyle(
                            fontSize: 28, // حجم الخط
                            fontWeight: FontWeight.bold, // خط عريض
                            color: Colors.teal.shade700, // لون تركوازي
                          ),
                        ),
                        SizedBox(height: 10), // مسافة فارغة صغيرة

                        // وصف التطبيق
                        Text(
                          "Your health, our priority. Book appointments with ease.",
                          textAlign: TextAlign.center, // توسيط النص
                          style: TextStyle(
                            fontSize: 16, // حجم الخط
                            color: Colors.grey[700], // لون رمادي داكن
                          ),
                        ),
                        SizedBox(height: 40), // مسافة فارغة كبيرة

                        // زر التسجيل
                        ElevatedButton(
                          onPressed: () { // عند النقر على الزر
                            Navigator.push( // الانتقال لشاشة التسجيل
                              context,
                              MaterialPageRoute(builder: (context) => SignUpScreen()),
                            );
                          },
                          child: Text(
                            "Sign Up", // نص الزر
                            style: TextStyle(fontSize: 18), // حجم الخط
                          ),
                          style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white, // لون النص
                            backgroundColor: Colors.teal.shade700, // لون الخلفية
                            padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15), // هامش داخلي
                            shape: RoundedRectangleBorder( // شكل الزر
                              borderRadius: BorderRadius.circular(30), // زوايا دائرية
                            ),
                          ),
                        ),
                        SizedBox(height: 20), // مسافة فارغة

                        // زر تسجيل الدخول
                        OutlinedButton(
                          onPressed: () { // عند النقر على الزر
                            Navigator.push( // الانتقال لشاشة تسجيل الدخول
                              context,
                              MaterialPageRoute(builder: (context) => LoginScreen()),
                            );
                          },
                          child: Text(
                            "Login", // نص الزر
                            style: TextStyle(
                              fontSize: 18, // حجم الخط
                              color: Colors.teal.shade700, // لون تركوازي
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Color.fromARGB(255, 31, 31, 31)), // لون الحدود
                            padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15), // هامش داخلي
                            shape: RoundedRectangleBorder( // شكل الزر
                              borderRadius: BorderRadius.circular(30), // زوايا دائرية
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
// استيراد المكتبات والملفات المطلوبة
import 'package:doctime/model/DatabaseHelper.dart'; // للتعامل مع قاعدة البيانات
import 'package:flutter/material.dart'; // مكتبة واجهة المستخدم الأساسية
import 'package:doctime/screens/HomeScreen.dart'; // الصفحة الرئيسية
import 'package:shared_preferences/shared_preferences.dart'; // لحفظ بيانات الجلسة

// تعريف كلاس SignUpScreen كـ StatefulWidget لأنها تحتاج لإدارة حالة
class SignUpScreen extends StatefulWidget {
  @override
  _SignUpScreenState createState() => _SignUpScreenState(); // إنشاء الحالة
}

// كلاس حالة SignUpScreen
class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>(); // مفتاح للتحكم في نموذج التسجيل
  final _usernameController = TextEditingController(); // تحكم في حقل اسم المستخدم
  final _emailController = TextEditingController(); // تحكم في حقل البريد الإلكتروني
  final _passwordController = TextEditingController(); // تحكم في حقل كلمة المرور
  bool _obscurePassword = true; // هل كلمة المرور مخفية؟ (افتراضيًا نعم)

  // دالة تسجيل المستخدم
  void _signUp() async {
    if (_formKey.currentState!.validate()) { // إذا كان النموذج صالحًا
      DatabaseHelper dbHelper = DatabaseHelper(); // إنشاء مثيل للمساعد

      // جلب جميع المستخدمين من قاعدة البيانات
      List<Map<String, dynamic>> users = await dbHelper.getUsers();

      // التحقق من وجود مستخدم بنفس الاسم
      bool userExists = users.any((user) => user['username'] == _usernameController.text);

      if (userExists) { // إذا كان اسم المستخدم موجود بالفعل
        // عرض رسالة خطأ
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Username already exists')),
        );
      } else { // إذا كان اسم المستخدم متاحًا
        // إدراج مستخدم جديد في قاعدة البيانات
        // في دالة _signUp:
        await dbHelper.insertUser({
          'username': _usernameController.text,
          'email': _emailController.text,
          'password': _passwordController.text,
        });

// جلب معرف المستخدم بعد الإدراج
        List<Map<String, dynamic>> users = await dbHelper.getUsers();
        Map<String, dynamic> newUser = users.firstWhere(
                (user) => user['username'] == _usernameController.text
        );

// حفظ بيانات المستخدم
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('loggedInUsername', newUser['username']);
        await prefs.setString('loggedInEmail', newUser['email']);
        await prefs.setInt('loggedInUserId', newUser['id']); // إضافة هذا السطر
        // عرض رسالة نجاح
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Account created successfully')),
        );

        // الانتقال للصفحة الرئيسية واستبدال الشاشة الحالية
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sign Up'), // عنوان الشاشة
        backgroundColor: Colors.transparent, // شفافية الخلفية
        elevation: 0, // بدون ظل
      ),
      extendBodyBehindAppBar: true, // توسيع الجسم خلف شريط التطبيق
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
                  // بطاقة النموذج
                  Container(
                    width: MediaQuery.of(context).size.width * 0.9, // عرض 90% من الشاشة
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
                    child: Form( // نموذج التسجيل
                      key: _formKey, // ربط مفتاح النموذج
                      child: Column(
                        children: [
                          // عنوان النموذج
                          Text(
                            "Sign Up",
                            style: TextStyle(
                              fontSize: 28, // حجم الخط
                              fontWeight: FontWeight.bold, // خط عريض
                              color: Colors.teal.shade700, // لون تركوازي
                            ),
                          ),
                          SizedBox(height: 20), // مسافة فارغة

                          // حقل إدخال اسم المستخدم
                          TextFormField(
                            controller: _usernameController, // متحكم النص
                            decoration: InputDecoration(
                              labelText: 'Username', // نص التسمية
                              border: OutlineInputBorder( // حدود مربعة
                                borderRadius: BorderRadius.circular(10), // زوايا دائرية
                              ),
                              prefixIcon: Icon(Icons.person, color: Colors.teal.shade700), // أيقونة
                            ),
                            validator: (value) { // دالة التحقق من الصحة
                              if (value == null || value.isEmpty) {
                                return 'Please enter your username'; // رسالة خطأ
                              }
                              return null; // إذا كان الحقل صالحًا
                            },
                          ),
                          SizedBox(height: 20), // مسافة فارغة

                          // حقل إدخال البريد الإلكتروني
                          TextFormField(
                            controller: _emailController, // متحكم النص
                            decoration: InputDecoration(
                              labelText: 'Email', // نص التسمية
                              border: OutlineInputBorder( // حدود مربعة
                                borderRadius: BorderRadius.circular(10), // زوايا دائرية
                              ),
                              hintText: 'example@gmail.com', // نص تلميح
                              prefixIcon: Icon(Icons.email, color: Colors.teal.shade700), // أيقونة
                            ),
                            validator: (value) { // دالة التحقق من الصحة
                              if (value == null || value.isEmpty) {
                                return 'Please enter your email'; // رسالة خطأ إذا فارغ
                              }
                              if (!value.endsWith('@gmail.com')) {
                                return 'Email must end with @gmail.com'; // يجب أن ينتهي بـ @gmail.com
                              }
                              return null; // إذا كان الحقل صالحًا
                            },
                          ),
                          SizedBox(height: 10), // مسافة فارغة صغيرة

                          // نص توجيهي لتنسيق البريد الإلكتروني
                          Text(
                            'Please enter a valid Gmail address (e.g., example@gmail.com)',
                            style: TextStyle(
                              color: Colors.grey, // لون رمادي
                              fontSize: 12, // حجم خط صغير
                            ),
                          ),
                          SizedBox(height: 20), // مسافة فارغة

                          // حقل إدخال كلمة المرور
                          TextFormField(
                            controller: _passwordController, // متحكم النص
                            decoration: InputDecoration(
                              labelText: 'Password', // نص التسمية
                              border: OutlineInputBorder( // حدود مربعة
                                borderRadius: BorderRadius.circular(10), // زوايا دائرية
                              ),
                              hintText: 'Password must include letters & numbers', // نص تلميح
                              prefixIcon: Icon(Icons.lock, color: Colors.teal.shade700), // أيقونة القفل
                              suffixIcon: IconButton( // أيقونة عرض/إخفاء كلمة المرور
                                icon: Icon(_obscurePassword
                                    ? Icons.visibility // أيقونة العين المفتوحة
                                    : Icons.visibility_off), // أيقونة العين المغلقة
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword; // تبديل الحالة
                                  });
                                },
                              ),
                            ),
                            obscureText: _obscurePassword, // إخفاء النص إذا كان true
                            validator: (value) { // دالة التحقق من صحة كلمة المرور
                              if (value == null || value.isEmpty) {
                                return 'Please enter your password'; // رسالة خطأ إذا فارغ
                              }
                              // تحقق من أن كلمة المرور تحتوي على أحرف كبيرة وصغيرة وأرقام
                              if (!RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).+$').hasMatch(value)) {
                                return 'Password must contain uppercase, lowercase, and numbers';
                              }
                              return null; // إذا كانت صالحة
                            },
                          ),
                          SizedBox(height: 10), // مسافة فارغة صغيرة

                          // نص توجيهي لمتطلبات كلمة المرور
                          Text(
                            'Password must contain at least one uppercase letter, one lowercase letter, and one number',
                            style: TextStyle(
                              color: Colors.grey, // لون رمادي
                              fontSize: 12, // حجم خط صغير
                            ),
                          ),
                          SizedBox(height: 20), // مسافة فارغة

                          // زر التسجيل
                          ElevatedButton(
                            onPressed: _signUp, // استدعاء دالة التسجيل عند النقر
                            child: Text(
                              'Sign Up', // نص الزر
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
                        ],
                      ),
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
// استيراد المكتبات والملفات المطلوبة
import 'package:doctime/screens/AdminScreen.dart'; // شاشة الأدمن
import 'package:doctime/model/DatabaseHelper.dart'; // للتعامل مع قاعدة البيانات
import 'package:flutter/material.dart'; // مكتبة واجهة المستخدم الأساسية
import 'package:shared_preferences/shared_preferences.dart'; // لحفظ بيانات الجلسة
import 'package:doctime/screens/SignUpScreen.dart'; // شاشة التسجيل
import 'package:doctime/screens/HomeScreen.dart'; // الصفحة الرئيسية

// تعريف كلاس LoginScreen كـ StatefulWidget لأنها تحتاج لإدارة حالة
class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState(); // إنشاء الحالة
}

// كلاس حالة LoginScreen
class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>(); // مفتاح للتحكم في حالة النموذج
  final _usernameController = TextEditingController(); // تحكم في حقل اسم المستخدم
  final _passwordController = TextEditingController(); // تحكم في حقل كلمة المرور
  bool _obscurePassword = true; // هل كلمة المرور مخفية؟ (افتراضيًا نعم)

  // دالة تسجيل الدخول
  void _login() async {
    if (_formKey.currentState!.validate()) { // إذا كان النموذج صالحًا
      DatabaseHelper dbHelper = DatabaseHelper(); // إنشاء مثيل للمساعد

      // التحقق من بيانات الأدمن أولاً
      bool isAdmin = await dbHelper.checkAdminCredentials(
        _usernameController.text, // اسم المستخدم المدخل
        _passwordController.text, // كلمة المرور المدخلة
      );

      if (isAdmin) { // إذا كان المستخدم أدمن
        // الانتقال لشاشة الأدمن واستبدال الشاشة الحالية
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => AdminScreen()),
        );
      } else { // إذا لم يكن أدمن
        // جلب جميع المستخدمين من قاعدة البيانات
        List<Map<String, dynamic>> users = await dbHelper.getUsers();

        // التحقق من وجود مستخدم بهذه البيانات
        bool userExists = users.any((user) =>
        user['username'] == _usernameController.text &&
            user['password'] == _passwordController.text);

        // في دالة _login:
        if (userExists) {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setBool('isLoggedIn', true);

          // حفظ بيانات المستخدم
          Map<String, dynamic> user = users.firstWhere(
                  (user) => user['username'] == _usernameController.text
          );
          await prefs.setString('loggedInUsername', user['username']);
          await prefs.setString('loggedInEmail', user['email']);
          await prefs.setInt('loggedInUserId', user['id']); // إضافة هذا السطر

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => HomeScreen()),
          );
        }else { // إذا لم توجد بيانات مطابقة
          // عرض رسالة خطأ
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Invalid username or password')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Login'), // عنوان الشاشة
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
                    child: Form( // نموذج تسجيل الدخول
                      key: _formKey, // ربط مفتاح النموذج
                      child: Column(
                        children: [
                          // عنوان النموذج
                          Text(
                            "Login",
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

                          // زر تسجيل الدخول
                          ElevatedButton(
                            onPressed: _login, // استدعاء دالة تسجيل الدخول عند النقر
                            child: Text(
                              'Login', // نص الزر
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
                          SizedBox(height: 10), // مسافة فارغة صغيرة

                          // رابط الانتقال لصفحة التسجيل
                          TextButton(
                            onPressed: () {
                              // الانتقال لشاشة التسجيل
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => SignUpScreen()),
                              );
                            },
                            child: Text(
                              'Don\'t have an account? Sign up', // نص الرابط
                              style: TextStyle(
                                color: Color.fromARGB(255, 34, 34, 34), // لون داكن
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
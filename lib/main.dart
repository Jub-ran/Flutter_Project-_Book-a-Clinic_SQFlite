// استيراد جميع الشاشات والمكتبات المطلوبة
import 'package:doctime/screens/AdminScreen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:doctime/screens/WelcomeScreen.dart';
import 'package:doctime/screens/LoginScreen.dart';
import 'package:doctime/screens/SignUpScreen.dart';
import 'package:doctime/screens/HomeScreen.dart';

// الدالة الرئيسية التي تُنفذ عند بدء التشغيل
void main() async {
  // تهيئة Flutter قبل تنفيذ أي كود
  WidgetsFlutterBinding.ensureInitialized();

  // جلب بيانات SharedPreferences (التخزين المحلي)
  SharedPreferences prefs = await SharedPreferences.getInstance();

  // جلب جميع بيانات حالة المستخدم
  bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  String? loggedInUsername = prefs.getString('loggedInUsername');
  int? loggedInUserId = prefs.getInt('loggedInUserId'); // الجديد: معرف المستخدم

  // تشغيل التطبيق مع تمرير جميع البيانات
  runApp(DoctimeApp(
    isLoggedIn: isLoggedIn,
    loggedInUsername: loggedInUsername,
    loggedInUserId: loggedInUserId,
  ));
}

// الفئة الرئيسية للتطبيق
class DoctimeApp extends StatelessWidget {
  final bool isLoggedIn;
  final String? loggedInUsername;
  final int? loggedInUserId; // الجديد: معرف المستخدم

  // Constructor يأخذ جميع المعاملات المطلوبة
  const DoctimeApp({
    required this.isLoggedIn,
    this.loggedInUsername,
    this.loggedInUserId,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Doctime',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Poppins',
      ),

      // تحديد الصفحة الرئيسية بناءً على حالة تسجيل الدخول
      home: isLoggedIn
          ? (loggedInUsername != null && loggedInUsername == 'gubran'
          ? AdminScreen() // إذا كان أدمن
          : HomeScreen()) // إذا كان مستخدم عادي
          : WelcomeScreen(), // إذا لم يكن مسجل الدخول

      // تعريف routes للتنقل بين الصفحات
      routes: {
        '/login': (context) => LoginScreen(),
        '/signup': (context) => SignUpScreen(),
        '/home': (context) => HomeScreen(),
        '/admin': (context) => AdminScreen(),
      },

      // حفظ بيانات المستخدم في context للوصول السريع
      builder: (context, child) {
        return InheritedUserData(
          userId: loggedInUserId,
          username: loggedInUsername,
          child: child!,
        );
      },
    );
  }
}

// كلاس مساعد لحفظ بيانات المستخدم في شجرة الـ Widgets
class InheritedUserData extends InheritedWidget {
  final int? userId;
  final String? username;

  const InheritedUserData({
    required this.userId,
    required this.username,
    required Widget child,
    Key? key,
  }) : super(key: key, child: child);

  // دالة للوصول السهل للبيانات من أي مكان في التطبيق
  static InheritedUserData? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<InheritedUserData>();
  }

  @override
  bool updateShouldNotify(InheritedUserData oldWidget) {
    return userId != oldWidget.userId || username != oldWidget.username;
  }
}
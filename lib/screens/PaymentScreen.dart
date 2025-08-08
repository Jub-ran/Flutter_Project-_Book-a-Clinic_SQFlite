import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'package:doctime/model/DatabaseHelper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PaymentScreen extends StatefulWidget {
  final Map<String, dynamic> bookingDetails;
  final Map<String, dynamic> doctor;

  const PaymentScreen({
    Key? key,
    required this.bookingDetails,
    required this.doctor,
  }) : super(key: key);

  @override
  _PaymentScreenState createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedPaymentMethod = 'kareemi';
  final _transactionIdController = TextEditingController();
  bool _isLoading = false;
  bool _isVerifying = false;
  int _verificationSeconds = 5;
  Timer? _verificationTimer;

  final Map<String, dynamic> _paymentMethods = {
    'kareemi': {
      'name': 'كريمي',
      'icon': Icons.account_balance_wallet,
      'color': Colors.orange,
      'account': '457000',
    },
    'jawali': {
      'name': 'جوالي',
      'icon': Icons.phone_android,
      'color': Colors.green,
      'account': '776453054',
    },
    'onecash': {
      'name': 'ون كاش',
      'icon': Icons.money,
      'color': Colors.blue,
      'account': '776453054',
    },
    'fuloosak': {
      'name': 'فلوسك',
      'icon': Icons.credit_card,
      'color': Colors.purple,
      'account': '776453054',
    },
  };

  @override
  void initState() {
    super.initState();
    _initializeBookingDetails();
  }

  void _initializeBookingDetails() {
    final appointment = _calculateAppointmentDate();
    widget.bookingDetails['date'] = appointment['date'];
    widget.bookingDetails['day'] = appointment['day'];
    widget.bookingDetails['price'] = widget.doctor['price'] ?? 0.0;
  }

  Map<String, String> _calculateAppointmentDate() {
    final now = DateTime.now();
    final doctorAvailableDays = widget.doctor['available'] as List<String>;

    final dayNames = {
      'Sun': 'الأحد',
      'Mon': 'الإثنين',
      'Tue': 'الثلاثاء',
      'Wed': 'الأربعاء',
      'Thu': 'الخميس',
      'Fri': 'الجمعة',
      'Sat': 'السبت'
    };

    for (int i = 1; i <= 7; i++) {
      final nextDay = now.add(Duration(days: i));
      final dayName = DateFormat('E').format(nextDay);
      final arabicDayName = dayNames[dayName] ?? dayName;

      if (doctorAvailableDays.contains(dayName)) {
        return {
          'date': DateFormat('yyyy/MM/dd').format(nextDay),
          'day': arabicDayName,
        };
      }
    }

    return {
      'date': 'سيتم تحديد الموعد',
      'day': 'لاحقاً',
    };
  }

  Future<void> _saveReservation() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int? userId = prefs.getInt('loggedInUserId');

      DatabaseHelper dbHelper = DatabaseHelper();
      await dbHelper.insertReservation({
        'user_id': userId,
        'patient_name': widget.bookingDetails['name'],
        'doctor_id': widget.doctor['id'] ?? 0,
        'doctor_name': widget.doctor['name'],
        'specialty': widget.doctor['specialty'],
        'date': widget.bookingDetails['date'],
        'time': 'من الساعة 9 صباحاً حتى 5 مساءً',
        'price': widget.bookingDetails['price'],
        'payment_method': _selectedPaymentMethod,
        'transaction_id': _transactionIdController.text,
        'status': 'confirmed',
      });
    } catch (e) {
      print('Error saving reservation: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ في حفظ الحجز')),
      );
    }
  }
  void _startVerification() {
    if (_transactionIdController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء إدخال رقم العملية')),
      );
      return;
    }

    setState(() {
      _isVerifying = true;
      _verificationSeconds = 5;
    });

    _verificationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _verificationSeconds--;
      });

      if (_verificationSeconds == 0) {
        timer.cancel();
        _completeBooking();
      }
    });
  }

  Future<void> _completeBooking() async {
    setState(() => _isLoading = true);
    await _saveReservation();
    setState(() => _isLoading = false);

    showDialog(
      context: context,
      builder: (context) => _buildSuccessDialog(),
    );
  }

  Widget _buildSuccessDialog() {
    return AlertDialog(
      title: const Text('تم الحجز بنجاح!', textAlign: TextAlign.center),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 60),
            const SizedBox(height: 20),
            Text('رقم الحجز: ${DateTime.now().millisecondsSinceEpoch}'),
            const SizedBox(height: 10),
            Text('الطبيب: د.${widget.doctor['name']}'),
            const SizedBox(height: 10),
            Text('التاريخ: ${widget.bookingDetails['date']}'),
            Text('اليوم: ${widget.bookingDetails['day']}'),
            const SizedBox(height: 10),
            Text('السعر: ${widget.bookingDetails['price']} ر.ي'),
            const SizedBox(height: 10),
            Text('طريقة الدفع: ${_paymentMethods[_selectedPaymentMethod]['name']}'),
            const SizedBox(height: 10),
            const Text('الوقت: من 9 صباحاً حتى 5 مساءً'),
            const SizedBox(height: 20),
            const Text('سيتم إرسال التفاصيل إلى هاتفك'),
          ],
        ),
      ),
      actions: [
        Center(
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/home',
                    (Route<dynamic> route) => false,
              );
            },
            child: const Text('تم'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal.shade700,
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _verificationTimer?.cancel();
    _transactionIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إتمام الدفع'),
        backgroundColor: Colors.teal.shade700,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('تفاصيل الحجز:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.person, color: Colors.teal),
                      title: Text('الاسم: ${widget.bookingDetails['name']}'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.monetization_on, color: Colors.teal),
                      title: Text('السعر'),
                      trailing: Text(
                        '${widget.bookingDetails['price']} ر.ي',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.calendar_today, color: Colors.teal),
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('التاريخ: ${widget.bookingDetails['date']}'),
                          Text('اليوم: ${widget.bookingDetails['day']}',
                              style: TextStyle(color: Colors.grey.shade600)),
                        ],
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.access_time, color: Colors.teal),
                      title: const Text('الوقت: من 9 صباحاً حتى 5 مساءً'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.medical_services, color: Colors.teal),
                      title: Text('الطبيب: د.${widget.doctor['name']}'),
                      subtitle: Text(widget.doctor['specialty']),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            const Text('اختر طريقة الدفع:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 10),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: _paymentMethods.entries.map((method) {
                return GestureDetector(
                  onTap: () => setState(() => _selectedPaymentMethod = method.key),
                  child: Container(
                    decoration: BoxDecoration(
                      color: _selectedPaymentMethod == method.key
                          ? method.value['color'].withOpacity(0.2)
                          : Colors.grey[200],
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _selectedPaymentMethod == method.key
                            ? method.value['color']
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(method.value['icon'], color: method.value['color']),
                          const SizedBox(width: 8),
                          Text(method.value['name'],
                              style: TextStyle(color: method.value['color'])),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            Card(
              color: Colors.teal.shade50,
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  children: [
                    Text(
                      'رقم حساب الإيداع:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.teal.shade700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _paymentMethods[_selectedPaymentMethod]['account'],
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'يرجى تحويل المبلغ إلى هذا الرقم ثم إدخال رقم العملية',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            TextFormField(
              controller: _transactionIdController,
              decoration: InputDecoration(
                labelText: 'رقم العملية',
                hintText: 'أدخل رقم العملية من التطبيق',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                prefixIcon: const Icon(Icons.confirmation_number),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء إدخال رقم العملية';
                }
                return null;
              },
            ),

            const SizedBox(height: 10),
            const Text('* سيتم التحقق من رقم العملية قبل تأكيد الحجز',
                style: TextStyle(color: Colors.grey, fontSize: 12)),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: _isVerifying
                  ? Column(
                children: [
                  ElevatedButton(
                    onPressed: null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal.shade700.withOpacity(0.7),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(color: Colors.white),
                        const SizedBox(width: 15),
                        Text(
                          'جاري التحقق ($_verificationSeconds)',
                          style: const TextStyle(fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'جاري التحقق من عملية الدفع، الرجاء الانتظار...',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              )
                  : ElevatedButton(
                onPressed: _isLoading ? null : _startVerification,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('إتمام الدفع والحجز', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
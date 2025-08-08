import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'PaymentScreen.dart';
import 'package:doctime/model/DatabaseHelper.dart';

class DoctorDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> doctor;

  const DoctorDetailsScreen({Key? key, required this.doctor}) : super(key: key);

  void _showBookingBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BookingBottomSheet(doctor: doctor),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الطبيب'),
        backgroundColor: Colors.teal.shade700,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 60,
                backgroundImage: AssetImage(doctor['image']),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                "د. ${doctor['name']}",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal.shade700,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                doctor['specialty'],
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
            const Divider(height: 30, thickness: 1),

            // قسم سعر الكشف
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'سعر الكشف:',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${doctor['price'] ?? 'غير محدد'} ر.ي',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.teal.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            const Text(
              'معلومات الطبيب',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'متخصص في ${doctor['specialty']} مع أكثر من 10 سنوات من الخبرة الطبية.',
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.left,
            ),
            const SizedBox(height: 20),
            const Text(
              'أيام العمل',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Column(
              children: doctor['available'].map<Widget>((day) {
                return ListTile(
                  leading: const Icon(Icons.calendar_today, color: Colors.teal),
                  title: Text(
                    day,
                    style: const TextStyle(fontSize: 16),
                  ),
                  subtitle: const Text(
                    'من الساعة 9 صباحاً حتى 5 مساءً',
                    style: TextStyle(fontSize: 14),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 30),
            Center(
              child: ElevatedButton(
                onPressed: () => _showBookingBottomSheet(context),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  child: Text(
                    'حجز موعد',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.teal.shade700,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BookingBottomSheet extends StatefulWidget {
  final Map<String, dynamic> doctor;

  const BookingBottomSheet({Key? key, required this.doctor}) : super(key: key);

  @override
  _BookingBottomSheetState createState() => _BookingBottomSheetState();
}

class _BookingBottomSheetState extends State<BookingBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _gender;
  String? _selectedDate;
  bool _isLoading = false;
  List<Map<String, String>> _availableDates = [];

  @override
  void initState() {
    super.initState();
    _generateWorkDates();
  }

  void _generateWorkDates() {
    final now = DateTime.now();
    final currentWeekStart = now.subtract(Duration(days: now.weekday - 1));

    List<Map<String, String>> dates = [];

    for (int i = 0; i < 7; i++) {
      final date = currentWeekStart.add(Duration(days: i));
      if (date.weekday >= DateTime.sunday && date.weekday <= DateTime.thursday) {
        dates.add({
          'date': DateFormat('yyyy-MM-dd').format(date),
          'display': '${_getDayName(date.weekday)} ${DateFormat('yyyy/MM/dd').format(date)}'
        });
      }
    }

    setState(() {
      _availableDates = dates;
      if (_availableDates.isNotEmpty) {
        _selectedDate = _availableDates.first['date'];
      }
    });
  }

  String _getDayName(int weekday) {
    switch (weekday) {
      case DateTime.sunday:
        return 'الأحد';
      case DateTime.monday:
        return 'الإثنين';
      case DateTime.tuesday:
        return 'الثلاثاء';
      case DateTime.wednesday:
        return 'الأربعاء';
      case DateTime.thursday:
        return 'الخميس';
      default:
        return '';
    }
  }

  bool _isValidYemeniPhone(String phone) {
    final regex = RegExp(r'^(70|71|73|77)\d{7}$');
    return regex.hasMatch(phone);
  }

  void _submitBooking() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentScreen(
            bookingDetails: {
              'name': _nameController.text,
              'date': _selectedDate ?? 'غير محدد',
              'price': widget.doctor['price'], // تأكد من وجود هذا الحقل في بيانات الطبيب
              'age': _ageController.text,
              'gender': _gender,
              'phone': _phoneController.text,
            },
            doctor: widget.doctor,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'حجز موعد مع د. ${widget.doctor['name']}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal.shade700,
                ),
              ),
              const SizedBox(height: 20),

              // عرض سعر الكشف
              ListTile(
                leading: Icon(Icons.monetization_on, color: Colors.teal),
                title: Text('سعر الكشف'),
                trailing: Text(
                  '${widget.doctor['price']} ر.ي',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(),

              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'الاسم الكامل',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: Icon(Icons.person, color: Colors.teal.shade700),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال الاسم';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _ageController,
                decoration: InputDecoration(
                  labelText: 'العمر',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: Icon(Icons.cake, color: Colors.teal.shade700),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال العمر';
                  }
                  final age = int.tryParse(value);
                  if (age == null) {
                    return 'الرجاء إدخال رقم صحيح';
                  }
                  if (age <= 0) {
                    return 'يجب أن يكون العمر أكبر من الصفر';
                  }
                  if (age > 120) {
                    return 'يجب أن يكون العمر أقل من 120 سنة';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: _gender,
                decoration: InputDecoration(
                  labelText: 'الجنس',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: Icon(Icons.people, color: Colors.teal.shade700),
                ),
                items: const [
                  DropdownMenuItem(value: 'ذكر', child: Text('ذكر')),
                  DropdownMenuItem(value: 'أنثى', child: Text('أنثى')),
                ],
                onChanged: (value) {
                  setState(() {
                    _gender = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'الرجاء اختيار الجنس';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: 'رقم الهاتف',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: Icon(Icons.phone, color: Colors.teal.shade700),
                  hintText: '70xxxxxxx أو 71xxxxxxx أو 73xxxxxxx أو 77xxxxxxx',
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال رقم الهاتف';
                  }
                  if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
                    return 'الرجاء إدخال أرقام فقط';
                  }
                  if (value.length != 9) {
                    return 'يجب أن يتكون رقم الهاتف من 9 أرقام';
                  }
                  if (!_isValidYemeniPhone(value)) {
                    return 'يجب أن يبدأ الرقم بـ 70 أو 71 أو 73 أو 77';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _isLoading ? null : _submitBooking,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('التالي للدفع', style: TextStyle(fontSize: 18)),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.teal.shade700,
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
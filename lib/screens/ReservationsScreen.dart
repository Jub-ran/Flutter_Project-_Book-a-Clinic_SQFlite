import 'package:flutter/material.dart';
import 'package:doctime/model/DatabaseHelper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReservationsScreen extends StatefulWidget {
  @override
  _ReservationsScreenState createState() => _ReservationsScreenState();
}

class _ReservationsScreenState extends State<ReservationsScreen> {
  List<Map<String, dynamic>> _reservations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  Future<void> _loadReservations() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int? userId = prefs.getInt('loggedInUserId');

    if (userId != null) {
      DatabaseHelper dbHelper = DatabaseHelper();
      List<Map<String, dynamic>> reservations =
      await dbHelper.getUserReservations(userId);
      setState(() {
        _reservations = reservations;
        _isLoading = false;
      });
    }
  }

  Future<void> _cancelReservation(int id) async {
    // يمكنك إضافة منطق الإلغاء هنا
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('حجوزاتي'),
        backgroundColor: Colors.teal.shade700,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _reservations.isEmpty
          ? Center(child: Text('لا توجد حجوزات لعرضها'))
          : ListView.builder(
        itemCount: _reservations.length,
        itemBuilder: (context, index) {
          final reservation = _reservations[index];
          return Card(
            margin: EdgeInsets.all(8),
            child: ListTile(
              contentPadding: EdgeInsets.all(16),
              leading: Icon(Icons.calendar_today, color: Colors.teal),
              title: Text('د. ${reservation['doctor_name']}'),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('التاريخ: ${reservation['date']}'),
                  Text('السعر: ${reservation['price']} ر.ي'),
                  Text('حالة الدفع: ${reservation['payment_method']}'),
                ],
              ),
              trailing: IconButton(
                icon: Icon(Icons.delete, color: Colors.red),
                onPressed: () => _cancelReservation(reservation['id']),
              ),
            ),
          );
        },
      ),
    );
  }
}
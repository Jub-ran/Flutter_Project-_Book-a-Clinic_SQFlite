import 'package:flutter/material.dart';
import 'DoctorDetailsScreen.dart'; // تأكد من استيراد الشاشة الجديدة

class ClinicDetailsScreen extends StatelessWidget {
  final String clinicName;
  final String clinicAddress;
  final String clinicImage;
  final List<String> treatedDiseases;
  final List<Map<String, dynamic>> doctors;

  ClinicDetailsScreen({
    required this.clinicName,
    required this.clinicAddress,
    required this.clinicImage,
    required this.treatedDiseases,
    required this.doctors,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(clinicName, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.teal.shade700,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.asset(
                clinicImage,
                width: 200,
                height: 200,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(height: 30),
            Text(
              'Available Doctors (${doctors.length})',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.teal.shade700,
              ),
            ),
            SizedBox(height: 15),
            Column(
              children: doctors.map((doctor) => Card(
                margin: EdgeInsets.only(bottom: 15),
                color: Colors.teal.shade800,
                child: ListTile(
                  contentPadding: EdgeInsets.all(12),
                  leading: CircleAvatar(
                    radius: 30,
                    backgroundImage: AssetImage(doctor['image']),
                  ),
                  title: Text(
                    doctor['name'],
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 5),
                      Text(
                        doctor['specialty'],
                        style: TextStyle(
                            fontSize: 16,
                            color: Colors.white70
                        ),
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.calendar_today, size: 16, color: Colors.white70),
                          SizedBox(width: 5),
                          Text(
                            'Available: ${doctor['available'].join(', ')}',
                            style: TextStyle(
                                fontSize: 14,
                                color: Colors.white70
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 5),
                      Row(
                        children: [
                          Icon(Icons.star, size: 16, color: Colors.amber),
                          SizedBox(width: 5),
                          Text(
                            'Rating: ${doctor['rating']}',
                            style: TextStyle(
                                fontSize: 14,
                                color: Colors.white70
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: IconButton(
                    icon: Icon(Icons.arrow_forward_ios, color: Colors.white),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DoctorDetailsScreen(doctor: doctor),
                        ),
                      );
                    },
                  ),
                ),
              )).toList(),
            ),
            SizedBox(height: 30),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  // يمكنك إضافة وظيفة الحجز المباشر هنا إذا أردت
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                  child: Text(
                    'Book Appointment',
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
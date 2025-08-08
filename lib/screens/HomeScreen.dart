import 'package:doctime/screens/ClinicDetailsScreen.dart';
import 'package:doctime/screens/ReservationsScreen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? selectedArea = 'All';
  String? selectedClinic;

  @override
  void initState() {
    super.initState();
    selectedArea = 'All';
  }

  Future<String> getUserName() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('loggedInUsername') ?? 'Creative Jeff';
  }

  Future<String> getUserEmail() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('loggedInEmail') ?? 'user@example.com';
  }

  Future<String?> getUserImage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('userImage');
  }

  Future<void> _pickImage(BuildContext context) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('userImage', pickedFile.path);
      setState(() {});
    }
  }

  List<Map<String, dynamic>> getClinicsForArea(String area) {
    Map<String, List<Map<String, dynamic>>> clinics = {
      'Sanina': [
        {
          'name': 'Al-Amal Clinic',
          'address': '123 Sanina St',
          'image': 'img/1_1.png',
          'treatedDiseases': ['Diabetes', 'Hypertension', 'Asthma'],
          'doctors': [
            {
              'id': 1,
              'name': 'Dr. Ahmed Ali',
              'specialty': 'Cardiologist',
              'image': 'img/m1.png',
              'available': ['Mon', 'Wed', 'Fri'],
              'rating': 4.8,
              'price': 5000,
            },
            {
              'id': 1,
              'name': 'Dr. Sara Mohammed',
              'specialty': 'Endocrinologist',
              'image': 'img/f1.png',
              'available': ['Tue', 'Thu'],
              'rating': 4.5,
              'price': 50.0,
            },
            {
              'id': 1,
              'name': 'Dr. Khalid Hassan',
              'specialty': 'General Physician',
              'image': 'img/m2.png',
              'available': ['Sat', 'Sun', 'Mon'],
              'rating': 4.7,
              'price': 50.0,
            }
          ]
        },
        {
          'name': 'Al-Hayat Clinic',
          'address': '456 Sanina St',
          'image': 'img/1_2.png',
          'treatedDiseases': ['Allergies', 'Common Cold', 'Migraine'],
          'doctors': [
            {
              'id': 1,
              'name': 'Dr. Fatima Abdullah',
              'specialty': 'Allergist',
              'image': 'img/f2.png',
              'available': ['Mon', 'Tue', 'Thu'],
              'rating': 4.6,
              'price': 50.0,
            },
            {
              'id': 1,
              'name': 'Dr. Omar Khaled',
              'specialty': 'Neurologist',
              'image': 'img/m3.png',
              'available': ['Wed', 'Fri', 'Sat'],
              'rating': 4.9,
              'price': 50.0,
            }
          ]
        },
        {
          'name': 'Dar Al-Shifa',
          'address': '789 Sanina St',
          'image': 'img/1_3.png',
          'treatedDiseases': ['Arthritis', 'Back Pain', 'Osteoporosis'],
          'doctors': [
            {
              'id': 1,
              'name': 'Dr. Layla Mahmoud',
              'specialty': 'Rheumatologist',
              'image': 'img/f3.png',
              'available': ['Sun', 'Mon', 'Wed'],
              'rating': 4.7,
              'price': 50.0,
            },
            {
              'id': 1,
              'name': 'Dr. Youssef Ibrahim',
              'specialty': 'Orthopedic',
              'image': 'img/m4.png',
              'available': ['Tue', 'Thu', 'Sat'],
              'rating': 4.8,
              'price': 50.0,
            }
          ]
        },
      ],
      'Rabat': [
        {
          'name': 'Al-Razi Clinic',
          'address': '123 Rabat St',
          'image': 'img/2_1.png',
          'treatedDiseases': ['Diabetes', 'Hypertension', 'Asthma'],
          'doctors': [
            {
              'id': 1,
              'name': 'Dr. Nour Ali',
              'specialty': 'Endocrinologist',
              'image': 'img/f4.png',
              'available': ['Mon', 'Wed'],
              'rating': 4.5,
              'price': 50.0,
            },
            {
              'id': 1,
              'name': 'Dr. Hamed Saleh',
              'specialty': 'Cardiologist',
              'image': 'img/m5.png',
              'available': ['Tue', 'Thu'],
              'rating': 4.9,
              'price': 50.0,
            }
          ]
        },
        {
          'name': 'Al-Nahda Clinic',
          'address': '456 Rabat St',
          'image': 'img/2_2.png',
          'treatedDiseases': ['Allergies', 'Common Cold', 'Migraine'],
          'doctors': [
            {
              'id': 1,
              'name': 'Dr. Amina Khalil',
              'specialty': 'Allergist',
              'image': 'img/m8.png',
              'available': ['Sat', 'Sun'],
              'rating': 4.6,
              'price': 50.0,
            }
          ]
        },
        {
          'name': 'Al-Shifa Center',
          'address': '789 Rabat St',
          'image': 'img/2_3.png',
          'treatedDiseases': ['Arthritis', 'Back Pain', 'Osteoporosis'],
          'doctors': [
            {
              'id': 1,
              'name': 'Dr. Samir Fahd',
              'specialty': 'Orthopedic',
              'image': 'img/m6.png',
              'available': ['Mon', 'Wed', 'Fri'],
              'rating': 4.7,
              'price': 50.0,
            },
            {
              'id': 1,
              'name': 'Dr. Rana Adel',
              'specialty': 'Physiotherapist',
              'image': 'img/f6.png',
              'available': ['Tue', 'Thu'],
              'rating': 4.8,
              'price': 50.0,
            }
          ]
        },
      ],
      'Haddah': [
        {
          'name': 'Haddah Medical Center',
          'address': '123 Haddah St',
          'image': 'img/1.png',
          'treatedDiseases': ['Diabetes', 'Hypertension', 'Asthma'],
          'doctors': [
            {
              'id': 1,
              'name': 'Dr. Tariq Mohammed',
              'specialty': 'General Physician',
              'image': 'img/m7.png',
              'available': ['Sun', 'Mon', 'Wed', 'Fri'],
              'rating': 4.9,
              'price': 50.0,
            }
          ]
        },
        {
          'name': 'Al-Hikma Clinic',
          'address': '456 Haddah St',
          'image': 'img/3_2.png',
          'treatedDiseases': ['Allergies', 'Common Cold', 'Migraine'],
          'doctors': [
            {
              'id': 1,
              'name': 'Dr. Lina Samir',
              'specialty': 'Neurologist',
              'image': 'img/f7.png',
              'available': ['Tue', 'Thu', 'Sat'],
              'rating': 4.7,
              'price': 50.0,
            }
          ]
        },
        {
          'name': 'Al-Wafa Hospital',
          'address': '789 Haddah St',
          'image': 'img/3_3.png',
          'treatedDiseases': ['Arthritis', 'Back Pain', 'Osteoporosis'],
          'doctors': [
            {
              'id': 1,
              'name': 'Dr. Karim Jamal',
              'specialty': 'Rheumatologist',
              'image': 'img/m9.png',
              'available': ['Mon', 'Wed', 'Fri'],
              'rating': 4.8,
              'price': 50.0,
            },
            {
              'id': 1,
              'name': 'Dr. Dina Waleed',
              'specialty': 'Orthopedic',
              'image': 'img/f5.png',
              'available': ['Tue', 'Thu'],
              'rating': 4.6,
              'price': 50.0,
            }
          ]
        },
      ],
    };
    return clinics[area] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: FutureBuilder<String>(
          future: getUserName(),
          builder: (context, snapshot) {
            String userName = snapshot.data ?? 'Creative Jeff';
            return FutureBuilder<String>(
              future: getUserEmail(),
              builder: (context, emailSnapshot) {
                String userEmail = emailSnapshot.data ?? 'user@example.com';
                return FutureBuilder<String?>(
                  future: getUserImage(),
                  builder: (context, imageSnapshot) {
                    String? userImage = imageSnapshot.data;
                    return ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        UserAccountsDrawerHeader(
                          accountName: Text(userName, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          accountEmail: Text(userEmail, style: TextStyle(fontSize: 16)),
                          currentAccountPicture: GestureDetector(
                            onTap: () => _pickImage(context),
                            child: CircleAvatar(
                              backgroundImage: userImage != null
                                  ? FileImage(File(userImage))
                                  : AssetImage('img/1.png') as ImageProvider,
                            ),
                          ),
                          decoration: BoxDecoration(color: Colors.teal.shade700),
                        ),
                        ListTile(
                          leading: Icon(Icons.home, color: Colors.teal.shade700),
                          title: Text('Home', style: TextStyle(color: Colors.teal.shade700, fontSize: 18)),
                          onTap: () {
                            setState(() {
                              selectedArea = 'All';
                              selectedClinic = null;
                            });
                            Navigator.pop(context);
                          },
                        ),
                        ListTile(
                          leading: Icon(Icons.settings, color: Colors.teal.shade700),
                          title: Text('Settings', style: TextStyle(color: Colors.teal.shade700, fontSize: 18)),
                          onTap: () {},
                        ),
                        ListTile(
                          leading: Icon(Icons.calendar_today, color: Colors.teal.shade700),
                          title: Text('My Reservations', style: TextStyle(color: Colors.teal.shade700, fontSize: 18)),
                          onTap: () {
                            Navigator.pop(context);
                            // الانتقال إلى شاشة الحجوزات
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ReservationsScreen(),
                              ),
                            );
                          },
                        ),
                        Divider(color: Colors.teal.shade700.withOpacity(0.5)),
                        ListTile(
                          leading: Icon(Icons.logout, color: Colors.teal.shade700),
                          title: Text('Logout', style: TextStyle(color: Colors.teal.shade700, fontSize: 18)),
                          onTap: () async {
                            bool confirmLogout = await showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  title: Text('Logout'),
                                  content: Text('Are you sure you want to logout?'),
                                  actions: [
                                    TextButton(
                                      child: Text('Cancel'),
                                      onPressed: () => Navigator.of(context).pop(false),
                                    ),
                                    TextButton(
                                      child: Text('Logout'),
                                      onPressed: () => Navigator.of(context).pop(true),
                                    ),
                                  ],
                                );
                              },
                            );

                            if (confirmLogout == true) {
                              SharedPreferences prefs = await SharedPreferences.getInstance();
                              await prefs.clear();
                              Navigator.pushReplacementNamed(context, '/login');
                            }
                          },
                        ),
                      ],
                    );
                  },
                );
              },
            );
          },
        ),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.teal.shade700.withOpacity(0.8),
            child: AppBar(
              title: Text('Doctime', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage("img/4.png"),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Opacity(
                          opacity: 0.8,
                          child: Text(
                            'Book Appointment',
                            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black),
                          ),
                        ),
                        SizedBox(height: 10),
                        Opacity(
                          opacity: 0.8,
                          child: Text(
                            'Book your appointments with ease',
                            style: TextStyle(fontSize: 16, color: const Color.fromARGB(255, 0, 0, 0), fontWeight: FontWeight.w400),
                          ),
                        ),
                        SizedBox(height: 20),
                        Opacity(
                          opacity: 0.8,
                          child: Text(
                            'Areas',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: const Color.fromARGB(255, 0, 0, 0)),
                          ),
                        ),
                        SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          children: [
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  selectedArea = 'All';
                                  selectedClinic = null;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: selectedArea == 'All' ? Colors.teal.shade700 : Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              ),
                              child: Text('All', style: TextStyle(color: Colors.black)),
                            ),
                            ...['Sanina', 'Rabat', 'Haddah'].map((area) {
                              return ElevatedButton(
                                onPressed: () => setState(() {
                                  selectedArea = area;
                                  selectedClinic = null;
                                }),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: selectedArea == area ? Colors.teal.shade700 : Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                ),
                                child: Text(area, style: TextStyle(color: Colors.black)),
                              );
                            }).toList(),
                          ],
                        ),
                        if (selectedArea != null) ...[
                          SizedBox(height: 20),
                          Opacity(
                            opacity: 0.8,
                            child: Text(
                              selectedArea == 'All'
                                  ? 'All Clinics'
                                  : 'Featured Clinics in $selectedArea',
                              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.teal.shade700),
                            ),
                          ),
                          SizedBox(height: 10),
                          ...(selectedArea == 'All'
                              ? [
                            ...getClinicsForArea('Sanina'),
                            ...getClinicsForArea('Rabat'),
                            ...getClinicsForArea('Haddah'),
                          ]
                              : getClinicsForArea(selectedArea!)
                          ).map((clinic) => Card(
                            color: Colors.teal.shade800,
                            child: ListTile(
                              leading: Image.asset(clinic['image']!, width: 50, height: 50),
                              title: Text(clinic['name']!, style: TextStyle(color: Colors.white)),
                              subtitle: Text(clinic['address']!, style: TextStyle(color: Colors.white)),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ClinicDetailsScreen(
                                      clinicName: clinic['name']!,
                                      clinicAddress: clinic['address']!,
                                      clinicImage: clinic['image']!,
                                      treatedDiseases: clinic['treatedDiseases']!,
                                      doctors: clinic['doctors']!,
                                    ),
                                  ),
                                );
                              },
                            ),
                          )),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
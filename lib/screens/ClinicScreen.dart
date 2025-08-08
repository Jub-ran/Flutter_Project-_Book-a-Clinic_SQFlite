// import 'package:flutter/material.dart';
// import 'package:doctime/screens/ClinicDetailsScreen.dart';

// class ClinicScreen extends StatelessWidget {
//   final String area;

//   ClinicScreen({required this.area});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Clinics in $area'),
//         backgroundColor: Colors.blue,
//       ),
//       body: ListView(
//         padding: EdgeInsets.all(16),
//         children: [
//           ClinicCard(
//             name: 'Al-Amal Clinic',
//             address: '123 Main St, $area',
//             image: 'img/1.png',
//             onTap: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) => ClinicDetailScreen(
//                     name: 'Al-Amal Clinic',
//                     address: '123 Main St, $area',
//                     image: 'img/1.png',
//                   ),
//                 ),
//               );
//             },
//           ),
//           SizedBox(height: 10),
//           ClinicCard(
//             name: 'Al-Safwa Clinic',
//             address: '456 Second St, $area',
//             image: 'img/3.png',
//             onTap: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) => ClinicDetailScreen(
//                     name: 'Al-Safwa Clinic',
//                     address: '456 Second St, $area',
//                     image: 'img/3.png',
//                   ),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
// }

// // بطاقة العيادة
// class ClinicCard extends StatelessWidget {
//   final String name;
//   final String address;
//   final String image;
//   final VoidCallback onTap;

//   ClinicCard({
//     required this.name,
//     required this.address,
//     required this.image,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       elevation: 5,
//       child: InkWell(
//         onTap: onTap,
//         child: Column(
//           children: [
//             ClipRRect(
//               borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
//               child: Image.asset(
//                 image,
//                 width: double.infinity,
//                 height: 150,
//                 fit: BoxFit.cover,
//               ),
//             ),
//             Padding(
//               padding: EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     name,
//                     style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                   ),
//                   SizedBox(height: 10),
//                   Text(
//                     address,
//                     style: TextStyle(fontSize: 16, color: Colors.grey),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
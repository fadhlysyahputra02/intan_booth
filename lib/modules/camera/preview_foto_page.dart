// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// import '../frame_preview/frame_preview_page.dart';

// class PreviewFotoPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     final args = Get.arguments as Map<String, dynamic>;
//     final int projectId = args["projectId"];
//     final List<String> photos = List<String>.from(args["photos"]);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Preview Foto"),
//         backgroundColor: Colors.black,
//       ),
//       backgroundColor: Colors.black,
//       body: Column(
//         children: [
//           Expanded(
//             child: Padding(
//               padding: const EdgeInsets.all(10),
//               child: GridView.builder(
//                 itemCount: photos.length,
//                 gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: 2,
//                   mainAxisSpacing: 10,
//                   crossAxisSpacing: 10,
//                 ),
//                 itemBuilder: (context, index) {
//                   return Container(
//                     decoration: BoxDecoration(
//                       border: Border.all(color: Colors.white24, width: 2),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(8),
//                       child: Image.file(File(photos[index]), fit: BoxFit.cover),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(20),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.red,
//                       padding: const EdgeInsets.symmetric(vertical: 15),
//                     ),
//                     onPressed: () {
//                       Get.back();
//                     },
//                     child: const Text("Ulangi"),
//                   ),
//                 ),
//                 const SizedBox(width: 15),
//                 Expanded(
//                   child: ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green,
//                       padding: const EdgeInsets.symmetric(vertical: 15),
//                     ),
//                     onPressed: () {
//                       Get.to(
//                         () => FramePreviewPage(),
//                         arguments: {"projectId": projectId, "photos": photos},
//                       );
//                     },
//                     child: const Text("Lanjut"),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

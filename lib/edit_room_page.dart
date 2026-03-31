import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';

const String baseUrl =
    "http://127.0.0.1/final_66713643/php_api/";

class EditroomPage extends StatefulWidget {
  final dynamic room;

  const EditroomPage({super.key, required this.room});

  @override
  State<EditroomPage> createState() => _EditroomPageState();
}

class _EditroomPageState extends State<EditroomPage> {

  late TextEditingController eq_NameController;
  late TextEditingController numController;
  late TextEditingController detailController;

  XFile? selectedImage;

  @override
  void initState() {
    super.initState();

    eq_NameController = TextEditingController(
      text: widget.room['room_name']?.toString() ?? '',
    );

    numController = TextEditingController(
      text: widget.room['num']?.toString() ?? '',
    );

    detailController = TextEditingController(
      text: widget.room['detail']?.toString() ?? '',
    );
  }

  ////////////////////////////////////////////////////////////
  // ✅ PICK IMAGE
  ////////////////////////////////////////////////////////////

  Future<void> pickImage() async {
    final picker = ImagePicker();

    final pickedFile =
        await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        selectedImage = pickedFile;
      });
    }
  }

  ////////////////////////////////////////////////////////////
  // ✅ UPDATE room + IMAGE
  ////////////////////////////////////////////////////////////

  Future<void> updateroom() async {
    try {

      var request = http.MultipartRequest(
        'POST',
        Uri.parse("${baseUrl}update_room_with_image.php"),
      );

      ////////////////////////////////////////////////////////
      // ✅ Fields
      ////////////////////////////////////////////////////////

      request.fields['id'] = widget.room['id'].toString();
      request.fields['room_name'] = eq_NameController.text;
      request.fields['capacity'] = numController.text;
      request.fields['location'] = detailController.text;
      request.fields['old_image'] = widget.room['image']?.toString() ?? '';

      ////////////////////////////////////////////////////////
      // ✅ Image (ถ้ามี)
      ////////////////////////////////////////////////////////

      if (selectedImage != null) {

        if (kIsWeb) {

          final bytes = await selectedImage!.readAsBytes();

          request.files.add(
            http.MultipartFile.fromBytes(
              'image',
              bytes,
              filename: selectedImage!.name,
            ),
          );

        } else {

          request.files.add(
            await http.MultipartFile.fromPath(
              'image',
              selectedImage!.path,
            ),
          );
        }
      }

      ////////////////////////////////////////////////////////
      // ✅ Send
      ////////////////////////////////////////////////////////

      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      final data = json.decode(responseData);

      if (data["success"] == true) {

        Navigator.pop(context, true);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("แก้ไขเรียบร้อย")),
        );
      }

    } catch (e) {
      debugPrint("Update Error: $e");
    }
  }

  ////////////////////////////////////////////////////////////
  // ✅ UI
  ////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {

    final imageName = widget.room['image']?.toString().trim() ?? '';
    final String? imageUrl = imageName.isNotEmpty
        ? "${baseUrl}images/$imageName"
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text("แก้ไขอุปกรณ์")),

      body: Padding(
        padding: const EdgeInsets.all(16.0),

        child: SingleChildScrollView(
          child: Column(
            children: [

              //////////////////////////////////////////////////
              // 🖼 IMAGE PREVIEW
              //////////////////////////////////////////////////

              GestureDetector(
                onTap: pickImage,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(),
                  ),
                  child: selectedImage == null
                      ? Image.network(
                          imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.image_not_supported),
                        )
                      : kIsWeb
                          ? Image.network(
                              selectedImage!.path,
                              fit: BoxFit.cover,
                            )
                          : Image.file(
                              File(selectedImage!.path),
                              fit: BoxFit.cover,
                            ),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: eq_NameController,
                decoration: const InputDecoration(labelText: "ชื่ออุปกรณ์"),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: numController,
                decoration: const InputDecoration(labelText: "จำนวน"),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: detailController,
                decoration: const InputDecoration(labelText: "รายละเอียด"),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: updateroom,
                  child: const Text("บันทึก"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
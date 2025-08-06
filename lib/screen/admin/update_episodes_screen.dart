import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:movie_app/config.dart';
import 'package:movie_app/model/Episodes.dart';
import 'package:http/http.dart' as http;

class UpdateEpisodesScreen extends StatefulWidget {
  final Episodes episodes;
  UpdateEpisodesScreen({super.key, required this.episodes});
  @override
  State<UpdateEpisodesScreen> createState() => _UpdateEpisodesScreenState();
}

class _UpdateEpisodesScreenState extends State<UpdateEpisodesScreen> {
  late TextEditingController nameController;
  late TextEditingController videoUrlController;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    nameController = TextEditingController(text: widget.episodes.name);
    videoUrlController = TextEditingController(text: widget.episodes.video_url);
  }

  bool isValidUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.isAbsolute;
    } catch (e) {
      return false;
    }
  }

  Future<bool> xuLyPop() async {
    Navigator.pop(context, false);
    return false;
  }

  Future<void> updateEposides() async {
    if (videoUrlController.text.isEmpty || nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Vui lòng nhập đầy đủ thông tin")),
      );
      return;
    }
    if (!isValidUrl(videoUrlController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Đường dẫn video url không hợp lệ")),
      );
      return;
    }
    try {
      final response = await http.put(
        Uri.parse("${ApiConfig.baseUrl}/episodes/${widget.episodes.id}"),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "name": nameController.text,
          "video_url": videoUrlController.text,
        }),
      );
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Cập nhật thành công")),
        );
        Navigator.pop(context, true);
      } else {
        print("Lỗi cập nhật: ${response.body}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi khi cập nhật")),
        );
      }
    } catch (e) {
      print("Lỗi: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: xuLyPop,
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
            automaticallyImplyLeading: false,
            foregroundColor: Colors.white,
            backgroundColor: Colors.transparent,
            title: Text("Cập nhật tập phim")),
        body: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            children: [
              _buildTextField("Tên tập phim", nameController),
              _buildTextField("Url video", videoUrlController),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: updateEposides,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: Text(
                  "Cập nhật",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {bool isNumber = false, int maxLines = 1}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        maxLines: maxLines,
        style: TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.white),
          border: OutlineInputBorder(),
          enabledBorder:
              OutlineInputBorder(borderSide: BorderSide(color: Colors.white)),
          focusedBorder:
              OutlineInputBorder(borderSide: BorderSide(color: Colors.red)),
        ),
      ),
    );
  }
}

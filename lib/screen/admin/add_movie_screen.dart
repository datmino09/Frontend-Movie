import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:movie_app/config.dart';
import 'package:movie_app/model/Catagories.dart';
import 'package:movie_app/screen/admin/add_eposides_screen.dart';

class AddMovieScreen extends StatefulWidget {
  AddMovieScreen({required this.listCatagories});
  List<Catagories> listCatagories;
  @override
  _AddMovieScreenState createState() => _AddMovieScreenState();
}

class _AddMovieScreenState extends State<AddMovieScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController yearController = TextEditingController();
  final TextEditingController imageController = TextEditingController();
  final TextEditingController posterController = TextEditingController();
  int? selectedCategory;
  bool isSeries = false;
  bool isValidUrl(String url) {
  try {
    final uri = Uri.parse(url);
    return uri.isAbsolute;
  } catch (e) {
    return false;
  }
}
  Future<void> submitForm() async {
    String title = titleController.text.trim();
    String description = descriptionController.text.trim();
    String year = yearController.text.trim();
    String image = imageController.text.trim();
    String poster = posterController.text.trim();

    if (title.isEmpty || year.isEmpty || image.isEmpty || poster.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Vui lòng nhập đầy đủ thông tin")),
      );
      return;
    }
    if(!isValidUrl(image)){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Đường dẫn image không hợp lệ")),
      );
      return;
    }
    if(!isValidUrl(poster)){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Đường dẫn poster không hợp lệ")),
      );
      return;
    }
    if(int.parse(year)<1900 || int.parse(year)>DateTime.now().year+5){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Năm phát hành không hợp lệ")),
      );
      return;
    }
    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/movie"),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "title": title,
          "description": description,
          "year": int.parse(year),
          "image": image,
          "poster": poster,
          "category_id": selectedCategory,
          "is_series": isSeries,
        }),
      );

      if (response.statusCode == 201) {
         final data = jsonDecode(response.body);
        int movieId = data['data']['movie_id'];
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddEpisodesScreen(movieId: movieId,isSeries:isSeries,episodes: [],),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi khi thêm phim!")),
        );
      }
    } catch (error) {
      print("Lỗi: $error");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi kết nối đến server!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text("Thêm Phim Mới", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField("Tiêu đề", titleController),
              _buildTextField("Mô tả", descriptionController, maxLines: 3),
              _buildTextField("Năm phát hành", yearController, isNumber: true),
              _buildTextField("Ảnh", imageController),
              _buildTextField("Poster", posterController),
              SizedBox(height: 10),
              Text("Chọn danh mục",
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              DropdownButtonFormField<int>(
                value: selectedCategory,
                dropdownColor: Colors.black,
                style: TextStyle(color: Colors.white),
                items: widget.listCatagories.map((category) {
                  return DropdownMenuItem<int>(
                    value: category.id,
                    child: Text(category.name,
                        style: TextStyle(color: Colors.white)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value;
                  });
                },
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white)),
                  focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.red)),
                ),
              ),
              SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Phim bộ?",
                      style: TextStyle(fontSize: 16, color: Colors.white)),
                  Switch(
                    value: isSeries,
                    activeColor: Colors.red,
                    onChanged: (value) {
                      setState(() {
                        isSeries = value;
                      });
                    },
                  ),
                ],
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: EdgeInsets.symmetric(vertical: 15),
                  minimumSize: Size(double.infinity, 50),
                ),
                child: Text("Thêm Phim",
                    style: TextStyle(fontSize: 18, color: Colors.white)),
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

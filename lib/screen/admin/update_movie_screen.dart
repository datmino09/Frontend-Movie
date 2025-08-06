import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:movie_app/config.dart';
import 'package:movie_app/model/Episodes.dart';
import 'package:movie_app/model/Movie.dart';
import 'package:http/http.dart' as http;
import 'package:movie_app/screen/admin/add_eposides_screen.dart';
import 'package:movie_app/screen/admin/panel_screen.dart';
import 'package:movie_app/screen/admin/update_episodes_screen.dart';

class UpdateMovieScreen extends StatefulWidget {
  UpdateMovieScreen(
      {super.key, required this.movie, required this.listCatagories});
  Movie movie;
  List listCatagories;

  @override
  State<UpdateMovieScreen> createState() => _UpdateMovieScreenState();
}

class _UpdateMovieScreenState extends State<UpdateMovieScreen> {
  List<Episodes> episodes = [];
  late final TextEditingController titleController;
  late final TextEditingController descriptionController;
  late final TextEditingController yearController;
  late final TextEditingController imageController;
  late final TextEditingController posterController;
  int? selectedCategory;
  bool isSeries = false;
  bool isLoading = false;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    titleController = TextEditingController(text: widget.movie.title);
    descriptionController = TextEditingController(text: widget.movie.des);
    yearController = TextEditingController(text: widget.movie.year.toString());
    imageController = TextEditingController(text: widget.movie.image);
    posterController = TextEditingController(text: widget.movie.poster);
    selectedCategory = widget.movie.category_id;
    isSeries = widget.movie.is_series;
    fetchEposides();
  }

  Future<void> fetchEposides() async {
    setState(() {
      isLoading = true;
    });
    try {
      final response = await http
          .get(Uri.parse("${ApiConfig.baseUrl}/episodes/${widget.movie.id}"));
      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        setState(() {
          episodes = data.map((json) => Episodes.fromJson(json)).toList();
        });
      } else {
        print("Lỗi khi lấy dữ liệu ${response.statusCode}");
      }
      setState(() {
        isLoading = false;
      });
    } catch (e) {
      print("Lỗi: $e");
    }
  }

  Future<void> deleteEposides(eposides_id) async {
    try {
      final response = await http
          .delete(Uri.parse("${ApiConfig.baseUrl}/episodes/${eposides_id}"));
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Xóa thành công")));
        await fetchEposides();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Xóa thất bại")),
        );
      }
    } catch (e) {
      print("Lỗi: $e");
    }
  }

  void _confirmDelete(int deleteId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Xác nhận xóa"),
          content: Text("Bạn có chắc muốn xóa tập phim này không? "),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Hủy"),
            ),
            TextButton(
              onPressed: () {
                deleteEposides(deleteId);
                Navigator.pop(context);
                setState(() {});
              },
              child: Text("Xóa", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  bool isValidUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.isAbsolute;
    } catch (e) {
      return false;
    }
  }

  Future<void> updateMovie() async {
    if (titleController.text.isEmpty ||
        yearController.text.isEmpty ||
        imageController.text.isEmpty ||
        posterController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Vui lòng nhập đầy đủ thông tin")),
      );
      return;
    }
    if (!isValidUrl(imageController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Đường dẫn image không hợp lệ")),
      );
      return;
    }
    if (!isValidUrl(posterController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Đường dẫn poster không hợp lệ")),
      );
      return;
    }
    if (int.parse(yearController.text) < 1900 ||
        int.parse(yearController.text) > DateTime.now().year + 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Năm phát hành không hợp lệ")),
      );
      return;
    }
    try {
      final response = await http.put(
        Uri.parse("${ApiConfig.baseUrl}/movie/${widget.movie.id}"),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "title": titleController.text,
          "description": descriptionController.text,
          "year": int.parse(yearController.text),
          "image": imageController.text,
          "poster": posterController.text,
          "category_id": selectedCategory,
          "is_series": isSeries,
        }),
      );
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Cập nhật thành công")),
        );
        Navigator.push(
            context, MaterialPageRoute(builder: (context) => PanelScreen()));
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
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text("Cập nhật phim"),
        foregroundColor: Colors.white,
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: SingleChildScrollView(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
            SizedBox(
              height: 20,
            ),
            if (isLoading) ...[
              Center(
                child: CircularProgressIndicator(
                  color: Colors.red,
                ),
              )
            ] else if (episodes.isEmpty) ...[
              Center(
                child: Column(
                  children: [
                    Icon(Icons.videocam_off, size: 50, color: Colors.white70),
                    SizedBox(height: 10),
                    Text(
                      "Chưa có đường dẫn phim",
                      style: TextStyle(fontSize: 16, color: Colors.white70),
                    ),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => AddEpisodesScreen(
                                    movieId: widget.movie.id,
                                    isSeries: widget.movie.is_series,
                                    episodes: [],
                                  )),
                        );
                      },
                      child: Text("Thêm đường dẫn"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white
                      ),
                    ),
                  ],
                ),
              )
            ] else if (widget.movie.is_series) ...[
              SizedBox(height: 20),
              Text(
                "Danh sách tập phim:",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              SizedBox(
                height: 300,
                child: Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        itemCount: episodes.length,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onLongPress: () =>
                                _confirmDelete(episodes[index].id),
                            onTap: () async {
                              final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          UpdateEpisodesScreen(
                                              episodes: episodes[index])));
                              if (result) {
                                setState(() {
                                  fetchEposides();
                                });
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                  border:
                                      Border.all(color: Colors.white, width: 1),
                                  borderRadius: BorderRadius.circular(8),
                                  color: Colors.black.withOpacity(0.3)),
                              margin: EdgeInsets.symmetric(vertical: 5),
                              child: ListTile(
                                title: Text(
                                  "Tập: ${episodes[index].name}",
                                  style: TextStyle(color: Colors.white),
                                ),
                                subtitle: Text(
                                  "Link: ${episodes[index].video_url}",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => AddEpisodesScreen(
                                      movieId: widget.movie.id,
                                      isSeries: widget.movie.is_series,
                                      episodes: episodes,
                                    )));
                      },
                      icon: Icon(Icons.add),
                      color: Colors.red,
                    )
                  ],
                ),
              ),
            ] else ...[
              // Hiển thị URL phim nếu là phim lẻ
              SizedBox(height: 20),
              Text(
                "Đường dẫn phim:",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              SizedBox(height: 10),
              GestureDetector(
                onLongPress: () => _confirmDelete(episodes[0].id),
                onTap: () async {
                  final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>
                              UpdateEpisodesScreen(episodes: episodes[0])));
                  if (result) {
                    setState(() {
                      fetchEposides();
                    });
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.white, width: 1),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.black.withOpacity(0.3)),
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Tên phim: ${episodes[0].name}",
                        style: TextStyle(color: Colors.white),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Link phim: ${episodes[0].video_url} ",
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                updateMovie();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: EdgeInsets.symmetric(vertical: 15),
                minimumSize: Size(double.infinity, 50),
              ),
              child: Text("Cập nhật",
                  style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
          ]),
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

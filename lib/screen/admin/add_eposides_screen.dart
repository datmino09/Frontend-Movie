import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:movie_app/config.dart';
import 'package:movie_app/model/Episodes.dart';
import 'package:movie_app/screen/admin/panel_screen.dart';

class AddEpisodesScreen extends StatefulWidget {
  final int movieId;
  final bool isSeries;
  final List<Episodes> episodes;
  AddEpisodesScreen({required this.movieId, required this.isSeries,required this.episodes});

  @override
  _AddEpisodesScreenState createState() => _AddEpisodesScreenState();
}

class _AddEpisodesScreenState extends State<AddEpisodesScreen> {
  TextEditingController nameController = TextEditingController();
  TextEditingController videoUrlController = TextEditingController();
  bool isValidUrl(String url) {
  try {
    final uri = Uri.parse(url);
    return uri.isAbsolute;
  } catch (e) {
    return false;
  }
}
  Future<void> addEpisode() async {
    String name = nameController.text.trim();
    String videoUrl = videoUrlController.text.trim();
    if (videoUrl.isEmpty || name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Vui lòng nhập đầy đủ thông tin")),
      );
      return;
    }
  if(!isValidUrl(videoUrl)){
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Đường dẫn video url không hợp lệ")),
      );
      return;
  }
    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/episodes"),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "movie_id": widget.movieId,
          "name": name,
          "video_url": videoUrl,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        Episodes episode = Episodes.fromJson(data['data']);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Thêm thành công!")),
        );
        if (widget.isSeries) {
          setState(() {
            widget.episodes.add(episode);
          });
        } else {
          Navigator.push(
              context, MaterialPageRoute(builder: (context) => PanelScreen()));
        }
        nameController.clear();
        videoUrlController.clear();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi khi thêm tập!")),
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
          automaticallyImplyLeading: false,
          foregroundColor: Colors.white,
          backgroundColor: Colors.transparent,
          title:
              Text(widget.isSeries ? "Thêm tập phim" : "Thêm video phim lẻ")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            ...[
              TextField(
                controller: nameController,
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                    labelText: "Tên tập phim",
                    labelStyle: TextStyle(color: Colors.white)),
              ),
            ],
            TextField(
              controller: videoUrlController,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                  labelText: "URL Video",
                  labelStyle: TextStyle(color: Colors.white)),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: addEpisode,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text(
                "Lưu video",
                style: TextStyle(color: Colors.white),
              ),
            ),
            if (widget.isSeries) ...[
              SizedBox(height: 20),
              Text(
                "Danh sách tập phim:",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ListView.builder(
                        itemCount: widget.episodes.length,
                        itemBuilder: (context, index) {
                          return ListTile(
                            title: Text(
                              "Tập: ${widget.episodes[index].name}",
                              style: TextStyle(color: Colors.white),
                            ),
                            subtitle: Text(
                              "Link: ${widget.episodes[index].video_url}",
                              style: TextStyle(color: Colors.white),
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      bottom: 10,
                      right: 10,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.red
                        ),
                        onPressed: () {
                          Navigator.pop(
                              context); 
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => PanelScreen()),
                          );
                        },
                        child: Text("Quay lại"),
                      ),
                    ),
                  ],
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:movie_app/config.dart';
import 'package:movie_app/model/Comment.dart';
import 'package:movie_app/model/Episodes.dart';
import 'package:movie_app/model/Movie.dart';
import 'package:http/http.dart' as http;
import 'package:movie_app/screen/login_and_register_screen.dart';
import 'package:movie_app/screen/user/video_player_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DetailMovieScreen extends StatefulWidget {
  final Movie movie;
  const DetailMovieScreen({super.key, required this.movie});
  @override
  State<DetailMovieScreen> createState() => _DetailMovieScreenState();
}

class _DetailMovieScreenState extends State<DetailMovieScreen> {
  List<Episodes> episodes = [];
  bool isLoadingComments = false;
  bool isPostingComment = false;
  List<Comment> comments = [];
  int totalComments = 0;
  int? user_id;
  TextEditingController commentController = new TextEditingController();
  @override
  void initState() {
    // TODO: implement initState
    fetchDataEpisodes();
    fetchComments();
    checkLoginStatus();
  }
  @override
  void dispose() {
    super.dispose();
  }
  Future<void> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      user_id = prefs.getInt("userid");
    });
  }

  Future<void> fetchDataEpisodes() async {
    try {
      final url = Uri.parse("${ApiConfig.baseUrl}/episodes/${widget.movie.id}");
      final response = await http.get(url);

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        setState(() {
          episodes = data.map((json) => Episodes.fromJson(json)).toList();
        });
      } else {
        print("Lỗi khi lấy dữ liệu: ${response.statusCode}");
      }
    } catch (e) {
      print("Lỗi kết nối: $e");
    }
  }

  Future<void> fetchComments() async {
    setState(() => isLoadingComments = true);
    try {
      final response = await http
          .get(Uri.parse("${ApiConfig.baseUrl}/comment/${widget.movie.id}"));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<dynamic> CommentsData = data['comments'];

        setState(() {
          comments =
              CommentsData.map((json) => Comment.fromJson(json)).toList();
          totalComments = data['totalItems'];
        });
      }
    } catch (e) {
      print("Lỗi khi tải bình luận: $e");
    } finally {
      setState(() => isLoadingComments = false);
    }
  }

  Future<void> postComment() async {
    if (user_id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vui lòng đăng nhập để bình luận')),
      );
      Navigator.push(
          context, MaterialPageRoute(builder: (context) => LoginScreen()));
      return;
    }

    if (commentController.text.isEmpty) return;

    setState(() => isPostingComment = true);
    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/comment"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': user_id,
          'movie_id': widget.movie.id,
          'content': commentController.text,
        }),
      );

      if (response.statusCode == 201) {
        commentController.clear();
        fetchComments();
      }
    } catch (e) {
      print("Lỗi khi đăng bình luận: $e");
    } finally {
      setState(() => isPostingComment = false);
    }
  }

  Future<void> deleteComment(commentId) async {
    try {
      final response = await http
          .delete(Uri.parse("${ApiConfig.baseUrl}/comment/$commentId"));
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Xóa thành công")),
        );
        setState(() {
          fetchComments();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Xóa thất bại")),
        );
      }
    } catch (e) {
      print("Lỗi: $e");
    }
  }

  Future<void> copyComment(String content) async {
    await Clipboard.setData(ClipboardData(text: content));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã sao chép bình luận')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                Container(
                  height: 350,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                        image: NetworkImage(widget.movie.poster),
                        fit: BoxFit.cover),
                  ),
                ),
                Positioned(
                  left: 16,
                  top: 40,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: EdgeInsets.all(6),
                      decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(20)),
                      child: Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.movie.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.grey[800],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          '4K',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 20,
            ),
            SizedBox(
              height: 200,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  widget.movie.des,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Năm phát hành: ${widget.movie.year}",
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ],
              ),
            ),
            // list phim cho phim bộ
            SizedBox(height: 10),
            widget.movie.is_series == true
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          "Danh sách tập:",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      SizedBox(
                        height: 400,
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: AlwaysScrollableScrollPhysics(),
                          itemCount: episodes.length,
                          itemBuilder: (context, index) {
                            return ListTile(
                              title: Text(
                                "Tập ${index + 1}",
                                style: TextStyle(color: Colors.white),
                              ),
                              trailing: Icon(Icons.play_circle_fill,
                                  color: Colors.red),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => VideoPlayerScreen(
                                      videoUrl: episodes[index].video_url,
                                      title: episodes[index].name,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  )
                : ElevatedButton(
                    onPressed: () {
                      if (episodes.isNotEmpty) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => VideoPlayerScreen(
                              videoUrl: episodes[0].video_url,
                              title: widget.movie.title,
                            ),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Không có video để phát")),
                        );
                      }
                    },
                    child: Text("Xem phim"),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[900],
                        foregroundColor: Colors.white),
                  ),
            _buildCommentSection()
          ],
        ),
      ),
    );
  }

  Widget _buildCommentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'Bình luận',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // Ô nhập comment
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: commentController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Viết bình luận...',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.grey[800],
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: isPostingComment
                    ? CircularProgressIndicator(color: Colors.white)
                    : Icon(Icons.send, color: Colors.red),
                onPressed: isPostingComment ? null : postComment,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(10.0),
          child: Text(
            "Tổng bình luận (${totalComments})",
            style: TextStyle(color: Colors.white),
          ),
        ),
        isLoadingComments
            ? Center(child: CircularProgressIndicator())
            : comments.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Center(
                      child: Text(
                        'Chưa có bình luận nào',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: comments.length,
                    itemBuilder: (context, index) {
                      final comment = comments[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.red,
                                  child: Text(
                                    comment.username[0].toUpperCase(),
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                                SizedBox(width: 10),
                                Text(
                                  "${comment.username}",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Spacer(),
                                PopupMenuButton<String>(
                                  icon: Icon(Icons.more_vert,
                                      color: Colors.grey, size: 20),
                                  itemBuilder: (context) =>
                                      _buildCommentMenuItems(
                                    isCurrentUser: comment.userId == user_id
                                        ? true
                                        : false,
                                    comment: comment,
                                  ),
                                  onSelected: (value) {
                                    switch (value) {
                                      case 'copy':
                                        copyComment(comment.content);
                                        break;
                                      case 'delete':
                                        deleteComment(comment.commentId);
                                    }
                                  },
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 50,
                                top: 4,
                              ),
                              child: Text(
                                comment.content,
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ],
    );
  }

  List<PopupMenuEntry<String>> _buildCommentMenuItems({
    required bool isCurrentUser,
    required Comment comment,
  }) {
    if (isCurrentUser) {
      return [
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete, color: Colors.red, size: 20),
              SizedBox(width: 8),
              Text("Xóa"),
            ],
          ),
        ),
      ];
    } else {
      return [
        PopupMenuItem(
          value: 'copy',
          child: Row(
            children: [
              Icon(Icons.copy, size: 20),
              SizedBox(width: 8),
              Text("Sao chép"),
            ],
          ),
        ),
      ];
    }
  }
}

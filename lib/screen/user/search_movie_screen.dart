import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:movie_app/model/Movie.dart';
import 'package:movie_app/config.dart';
import 'package:http/http.dart' as http;
import 'package:movie_app/screen/user/detail_movie_screen.dart';

class SearchMovieScreen extends StatefulWidget {
  const SearchMovieScreen({super.key});

  @override
  State<SearchMovieScreen> createState() => _SearchMovieScreenState();
}

class _SearchMovieScreenState extends State<SearchMovieScreen> {
  bool isLoading = false;
  List<Movie> movies = [];
  TextEditingController searchController = TextEditingController();
  @override
  void dispose() {
    super.dispose();
  }

  Future<void> searchMovie(String keyword) async {
    if (keyword.isEmpty) return;
    setState(() {
      isLoading = true;
    });
    try {
      final res = await http.get(
          Uri.parse("${ApiConfig.baseUrl}/movie/search?keyword=${keyword}"));
      if (res.statusCode == 200) {
        Map<String, dynamic> data = jsonDecode(res.body);
        List<dynamic> movieData = data['movies'];
        setState(() {
          movies = movieData.map((json) => Movie.fromJson(json)).toList();
        });
      } else {
        print("Lỗi: ${res.statusCode}");
      }
    } catch (e) {
      print("Lỗi kết nối: $e");
    }
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(top: 20, bottom: 5),
            child: TextField(
              controller: searchController,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                  hintText: "Nhập tên phim để tìm ...",
                  hintStyle: TextStyle(color: Colors.white),
                  prefixIcon: Icon(
                    Icons.search,
                    color: Colors.white,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[800]),
              onSubmitted: (keyword) {
                searchMovie(keyword);
              },
              onChanged: (keyword) {
                searchMovie(keyword);
              },
            ),
          ),
          Expanded(
              child: isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                      color: Colors.white,
                    ))
                  : movies.isEmpty
                      ? Center(
                          child: Text(
                            "Không tìm thấy phim",
                            style: TextStyle(color: Colors.white),
                          ),
                        )
                      : ListView.builder(
                          itemCount: movies.length,
                          itemBuilder: (context, index) {
                            Movie movie = movies[index];
                            return ListTile(
                              onTap: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            DetailMovieScreen(movie: movie)));
                              },
                              leading: Image.network(
                                movie.poster,
                                width: 100,
                                height: 150,
                                fit: BoxFit.cover,
                              ),
                              title: Text(
                                movie.title,
                                style: TextStyle(color: Colors.white),
                              ),
                              subtitle: Text(
                                movie.year.toString(),
                                style: TextStyle(color: Colors.red),
                              ),
                            );
                          },
                        ))
        ],
      ),
    );
  }
}

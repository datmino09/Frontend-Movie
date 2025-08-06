import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:movie_app/model/Catagories.dart';
import 'package:movie_app/model/Movie.dart';
import 'package:movie_app/screen/user/detail_movie_screen.dart';
import 'package:http/http.dart' as http;
import 'package:movie_app/config.dart';

class MovieListByCategoriesScreen extends StatefulWidget {
  MovieListByCategoriesScreen({super.key, required this.category});
  Catagories category;
  @override
  State<MovieListByCategoriesScreen> createState() =>
      _MovieListByCategoriesScreenState();
}

class _MovieListByCategoriesScreenState
    extends State<MovieListByCategoriesScreen> {
  List<Movie> movies = [];
  bool is_loading = false;
  bool is_loaddingMore = false;
  int currentPage = 1;
  bool hasMoreData = true;
  Future<void> getMovieByCategory() async {
    if(is_loading || !hasMoreData) return;
    setState(() {
      if(movies.isEmpty) is_loading = true;
      else is_loaddingMore = true;
    });
    try {
      final res = await http
          .get(Uri.parse("${ApiConfig.baseUrl}/movie/${widget.category.id}?page=$currentPage"));
      if (res.statusCode == 200) {
        Map<String, dynamic> data = jsonDecode(res.body);
        List<dynamic> moviesData = data["movies"];
        List<Movie> newMovies = moviesData.map((json) => Movie.fromJson(json)).toList();
        setState(() {
          if (newMovies.length< 10) {
            hasMoreData = false;
          } 
            movies.addAll(newMovies);
            currentPage++;
        });
      } else {
        print("Lỗi: ${res.statusCode}");
      }
    } catch (e) {
      print("Lỗi kết nối: $e");
    }
    setState(() {
      is_loading = false;
      is_loaddingMore = false;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getMovieByCategory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          widget.category.name,
          style: TextStyle(color: Colors.white),
        ),
        leading: BackButton(
          color: Colors.white,
        ),
        backgroundColor: Colors.transparent,
      ),
      body: is_loading
          ? Center(
              child: CircularProgressIndicator(
                color: Colors.white,
              ),
            )
          : movies.isEmpty
              ? Center(
                  child: Text(
                    "Không tìm thấy phim",
                    style: TextStyle(color: Colors.white),
                  ),
                )
              :  ListView.builder(
            itemCount: hasMoreData
                ? movies.length + 1
                : movies.length,
            itemBuilder: (context, index) {
              if (index < movies.length) {
                Movie movie = movies[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context)=>DetailMovieScreen(movie: movie) ));
                  },
                  child: ListTile(
                    leading: Image.network(
                      movie.poster,
                      width: 100,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 100,
                          height: 60,
                          color: Colors.grey[900],
                          child: Icon(Icons.error, color: Colors.white),
                        );
                      },
                    ),
                    title: Text(movie.title,
                        style: TextStyle(color: Colors.white)),
                    subtitle: Text(movie.year.toString(),
                        style: TextStyle(color: Colors.white)),
                  ),
                );
              } else {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Center(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: is_loaddingMore ? null : getMovieByCategory,
                      child: is_loaddingMore
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text("Đang tải..."),
                              ],
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text("Xem thêm phim"),
                                SizedBox(width: 4),
                                Icon(
                                  Icons.arrow_downward,
                                  size: 16,
                                ),
                              ],
                            ),
                    ),
                  ),
                );
              }
            },
          ),
        
    );
  }
}

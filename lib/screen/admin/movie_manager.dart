import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:movie_app/model/Catagories.dart';
import 'package:movie_app/model/Movie.dart';
import 'package:http/http.dart' as http;
import 'package:movie_app/config.dart';
import 'package:movie_app/screen/admin/add_movie_screen.dart';
import 'package:movie_app/screen/admin/update_movie_screen.dart';

class MovieManager extends StatefulWidget {
  const MovieManager({super.key});

  @override
  State<MovieManager> createState() => _MovieManagerState();
}

class _MovieManagerState extends State<MovieManager> {
  List<Movie> movies = [];
  int currentPage = 1;
  bool isLoadingMore = false;
  bool hasMoreData = true;
  int? selectedCategory;
  List<Catagories> listCategories = [];
  TextEditingController searchController = new TextEditingController();
  @override
  void initState() {
    // TODO: implement initState
    fetchDataCatagories();
    fetchDataMovie();
  }

  Future<void> fetchDataCatagories() async {
    try {
      final response =
          await http.get(Uri.parse("${ApiConfig.baseUrl}/categories"));
      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        setState(() {
          listCategories =
              data.map((json) => Catagories.fromJson(json)).toList();
        });
      } else {
        print("Lỗi khi lấy dữ liệu: ${response.statusCode}");
      }
    } catch (e) {
      print("Lỗi kết nối: $e");
    }
  }

  Future<void> fetchDataMovie() async {
    if (isLoadingMore || !hasMoreData) return;
    try {
      setState(() {
        isLoadingMore = true;
      });
      final response;
      if (searchController.text.isNotEmpty) {
        response = await http.get(Uri.parse(
            "${ApiConfig.baseUrl}/movie/search?keyword=${searchController.text}&page=$currentPage&limit=10"));
      } else if (selectedCategory == null) {
        response = await http.get(
            Uri.parse("${ApiConfig.baseUrl}/movie?page=$currentPage&limit=10"));
      } else {
        response = await http.get(Uri.parse(
            "${ApiConfig.baseUrl}/movie/${selectedCategory}?page=$currentPage&limit=10"));
      }
      if (response.statusCode == 200) {
        Map<String, dynamic> data = jsonDecode(response.body);
        List<dynamic> moviesData = data["movies"];
        List<Movie> newMovies =
            moviesData.map((json) => Movie.fromJson(json)).toList();
        setState(() {
          if (newMovies.length < 10) {
            hasMoreData = false;
          }
          movies.addAll(newMovies);
          currentPage++;
        });
      } else {
        print("Lỗi khi lấy dữ liệu: ${response.statusCode}");
      }
      setState(() {
        isLoadingMore = false;
      });
    } catch (e) {
      print("Lỗi kết nối: $e");
    }
  }

  Future<void> deleteMovie(movieId) async {
    try {
      final response =
          await http.delete(Uri.parse("${ApiConfig.baseUrl}/movie/$movieId"));
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Xóa thành công")),
        );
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
          content: Text(
              "Bạn có chắc muốn xóa phim này không? (Lưu ý: Các tập phim của phim này cũng sẽ bị xóa)"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text("Hủy"),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await deleteMovie(deleteId);
                setState(() {
                  currentPage = 1;
                  hasMoreData = true;
                  movies.clear();
                });
                fetchDataMovie();
              },
              child: Text("Xóa", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Search_Movie(),
        SizedBox(
          height: 20,
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Text(
                "Lọc phim",
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(
                width: 10,
              ),
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: selectedCategory,
                  dropdownColor: Colors.black,
                  style: TextStyle(color: Colors.white),
                  items: listCategories.map((category) {
                    return DropdownMenuItem<int>(
                      value: category.id,
                      child: Text(category.name,
                          style: TextStyle(color: Colors.white)),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value;
                      currentPage = 1;
                      hasMoreData = true;
                      movies.clear();
                      searchController.text = "";
                    });
                    fetchDataMovie();
                  },
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 20,
        ),
        Padding(
          padding: const EdgeInsets.all(20.0),
          child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red, foregroundColor: Colors.white),
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => AddMovieScreen(
                              listCatagories: listCategories,
                            )));
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Thêm phim  "),
                  Icon(
                    Icons.add,
                    color: Colors.white,
                  )
                ],
              )),
        ),
        SizedBox(
          height: 20,
        ),
        Expanded(
          child: ListView.builder(
            itemCount: hasMoreData ? movies.length + 1 : movies.length,
            itemBuilder: (context, index) {
              if (index < movies.length) {
                Movie movie = movies[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => UpdateMovieScreen(
                                movie: movie, listCatagories: listCategories)));
                  },
                  onLongPress: () {
                    _confirmDelete(movie.id);
                    fetchDataMovie();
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
                      onPressed: isLoadingMore ? null : fetchDataMovie,
                      child: isLoadingMore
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
        )
      ],
    );
  }

  Widget _Search_Movie() {
    return Padding(
      padding: EdgeInsets.only(top: 20, bottom: 5),
      child: TextField(
        controller: searchController,
        style: TextStyle(color: Colors.white),
        onChanged: (value) {
          setState(() {
            currentPage = 1;
            hasMoreData = true;
            movies.clear();
            selectedCategory = null;
          });
          fetchDataMovie();
        },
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
            fillColor: Colors.grey[900]),
      ),
    );
  }
}

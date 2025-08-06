import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:movie_app/model/Catagories.dart';
import 'package:movie_app/config.dart';
import 'package:movie_app/model/Movie.dart';
import 'package:movie_app/screen/login_and_register_screen.dart';
import 'package:movie_app/screen/user/detail_movie_screen.dart';
import 'package:movie_app/screen/user/movie_list_by_categories_screen.dart';
import 'package:movie_app/screen/user/search_movie_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Catagories> listCatagories = [];
  List<Movie> listMovie = [];
  String? username;
  @override
  void initState() {
    // TODO: implement initState
    fetchDataCatagories();
    fetchDataMovie();
    checkLoginStatus();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> fetchDataCatagories() async {
    try {
      final url = Uri.parse("${ApiConfig.baseUrl}/categories");
      final response = await http.get(url);

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        setState(() {
          listCatagories =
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
    try {
      final url = Uri.parse("${ApiConfig.baseUrl}/movie");
      final response = await http.get(url);
      if (response.statusCode == 200) {
        Map<String, dynamic> data = jsonDecode(response.body);
        List<dynamic> movies = data["movies"];
        setState(() {
          listMovie = movies.map((json) => Movie.fromJson(json)).toList();
        });
      } else {
        print("Lỗi khi lấy dữ liệu: ${response.statusCode}");
      }
    } catch (e) {
      print("Lỗi kết nối: $e");
    }
  }

  Future<void> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString("username");
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    setState(() {
      username = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        title: Text(
          "Movie App",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => SearchMovieScreen()));
              },
              icon: Icon(
                Icons.search,
                color: Colors.white,
                size: 30,
              )),
          username == null ? _buildLoginIcon(context) : _buildUserInfo(),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _TabCatagories(),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Phim mới cập nhật",
                    style: TextStyle(color: Colors.white, fontSize: 20),
                  )
                ],
              ),
            ),
            _Banner_Movie(),
            SizedBox(
              height: 10,
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Đề xuất cho bạn",
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  )
                ],
              ),
            ),
            _ListViewMovie(),
          ],
        ),
      ),
    );
  }

  Widget _TabCatagories() {
    return Padding(
        padding: const EdgeInsets.all(8.0),
        child: SizedBox(
          height: 50,
          child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: listCatagories.length,
              itemBuilder: (context, index) {
                return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    MovieListByCategoriesScreen(
                                        category: listCatagories[index])));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[900],
                      ),
                      child: Text(listCatagories[index].name,
                          style: TextStyle(color: Colors.white)),
                    ));
              }),
        ));
  }

  Widget _Banner_Movie() {
    return Container(
      height: 200,
      child: PageView.builder(
        itemCount: listMovie.length,
        controller: PageController(viewportFraction: 0.9),
        itemBuilder: (context, index) {
          return Stack(
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>
                              DetailMovieScreen(movie: listMovie[index])));
                },
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    image: DecorationImage(
                        image: NetworkImage(listMovie[index].poster),
                        fit: BoxFit.cover),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(15)),
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.8),
                        Colors.transparent
                      ],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                  child: Text(
                    listMovie[index].title,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _ListViewMovie() {
    return GridView.builder(
        shrinkWrap: true,
        itemCount: listMovie.length,
        physics: NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2 / 3),
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          DetailMovieScreen(movie: listMovie[index])));
            },
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        image: DecorationImage(
                            image: NetworkImage(listMovie[index].image,),
                            fit: BoxFit.cover)
                
                            ),
                  ),
                ),
                SizedBox(
                  height: 5,
                ),
                Text(
                  listMovie[index].title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white),
                )
              ],
            ),
          );
        });
  }

  Widget _buildLoginIcon(BuildContext context) {
    return IconButton(
        onPressed: () async {
          final result = await Navigator.push(
              context, MaterialPageRoute(builder: (context) => LoginScreen()));

          if (result == true) {
            checkLoginStatus();
          }
        },
        icon: Icon(
          Icons.account_circle_outlined,
          color: Colors.white,
          size: 30,
        ));
  }

  Widget _buildUserInfo() {
    return PopupMenuButton(
      color: Colors.black,
      elevation: 10,
      shadowColor: Colors.grey[900],
      icon: CircleAvatar(
        backgroundColor: Colors.red,
        child: Text(
          username![0].toUpperCase(),
          style: TextStyle(color: Colors.white),
        ),
      ),
      itemBuilder: (context) => [
        PopupMenuItem(
          child: Text(
            "Tài khoản: $username",
            style: TextStyle(color: Colors.white),
          ),
        ),
        PopupMenuItem(
          child: TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              Future.delayed(Duration(milliseconds: 300), () {
                _logout();
              });
            },
            icon: Icon(Icons.logout, color: Colors.red),
            label: Text("Đăng xuất"),
          ),
        ),
      ],
    );
  }
}

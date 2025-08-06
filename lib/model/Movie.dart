
import 'package:flutter/foundation.dart';

class Movie {
  int id;
  String title ;
  String des;
  String image;
  String poster;
  int year;
  int category_id;
  bool is_series;
  Movie({required this.id, required this.title, required this.des, required this.image, required this.poster, required this.year, required this.category_id, required this.is_series});
  factory Movie.fromJson(Map<String,dynamic>json){
    return Movie(id: json['movie_id'], title: json['title'], des: json['description'], image: json['image'], poster: json['poster'], year: json['year'], category_id: json['category_id'], is_series: json['is_series']);
  }
}
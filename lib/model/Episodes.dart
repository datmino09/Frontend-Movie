// [
//   {
//     "id": 1,
//     "name": "FULL",
//     "video_url": "https://vip.opstream15.com/20250302/50107_b796d0e1/index.m3u8",
//     "movie_id": 1
//   }
// ]
class Episodes {
  int id;
  String name;
  String video_url;
  int movie_id;
  Episodes(
      {required this.id,
      required this.name,
      required this.movie_id,
      required this.video_url});
  factory Episodes.fromJson(Map<String, dynamic> json) {
    return Episodes(
        id: json['id'],
        name: json['name'],
        movie_id: json['movie_id'],
        video_url: json['video_url']);
  }
}

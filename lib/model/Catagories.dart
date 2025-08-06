class Catagories {
  int id;
  String name;
  Catagories({required this.id, required this.name});
  factory Catagories.fromJson(Map<String, dynamic> json) {
    return Catagories(id: json['category_id'],name: json['name']);
  }
}
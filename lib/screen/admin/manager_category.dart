import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:movie_app/config.dart';
import 'dart:convert';

import 'package:movie_app/model/Catagories.dart';

class CategoryManager extends StatefulWidget {
  const CategoryManager({super.key});

  @override
  State<CategoryManager> createState() => _CategoryManagerState();
}

class _CategoryManagerState extends State<CategoryManager> {
  List<Catagories> categories = [];
  final TextEditingController nameController = TextEditingController();
  int? editingId;

  @override
  void initState() {
    super.initState();
    fetchCategories();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> fetchCategories() async {
    final res = await http.get(Uri.parse("${ApiConfig.baseUrl}/categories"));
    if (res.statusCode == 200) {
      List data = json.decode(res.body);
      if (!mounted) return;
      setState(() {
        categories = data.map((e) => Catagories.fromJson(e)).toList();
      });
    }
  }

  Future<void> addCategory() async {
    if (nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Không để trống tên danh mục")),
      );
      return;
    }
    final res = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/categories"),
      headers: {"Content-Type": "application/json"},
      body: json.encode({"name": nameController.text}),
    );
    if (res.statusCode == 200) {
      nameController.clear();
      fetchCategories();
    }
  }

  Future<void> updateCategory(int id) async {
    final res = await http.put(
      Uri.parse("${ApiConfig.baseUrl}/categories/$id"),
      headers: {"Content-Type": "application/json"},
      body: json.encode({"name": nameController.text}),
    );
    if (res.statusCode == 200) {
      nameController.clear();
      setState(() => editingId = null);
      fetchCategories();
    }
  }

  Future<void> deleteCategory(int id) async {
    final res =
        await http.delete(Uri.parse("${ApiConfig.baseUrl}/categories/$id"));
    if (res.statusCode == 200) {
      fetchCategories();
    }
  }

  void startEdit(Catagories category) {
    nameController.text = category.name;
    setState(() => editingId = category.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        title: const Text("Quản lý danh mục",
            style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              style: const TextStyle(color: Colors.white),
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Tên danh mục",
                labelStyle: const TextStyle(color: Colors.white),
                enabledBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white70),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    editingId == null ? Icons.add : Icons.save,
                    color: Colors.white,
                  ),
                  onPressed: () {
                    if (editingId == null) {
                      addCategory();
                    } else {
                      updateCategory(editingId!);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return Card(
                    color: Colors.grey[850],
                    child: ListTile(
                      title: Text(category.name,
                          style: const TextStyle(color: Colors.white)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.white),
                            onPressed: () => startEdit(category),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => deleteCategory(category.id),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}

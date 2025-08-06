import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:movie_app/screen/admin/panel_screen.dart';
import 'package:movie_app/screen/user/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:movie_app/config.dart';

class LoginScreen extends StatelessWidget {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  Future<void> loginAccount(BuildContext context) async {
    if(usernameController.text.isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vui lòng nhập tên đăng nhập')),
      );
      return;
    }
    if(passwordController.text.isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vui lòng nhập mật khẩu')),
      );
      return;
    }
    try{
      final response = await http.post(
      Uri.parse("${ApiConfig.baseUrl}/login"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": usernameController.text,
        "password": passwordController.text
      }),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success']) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("role", data["role"]);
        if (data["role"] == "admin") {
          await prefs.setInt("adminid", data["data"]["admin_id"]);
          await prefs.setString("username", data["data"]["username"]);
           Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (contenx) => PanelScreen()),
                (route) => false);
        } else if (data["role"] == "user"){
          await prefs.setInt("userid", data["data"]["user_id"]);
          await prefs.setString("username", data["data"]["username"]);
           Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (contenx) => HomeScreen()),
                (route) => false);
        }
      }else{
        showMessageDialog(context, "Sai tên đăng nhập hoặc mật khẩu");
      }
    } else {
      showMessageDialog(context, "Đăng nhập thất bại");
    }
    }catch(error){
      print(error);
    }
  }

  void showMessageDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Thông báo"),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("OK"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: BackButton(
            color: Colors.white,
          ),
          title: Text(
            "Đăng Nhập",
            style: TextStyle(color: Colors.white),
          )),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: usernameController,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                  hintText: "Tài khoản",
                  hintStyle: TextStyle(color: Colors.white)),
            ),
            TextField(
              controller: passwordController,
              style: TextStyle(color: Colors.white),
              obscureText: true,
              decoration: InputDecoration(
                  hintText: "Mật khẩu",
                  hintStyle: TextStyle(color: Colors.white)),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                loginAccount(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text(
                "Đăng Nhập",
                style: TextStyle(color: Colors.white),
              ),
            ),
            TextButton(
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => RegisterScreen()));
                },
                child: RichText(
                  text: TextSpan(
                      text: "Chưa có tài khoản? ",
                      style: TextStyle(color: Colors.white),
                      children: [
                        TextSpan(
                            text: "Đăng ký ngay!",
                            style: TextStyle(color: Colors.red))
                      ]),
                )),
          ],
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  Future<void>register() async{
    if(usernameController.text.isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vui lòng nhập tên đăng nhập')),
      );
      return;
    }
    if(passwordController.text.isEmpty){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Vui lòng nhập mật khẩu')),
      );
      return;
    }
    if(passwordController.text != confirmPasswordController.text){
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nhập lại mật khẩu không khớp')),
      );
      return;
    }
    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/register"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': usernameController.text,
          'password': passwordController.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'])),
        );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => LoginScreen()),
          );
              } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? 'Đăng ký thất bại')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi kết nối: $e')),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: BackButton(
            color: Colors.white,
          ),
          title: Text(
            "Đăng ký",
            style: TextStyle(color: Colors.white),
          )),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: usernameController,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Tài khoản",
                hintStyle: TextStyle(color: Colors.white),
              ),
            ),
            TextField(
              controller: passwordController,
              obscureText: true,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                  hintText: "Mật khẩu",
                  hintStyle: TextStyle(color: Colors.white)),
            ),
            TextField(
              controller: confirmPasswordController,
              obscureText: true,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                  hintText: "Nhập lại mật khẩu",
                  hintStyle: TextStyle(color: Colors.white)),
            ),
            SizedBox(height: 20),
            ElevatedButton(
                onPressed: () {
                  register();
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: Text(
                  "Đăng ký",
                  style: TextStyle(color: Colors.white),
                )),
            TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: RichText(
                    text: TextSpan(
                        text: "Bạn đã có tài khoản? ",
                        style: TextStyle(color: Colors.white),
                        children: [
                      TextSpan(
                        text: "Đăng nhập ngay!",
                        style: TextStyle(color: Colors.red),
                      )
                    ])))
          ],
        ),
      ),
    );
  }
}

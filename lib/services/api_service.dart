import 'package:dio/dio.dart';
import '../models/post_model.dart';

class ApiService {

  final Dio _dio = Dio(
    BaseOptions(
        baseUrl: "https://jsonplaceholder.typicode.com",
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "User-Agent": "Flutter-App"
        }
    ),
  );

  Future<List<PostModel>> fetchPosts() async {

    final response = await _dio.get("/posts");

    print("Status Code: ${response.statusCode}");

    if (response.statusCode == 200) {
      List data = response.data;
      return data.map((e) => PostModel.fromJson(e)).toList();
    } else {
      throw Exception("Invalid Response");
    }
  }
}

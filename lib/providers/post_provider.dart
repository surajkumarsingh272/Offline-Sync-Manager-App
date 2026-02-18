import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import '../models/post_model.dart';
import '../services/api_service.dart';
import '../database/database_helper.dart';
import '../services/connectivity_service.dart';

class PostProvider extends ChangeNotifier {

  final ApiService _apiService = ApiService();
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final ConnectivityService _connectivity = ConnectivityService();

  List<PostModel> posts = [];

  bool isLoading = false;
  bool isOffline = false;
  bool isSyncing = false;
  String? error;

  Future<void> loadPosts() async {

    isLoading = true;
    notifyListeners();

    try {

      if (await _connectivity.isConnected()) {
        print("🌐 Internet Available");

        isOffline = false;

        final apiPosts = await _apiService.fetchPosts();
        print("📡 API Data Fetched: ${apiPosts.length}");
        for (var post in apiPosts) {
          await _dbHelper.insertOrUpdate(post);
        }

        posts = await _dbHelper.getPosts();
        print("💾 Loaded from DB: ${posts.length}");

      } else {
        print("📴 No Internet → Loading Local DB");
        isOffline = true;
        posts = await _dbHelper.getPosts();
      }

    } catch (e) {
      print("❌ Error: $e");
      isOffline = true;
      error = e.toString();
      posts = await _dbHelper.getPosts();
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> syncData() async {
    print("🔄 Sync Started");
    if (!await _connectivity.isConnected()) {
      print("❌ No Internet → Sync Cancelled");
      return;
    }

    isSyncing = true;
    notifyListeners();

    try {

      final apiPosts = await _apiService.fetchPosts();
      print("📡 Sync API Count: ${apiPosts.length}");
      final localPosts = await _dbHelper.getPosts();
      print("💾 Local DB Count: ${localPosts.length}");

      final localMap = {
        for (var post in localPosts) post.id: post
      };

      for (var apiPost in apiPosts) {

        if (!localMap.containsKey(apiPost.id)) {
          print("➕ New Post Added: ${apiPost.id}");
          await _dbHelper.insertOrUpdate(apiPost);

        } else {

          final localPost = localMap[apiPost.id]!;

          if (localPost.title != apiPost.title || localPost.body != apiPost.body) {
            print("✏ Updating Post: ${apiPost.id}");
            await _dbHelper.insertOrUpdate(apiPost);
          }
        }
      }

      posts = await _dbHelper.getPosts();
      isOffline = false;

    } catch (e) {
      error = e.toString();
    }
    print("✅ Sync Completed");
    isSyncing = false;
    notifyListeners();
  }
  ConnectivityResult _connectionType = ConnectivityResult.none;

  ConnectivityResult get connectionType => _connectionType;

  PostProvider() {

    _connectivity.connectionStream.listen((results) {

      if (results.contains(ConnectivityResult.wifi)) {
        _connectionType = ConnectivityResult.wifi;
      } else if (results.contains(ConnectivityResult.mobile)) {
        _connectionType = ConnectivityResult.mobile;
      } else {
        _connectionType = ConnectivityResult.none;
      }

      if (_connectionType != ConnectivityResult.none) {
        syncData();
      }

      notifyListeners();
    });
  }
}




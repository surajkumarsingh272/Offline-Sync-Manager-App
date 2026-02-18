import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:offline_sync_manager_app/providers/post_provider.dart';
import 'package:offline_sync_manager_app/screens/home_screen.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => PostProvider()..loadPosts(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home:HomeScreen(),debugShowCheckedModeBanner: false,
    );
  }
}


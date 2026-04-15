import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'repository/todo_repository.dart';
import 'ui/app_shell.dart';
import 'viewmodel/todo_view_model.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = TodoRepository();
    const seed = Color(0xFFA7C7E7); // pastel blue
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Todo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F8FC),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF3F4FB),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: MultiProvider(
        providers: [
          Provider<TodoRepository>.value(value: repository),
          ChangeNotifierProvider<TodoViewModel>(
            create: (_) => TodoViewModel(repository: repository),
          ),
        ],
        child: const AppShell(),
      ),
    );
  }
}

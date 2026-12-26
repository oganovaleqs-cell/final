import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/favorites_storage.dart';
import 'data/shopping_storage.dart';
import 'data/theme_storage.dart';
import 'providers/favorites_provider.dart';
import 'providers/shopping_list_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final favoritesProvider = FavoritesProvider(FavoritesStorage());
  final themeProvider = ThemeProvider(ThemeStorage());
  final shoppingProvider = ShoppingListProvider(ShoppingStorage());

  await Future.wait([
    favoritesProvider.init(),
    themeProvider.init(),
    shoppingProvider.init(),
  ]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: favoritesProvider),
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: shoppingProvider),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeProvider>().themeMode;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Recipes App',
      themeMode: themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.orange,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.orange,
        brightness: Brightness.dark,
      ),
      home: const MainScreen(),
    );
  }
}
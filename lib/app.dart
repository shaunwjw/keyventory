import 'package:flutter/material.dart';
import 'presentation/inventory/inventory_screen.dart';
import 'presentation/builds/build_detail_screen.dart';
import 'presentation/builds/builds_list_screen.dart';

class KeyventoryApp extends StatelessWidget {
  const KeyventoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Keyventory',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color.fromARGB(255, 179, 169, 168),
      ),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0; // 0 as "Inventory" page is the default page when the app starts

  static const _screens = [
    InventoryScreen(),
    BuildDetailScreen(),
    BuildsListScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // indexedstack (keeps each tab alive when you switch away)
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2),
              label: 'Inventory'),
          NavigationDestination(
              icon: Icon(Icons.build_outlined),
              selectedIcon: Icon(Icons.build),
              label: 'Build Details'),
          NavigationDestination(
              icon: Icon(Icons.list_alt_outlined),
              selectedIcon: Icon(Icons.list_alt),
              label: 'Builds List'),
        ],
      ),
    );
  }
}


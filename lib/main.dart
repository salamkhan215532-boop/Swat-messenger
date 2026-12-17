import 'package:flutter/material.dart';

void main() {
  runApp(const SwatApp());
}

class SwatApp extends StatelessWidget {
  const SwatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SWAT Messenger',
      theme: ThemeData(
        colorSchemeSeed: Colors.green,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7F5),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  final titles = [
    'SWAT Messenger',
    'SWAT News',
    'Updates',
    'Calls',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        title: Text(titles[selectedIndex]),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: SwatSearch(),
              );
            },
          ),
        ],
      ),

      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.green),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.forum, size: 45, color: Colors.white),
                  SizedBox(height: 10),
                  Text(
                    'SWAT MESSENGER',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.groups),
              title: const Text('Communities'),
              onTap: () => openPage(
                const SimplePage(title: 'Communities'),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.smart_toy),
              title: const Text('SWAT AI'),
              onTap: () => openPage(
                const SimplePage(title: 'SWAT AI'),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () => openPage(
                const SimplePage(title: 'Settings'),
              ),
            ),
          ],
        ),
      ),

      body: IndexedStack(
        index: selectedIndex,
        children: const [
          ChatsPage(),
          NewsPage(),
          UpdatesPage(),
          CallsPage(),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        onPressed: () {
          openPage(const SimplePage(title: 'SWAT AI Assistant'));
        },
        icon: const Icon(Icons.smart_toy),
        label: const Text('SWAT AI'),
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat),
            label: 'Chats',
          ),
          NavigationDestination(
            icon: Icon(Icons.newspaper),
            label: 'News',
          ),
          NavigationDestination(
            icon: Icon(Icons.circle_outlined),
            label: 'Updates',
          ),
          NavigationDestination(
            icon: Icon(Icons.call_outlined),
            label: 'Calls',
          ),
        ],
      ),
    );
  }

  void openPage(Widget page) {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }
}

class ChatsPage extends StatelessWidget {
  const ChatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat, size: 80, color: Colors.green),
          SizedBox(height: 15),
          Text(
            'Welcome to SWAT',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 10),
          Text('Connect • Chat • Share'),
          SizedBox(height: 10),
          Text('اردو • پښتو • English'),
          SizedBox(height: 20),
          Text('No conversations yet'),
        ],
      ),
    );
  }
}

class NewsPage extends StatelessWidget {
  const NewsPage({super.key});

  final sources = const [
    'BBC News',
    'Al Jazeera',
    'Reuters',
    'DW News',
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          '🌍 World News',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        for (final source in sources)
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.green,
                child: Icon(Icons.newspaper, color: Colors.white),
              ),
              title: Text(source),
              subtitle: const Text('News source'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$source will be connected soon')),
                );
              },
            ),
          ),
        const SizedBox(height: 15),
        const Text(
          'Latest news will appear here after connecting news feeds.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class UpdatesPage extends StatelessWidget {
  const UpdatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.circle_outlined, size: 75, color: Colors.green),
          SizedBox(height: 15),
          Text('SWAT Updates', style: TextStyle(fontSize: 23)),
          Text('Share your moments with friends'),
        ],
      ),
    );
  }
}

class CallsPage extends StatelessWidget {
  const CallsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.call, size: 75, color: Colors.green),
          SizedBox(height: 15),
          Text('SWAT Calls', style: TextStyle(fontSize: 23)),
          Text('Audio and video calling will be added'),
        ],
      ),
    );
  }
}

class SimplePage extends StatelessWidget {
  final String title;

  const SimplePage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Text(
          '$title\nComing Soon',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 23),
        ),
      ),
    );
  }
}

class SwatSearch extends SearchDelegate<String> {
  @override
  String get searchFieldLabel => 'Search SWAT';

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, ''),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return Center(child: Text('Search: $query'));
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return const Center(
      child: Text('Search people, news and chats'),
    );
  }
}

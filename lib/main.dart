import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const SwatApp());
}

const olive = Color(0xFF667744);
const dark = Color(0xFF171D16);
const gold = Color(0xFFC5A45A);
const bg = Color(0xFF252D20);

class SwatApp extends StatelessWidget {
  const SwatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SWAT',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: olive,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: dark,
          foregroundColor: gold,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class CamoBackground extends StatelessWidget {
  final Widget child;

  const CamoBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: CamoPainter(),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class CamoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(17);

    final colors = [
      const Color(0xFF252D20),
      const Color(0xFF35412A),
      const Color(0xFF46513A),
      const Color(0xFF171D16),
      const Color(0xFF596047),
    ];

    for (int i = 0; i < 100; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final w = 20 + random.nextDouble() * 90;
      final h = 15 + random.nextDouble() * 65;

      final paint = Paint()
        ..color = colors[random.nextInt(colors.length)]
            .withOpacity(0.55);

      final path = Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(
          x + w,
          y - h,
          x + w,
          y + h,
        )
        ..quadraticBezierTo(
          x,
          y + h * 2,
          x - w / 2,
          y + h / 2,
        )
        ..close();

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  final pages = const [
    ChatsPage(),
    NewsPage(),
    UpdatesPage(),
    CallsPage(),
  ];

  final titles = [
    'SWAT',
    'WORLD INTELLIGENCE',
    'UPDATES',
    'CALL CENTER',
  ];

  void openPage(Widget page) {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(
              Icons.shield,
              color: gold,
              size: 29,
            ),
            const SizedBox(width: 10),
            Text(
              titles[selectedIndex],
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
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
        backgroundColor: dark,
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: bg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(
                    Icons.shield,
                    color: gold,
                    size: 55,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'SWAT',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: gold,
                      letterSpacing: 4,
                    ),
                  ),
                  Text('TACTICAL COMMUNICATION'),
                ],
              ),
            ),

            drawerItem(
              Icons.groups,
              'Communities',
              () => openPage(
                const SimplePage(title: 'Communities'),
              ),
            ),

            drawerItem(
              Icons.smart_toy,
              'SWAT AI',
              () => openPage(
                const SimplePage(title: 'SWAT AI'),
              ),
            ),

            drawerItem(
              Icons.settings,
              'Settings',
              () => openPage(
                const SettingsPage(),
              ),
            ),

            drawerItem(
              Icons.info_outline,
              'About SWAT',
              () => openPage(
                const SimplePage(title: 'About SWAT'),
              ),
            ),
          ],
        ),
      ),

      body: CamoBackground(
        child: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: olive,
        foregroundColor: Colors.white,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const SimplePage(title: 'SWAT AI'),
            ),
          );
        },
        child: const Icon(Icons.smart_toy),
      ),

      bottomNavigationBar: NavigationBar(
        backgroundColor: dark,
        indicatorColor: olive,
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
            icon: Icon(Icons.public),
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
}

Widget drawerItem(
  IconData icon,
  String title,
  VoidCallback action,
) {
  return ListTile(
    leading: Icon(icon, color: gold),
    title: Text(title),
    onTap: action,
  );
}

class ChatsPage extends StatelessWidget {
  const ChatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final names = [
      'SWAT Support',
      'New Contact',
      'Friends Group',
    ];

    final icons = [
      Icons.support_agent,
      Icons.person_add,
      Icons.groups,
    ];

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text(
          'COMMUNICATION CENTER',
          style: TextStyle(
            color: gold,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 15),

        for (int i = 0; i < names.length; i++)
          Card(
            color: const Color(0xFF303A29),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: olive,
                child: Icon(icons[i], color: Colors.white),
              ),
              title: Text(names[i]),
              subtitle: Text(
                i == 0 ? 'SWAT Communication' :
                i == 1 ? 'Start a conversation' :
                'Group communication',
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                color: gold,
                size: 16,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(
                      name: names[i],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class ChatScreen extends StatefulWidget {
  final String name;

  const ChatScreen({super.key, required this.name});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();

  final messages = <String>[];

  void sendMessage() {
    if (controller.text.trim().isEmpty) return;

    setState(() {
      messages.add(controller.text.trim());
      controller.clear();
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name),
      ),
      body: CamoBackground(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  return Align(
                    alignment: Alignment.centerRight,
                    child: Card(
                      color: olive,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(messages[index]),
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(10),
              color: dark,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        hintText: 'Write a message...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: sendMessage,
                    icon: const Icon(
                      Icons.send,
                      color: gold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NewsPage extends StatelessWidget {
  const NewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sources = [
      'BBC News',
      'Al Jazeera',
      'Reuters',
      'DW News',
    ];

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text(
          'GLOBAL NEWS NETWORK',
          style: TextStyle(
            color: gold,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),

        for (final source in sources)
          Card(
            color: bg,
            child: ListTile(
              leading: const Icon(
                Icons.public,
                color: gold,
                size: 32,
              ),
              title: Text(source),
              subtitle: const Text('International News'),
              trailing: const Icon(Icons.arrow_forward),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '$source feed integration is next',
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class UpdatesPage extends StatelessWidget {
  const UpdatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.camera_alt,
            color: gold,
            size: 65,
          ),
          const SizedBox(height: 15),
          const Text(
            'SWAT UPDATES',
            style: TextStyle(
              color: gold,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text('Share your moments'),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Status feature is next'),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Create Update'),
          ),
        ],
      ),
    );
  }
}

class CallsPage extends StatelessWidget {
  const CallsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.phone_in_talk,
            size: 70,
            color: gold,
          ),
          const SizedBox(height: 15),
          const Text(
            'SWAT CALL CENTER',
            style: TextStyle(
              fontSize: 23,
              color: gold,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text('Audio and video communication'),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Calling service will be connected next',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.call),
            label: const Text('Start Call'),
          ),
        ],
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool notifications = true;
  bool darkMode = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.notifications),
            title: const Text('Notifications'),
            value: notifications,
            onChanged: (value) {
              setState(() => notifications = value);
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode),
            title: const Text('Dark Mode'),
            value: darkMode,
            onChanged: (value) {
              setState(() => darkMode = value);
            },
          ),
          const ListTile(
            leading: Icon(Icons.language),
            title: Text('Language'),
            subtitle: Text('Urdu • Pashto • English'),
          ),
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
      appBar: AppBar(title: Text(title)),
      body: CamoBackground(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.shield,
                size: 75,
                color: gold,
              ),
              const SizedBox(height: 15),
              Text(
                title.toUpperCase(),
                style: const TextStyle(
                  fontSize: 25,
                  color: gold,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text('SWAT TACTICAL NETWORK'),
            ],
          ),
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
    return Center(
      child: Text('Search results: $query'),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return const Center(
      child: Text(
        'Search people, chats and news',
      ),
    );
  }
}

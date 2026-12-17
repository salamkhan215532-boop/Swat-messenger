import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const SwatApp());
}

// SWAT PREMIUM COLOR SYSTEM
const dark = Color(0xFF101216);
const panel = Color(0xFF1B1F25);
const cardColor = Color(0xFF222831);
const gold = Color(0xFFFFC857);
const white = Color(0xFFF2F3F5);
const muted = Color(0xFF9CA3AF);
const border = Color(0xFF343B45);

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
          seedColor: gold,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: dark,
          foregroundColor: white,
          elevation: 0,
        ),
        cardTheme: const CardThemeData(
          color: cardColor,
          elevation: 0,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

// CAMOUFLAGE BACKGROUND

class CamoBackground extends StatelessWidget {
  final Widget child;

  const CamoBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: CamoPainter(),
          ),
        ),
        Positioned.fill(
          child: child,
        ),
      ],
    );
  }
}

class CamoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(25);

    final colors = [
      const Color(0xFF20252A),
      const Color(0xFF30363B),
      const Color(0xFF171B20),
      const Color(0xFF3B4144),
      const Color(0xFF292D31),
    ];

    for (int i = 0; i < 140; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;

      final w = 25 + random.nextDouble() * 85;
      final h = 20 + random.nextDouble() * 60;

      final paint = Paint()
        ..color = colors[random.nextInt(colors.length)]
            .withOpacity(0.75);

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
          x - w,
          y + h,
        )
        ..close();

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// MAIN HOME PAGE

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
    'GLOBAL NEWS',
    'UPDATES',
    'CALL CENTER',
  ];

  void openPage(Widget page) {
    Navigator.pop(context);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => page,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              height: 38,
              width: 38,
              decoration: BoxDecoration(
                color: gold,
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(
                Icons.shield,
                color: dark,
                size: 25,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titles[selectedIndex],
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    letterSpacing: 2,
                  ),
                ),
                const Text(
                  'TACTICAL COMMUNICATION',
                  style: TextStyle(
                    color: muted,
                    fontSize: 8,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.search,
              color: gold,
              size: 27,
            ),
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
        backgroundColor: panel,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              height: 190,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF343A40),
                    Color(0xFF111419),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.all(20),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(
                    Icons.shield,
                    size: 55,
                    color: gold,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'SWAT',
                    style: TextStyle(
                      color: gold,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 5,
                    ),
                  ),
                  Text(
                    'TACTICAL COMMUNICATION NETWORK',
                    style: TextStyle(
                      color: white,
                      fontSize: 9,
                      letterSpacing: 1,
                    ),
                  ),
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
        backgroundColor: gold,
        foregroundColor: dark,
        elevation: 8,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const SimplePage(title: 'SWAT AI'),
            ),
          );
        },
        child: const Icon(
          Icons.smart_toy,
          size: 28,
        ),
      ),

      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF111419),
        indicatorColor: gold.withOpacity(0.18),
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(
              Icons.chat_bubble_outline,
              color: muted,
            ),
            selectedIcon: Icon(
              Icons.chat,
              color: gold,
            ),
            label: 'Chats',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.public,
              color: muted,
            ),
            selectedIcon: Icon(
              Icons.public,
              color: gold,
            ),
            label: 'News',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.circle_outlined,
              color: muted,
            ),
            selectedIcon: Icon(
              Icons.circle,
              color: gold,
            ),
            label: 'Updates',
          ),
          NavigationDestination(
            icon: Icon(
              Icons.call_outlined,
              color: muted,
            ),
            selectedIcon: Icon(
              Icons.call,
              color: gold,
            ),
            label: 'Calls',
          ),
        ],
      ),
    );
  }
}

// DRAWER ITEM

Widget drawerItem(
  IconData icon,
  String title,
  VoidCallback action,
) {
  return ListTile(
    leading: Icon(
      icon,
      color: gold,
      size: 24,
    ),
    title: Text(
      title,
      style: const TextStyle(
        color: white,
        fontWeight: FontWeight.w600,
      ),
    ),
    trailing: const Icon(
      Icons.arrow_forward_ios,
      color: muted,
      size: 14,
    ),
    onTap: action,
  );
}

// CHATS PAGE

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
      Icons.person_add_alt_1,
      Icons.groups,
    ];

    final descriptions = [
      'Official SWAT communication',
      'Start a new conversation',
      'Group communication',
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'COMMUNICATION CENTER',
          style: TextStyle(
            color: gold,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'Stay Connected.',
          style: TextStyle(
            color: white,
            fontSize: 27,
            fontWeight: FontWeight.w900,
          ),
        ),

        const SizedBox(height: 18),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              colors: [
                Color(0xFF343A40),
                Color(0xFF171B20),
              ],
            ),
            border: Border.all(
              color: gold.withOpacity(0.4),
            ),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.shield,
                color: gold,
                size: 40,
              ),
              SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WELCOME TO SWAT',
                      style: TextStyle(
                        color: gold,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Your communication network',
                      style: TextStyle(
                        color: white,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        const Text(
          'YOUR CONNECTIONS',
          style: TextStyle(
            color: muted,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),

        const SizedBox(height: 12),

        for (int i = 0; i < names.length; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: border,
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(10),
              leading: CircleAvatar(
                radius: 25,
                backgroundColor: gold,
                child: Icon(
                  icons[i],
                  color: dark,
                  size: 25,
                ),
              ),
              title: Text(
                names[i],
                style: const TextStyle(
                  color: white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                descriptions[i],
                style: const TextStyle(
                  color: muted,
                  fontSize: 11,
                ),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                color: gold,
                size: 15,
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

// CHAT SCREEN

class ChatScreen extends StatefulWidget {
  final String name;

  const ChatScreen({
    super.key,
    required this.name,
  });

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
                padding: const EdgeInsets.all(14),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  return Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: gold,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        messages[index],
                        style: const TextStyle(
                          color: dark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            Container(
              padding: const EdgeInsets.all(12),
              color: panel,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      style: const TextStyle(
                        color: white,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Write a message...',
                        hintStyle: const TextStyle(
                          color: muted,
                        ),
                        filled: true,
                        fillColor: dark,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  IconButton(
                    onPressed: sendMessage,
                    style: IconButton.styleFrom(
                      backgroundColor: gold,
                    ),
                    icon: const Icon(
                      Icons.send,
                      color: dark,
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

// NEWS PAGE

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

    final icons = [
      Icons.language,
      Icons.public,
      Icons.newspaper,
      Icons.travel_explore,
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'GLOBAL NEWS NETWORK',
          style: TextStyle(
            color: gold,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'World at a Glance',
          style: TextStyle(
            color: white,
            fontSize: 26,
            fontWeight: FontWeight.w900,
          ),
        ),

        const SizedBox(height: 18),

        for (int i = 0; i < sources.length; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: border,
              ),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: gold,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icons[i],
                  color: dark,
                  size: 27,
                ),
              ),
              title: Text(
                sources[i],
                style: const TextStyle(
                  color: white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: const Text(
                'International News Source',
                style: TextStyle(
                  color: muted,
                  fontSize: 11,
                ),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                color: gold,
                size: 15,
              ),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '$sources[i] feed integration is next',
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

// UPDATES PAGE

class UpdatesPage extends StatelessWidget {
  const UpdatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 100,
            width: 100,
            decoration: BoxDecoration(
              color: panel,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: gold,
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.camera_alt,
              color: gold,
              size: 55,
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'SWAT UPDATES',
            style: TextStyle(
              color: gold,
              fontSize: 25,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Share your moments',
            style: TextStyle(
              color: muted,
            ),
          ),

          const SizedBox(height: 25),

          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: gold,
              foregroundColor: dark,
              padding: const EdgeInsets.symmetric(
                horizontal: 25,
                vertical: 14,
              ),
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Status feature is coming next',
                  ),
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

// CALLS PAGE

class CallsPage extends StatelessWidget {
  const CallsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 110,
            width: 110,
            decoration: BoxDecoration(
              color: panel,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: gold,
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.phone_in_talk,
              color: gold,
              size: 60,
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'SWAT CALL CENTER',
            style: TextStyle(
              fontSize: 23,
              color: gold,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Audio and video communication',
            style: TextStyle(
              color: muted,
            ),
          ),

          const SizedBox(height: 25),

          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: gold,
              foregroundColor: dark,
              padding: const EdgeInsets.symmetric(
                horizontal: 25,
                vertical: 14,
              ),
            ),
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

// SETTINGS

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
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          SwitchListTile(
            secondary: const Icon(
              Icons.notifications,
              color: gold,
            ),
            title: const Text('Notifications'),
            value: notifications,
            activeThumbColor: gold,
            onChanged: (value) {
              setState(() {
                notifications = value;
              });
            },
          ),

          SwitchListTile(
            secondary: const Icon(
              Icons.dark_mode,
              color: gold,
            ),
            title: const Text('Dark Mode'),
            value: darkMode,
            activeThumbColor: gold,
            onChanged: (value) {
              setState(() {
                darkMode = value;
              });
            },
          ),

          const ListTile(
            leading: Icon(
              Icons.language,
              color: gold,
            ),
            title: Text('Language'),
            subtitle: Text(
              'Urdu • Pashto • English',
            ),
          ),
        ],
      ),
    );
  }
}

// SIMPLE PAGES

class SimplePage extends StatelessWidget {
  final String title;

  const SimplePage({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: CamoBackground(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.shield,
                size: 85,
                color: gold,
              ),

              const SizedBox(height: 20),

              Text(
                title.toUpperCase(),
                style: const TextStyle(
                  fontSize: 26,
                  color: gold,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'SWAT COMMUNICATION NETWORK',
                style: TextStyle(
                  color: white,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// SEARCH

class SwatSearch extends SearchDelegate<String> {
  @override
  String get searchFieldLabel => 'Search SWAT';

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return Center(
      child: Text(
        'Search results: $query',
      ),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return const Center(
      child: Text(
        'Search people, chats and news',
        style: TextStyle(
          color: muted,
        ),
      ),
    );
  }
}

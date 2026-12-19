import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const SwatApp());
}

const dark = Color(0xFF101216);
const panel = Color(0xFF1B1F25);
const cardColor = Color(0xFF222831);
const gold = Color(0xFFFFC857);
const white = Color(0xFFF2F3F5);
const muted = Color(0xFF9CA3AF);
const border = Color(0xFF343B45);

final db = FirebaseFirestore.instance;
final auth = FirebaseAuth.instance;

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
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: auth.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingPage();
        }

        if (snapshot.data == null) {
          return const AuthPage();
        }

        return const ProfileGate();
      },
    );
  }
}

class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: dark,
      body: Center(
        child: CircularProgressIndicator(color: gold),
      ),
    );
  }
}

class ProfileGate extends StatelessWidget {
  const ProfileGate({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = auth.currentUser!.uid;

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: db.collection('users').doc(uid).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingPage();
        }

        if (snapshot.hasError) {
          return ErrorPage(message: snapshot.error.toString());
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const UsernameSetupPage();
        }

        final username = snapshot.data!.data()?['username'] as String?;

        if (username == null || username.isEmpty) {
          return const UsernameSetupPage();
        }

        return HomePage(username: username);
      },
    );
  }
}

class ErrorPage extends StatelessWidget {
  final String message;

  const ErrorPage({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: dark,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            message,
            style: const TextStyle(color: white),
          ),
        ),
      ),
    );
  }
}
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLogin = true;
  bool loading = false;

  Future<void> submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ای میل اور پاس ورڈ درج کریں')),
      );
      return;
    }

    setState(() => loading = true);

    try {
      if (isLogin) {
        await auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        await auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'خرابی پیش آگئی')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }

    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CamoBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.shield, size: 75, color: gold),
                const SizedBox(height: 15),
                const Text(
                  'SWAT',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: gold,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 35),
                Text(
                  isLogin ? 'اکاؤنٹ میں داخل ہوں' : 'نیا اکاؤنٹ بنائیں',
                  style: const TextStyle(fontSize: 21, color: white),
                ),
                const SizedBox(height: 22),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'ای میل',
                    prefixIcon: Icon(Icons.email),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'پاس ورڈ',
                    prefixIcon: Icon(Icons.lock),
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: loading ? null : submit,
                    child: loading
                        ? const CircularProgressIndicator()
                        : Text(isLogin ? 'لاگ اِن' : 'اکاؤنٹ بنائیں'),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => isLogin = !isLogin);
                  },
                  child: Text(
                    isLogin
                        ? 'نیا اکاؤنٹ بنانا ہے؟ یہاں دبائیں'
                        : 'پہلے سے اکاؤنٹ ہے؟ لاگ اِن کریں',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class UsernameSetupPage extends StatefulWidget {
  const UsernameSetupPage({super.key});

  @override
  State<UsernameSetupPage> createState() => _UsernameSetupPageState();
}

class _UsernameSetupPageState extends State<UsernameSetupPage> {
  final controller = TextEditingController();
  bool loading = false;

  Future<void> saveUsername() async {
    String username = controller.text.trim().toLowerCase();

    if (username.startsWith('@')) {
      username = username.substring(1);
    }

    if (!RegExp(r'^[a-z0-9_]{3,20}$').hasMatch(username)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('یوزرنیم 3 سے 20 حروف کا ہو، صرف انگریزی حروف، نمبر یا _ استعمال کریں'),
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final user = auth.currentUser!;
      final usernameRef = db.collection('usernames').doc(username);
      final profileRef = db.collection('users').doc(user.uid);

      await db.runTransaction((transaction) async {
        final existing = await transaction.get(usernameRef);

        if (existing.exists) {
          throw Exception('یہ یوزرنیم پہلے سے استعمال ہو رہا ہے');
        }

        transaction.set(usernameRef, {
          'uid': user.uid,
          'username': username,
          'usernameLower': username,
        });

        transaction.set(profileRef, {
          'uid': user.uid,
          'username': username,
          'usernameLower': username,
          'createdAt': FieldValue.serverTimestamp(),
        });
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    }

    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CamoBackground(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.person_pin, size: 65, color: gold),
                const SizedBox(height: 20),
                const Text(
                  'اپنا یوزرنیم بنائیں',
                  style: TextStyle(fontSize: 23, color: white),
                ),
                const SizedBox(height: 12),
                const Text(
                  'دوسرے لوگ آپ کو اسی نام سے تلاش کریں گے۔',
                  style: TextStyle(color: muted),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 25),
                TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    labelText: 'مثلاً saghi_shinwari',
                    prefixText: '@',
                    prefixIcon: Icon(Icons.alternate_email),
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: loading ? null : saveUsername,
                    child: loading
                        ? const CircularProgressIndicator()
                        : const Text('محفوظ کریں'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CamoBackground extends StatelessWidget {
  final Widget child;

  const CamoBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: CamoPainter(),
      child: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: child,
      ),
    );
  }
}

class CamoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    final colors = [
      const Color(0xFF202820),
      const Color(0xFF293126),
      const Color(0xFF171D18),
      const Color(0xFF343A2A),
    ];

    for (int i = 0; i < 45; i++) {
      paint.color = colors[i % colors.length];
      final x = (i * 83.0) % size.width;
      final y = (i * 127.0) % size.height;

      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: 65 + (i % 4) * 15,
          height: 35 + (i % 3) * 12,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
class HomePage extends StatefulWidget {
  final String username;

  const HomePage({super.key, required this.username});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  final titles = ['Chats', 'News', 'Updates', 'Calls'];

  @override
  Widget build(BuildContext context) {
    final pages = [
      const ChatsPage(),
      const NewsPage(),
      const UpdatesPage(),
      const CallsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'SWAT • ${titles[selectedIndex]}',
          style: const TextStyle(
            color: gold,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: gold),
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
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: dark),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.shield, size: 48, color: gold),
                  const SizedBox(height: 10),
                  const Text(
                    'SWAT',
                    style: TextStyle(
                      color: gold,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '@${widget.username}',
                    style: const TextStyle(color: muted),
                  ),
                ],
              ),
            ),
            drawerItem(Icons.people, 'Communities', () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SimplePage(title: 'Communities'),
                ),
              );
            }),
            drawerItem(Icons.smart_toy, 'SWAT AI', () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SimplePage(title: 'SWAT AI'),
                ),
              );
            }),
            drawerItem(Icons.settings, 'Settings', () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SettingsPage(),
                ),
              );
            }),
            drawerItem(Icons.info, 'About SWAT', () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SimplePage(title: 'About SWAT'),
                ),
              );
            }),
            drawerItem(Icons.logout, 'Logout', () async {
              Navigator.pop(context);
              await auth.signOut();
            }),
          ],
        ),
      ),
      body: pages[selectedIndex],
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel,
        selectedIndex: selectedIndex,
        indicatorColor: gold.withValues(alpha: 0.2),
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Chats',
          ),
          NavigationDestination(
            icon: Icon(Icons.newspaper),
            label: 'News',
          ),
          NavigationDestination(
            icon: Icon(Icons.update),
            label: 'Updates',
          ),
          NavigationDestination(
            icon: Icon(Icons.call),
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
  VoidCallback onTap,
) {
  return ListTile(
    leading: Icon(icon, color: gold),
    title: Text(title, style: const TextStyle(color: white)),
    onTap: onTap,
  );
}

class ChatsPage extends StatelessWidget {
  const ChatsPage({super.key});

  Future<void> openChat(
    BuildContext context,
    String peerUid,
  ) async {
    try {
      final chatId = await createOrGetChat(peerUid);

      if (!context.mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatScreen(
            chatId: chatId,
            peerName: 'SWAT Contact',
          ),
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = auth.currentUser!.uid;

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db
          .collection('chats')
          .where('participants', arrayContains: uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              snapshot.error.toString(),
              style: const TextStyle(color: white),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: gold),
          );
        }

        final chats = snapshot.data?.docs ?? [];

        if (chats.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.chat_bubble_outline, size: 65, color: gold),
                SizedBox(height: 15),
                Text(
                  'ابھی کوئی چیٹ موجود نہیں',
                  style: TextStyle(color: muted, fontSize: 17),
                ),
                SizedBox(height: 8),
                Text(
                  'نیا رابطہ تلاش کرنے کے لیے اوپر سرچ دبائیں۔',
                  style: TextStyle(color: muted),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: chats.length,
          itemBuilder: (context, index) {
            final data = chats[index].data();
            final participants =
                List<String>.from(data['participants'] ?? []);

            final peerUid = participants.firstWhere(
              (id) => id != uid,
              orElse: () => '',
            );

            if (peerUid.isEmpty) {
              return const SizedBox.shrink();
            }

            final lastMessage =
                data['lastMessage']?.toString() ?? 'پیغام بھیجیں';

            return Card(
              margin: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 5,
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: dark,
                  child: Icon(Icons.person, color: gold),
                ),
                title: const Text(
                  'SWAT Contact',
                  style: TextStyle(
                    color: white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: muted),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  color: gold,
                  size: 16,
                ),
                onTap: () => openChat(context, peerUid),
              ),
            );
          },
        );
      },
    );
  }
}

String makeChatId(String uid1, String uid2) {
  final participants = [uid1, uid2]..sort();
  return '${participants[0]}_${participants[1]}';
}

Future<String> createOrGetChat(String peerUid) async {
  final currentUid = auth.currentUser!.uid;

  if (currentUid == peerUid) {
    throw Exception('آپ اپنا یوزرنیم استعمال نہیں کر سکتے');
  }

  final chatId = makeChatId(currentUid, peerUid);
  final chatRef = db.collection('chats').doc(chatId);

  final existing = await chatRef.get();

  if (!existing.exists) {
    await chatRef.set({
      'participants': [currentUid, peerUid],
      'createdAt': FieldValue.serverTimestamp(),
      'lastMessage': '',
      'lastMessageAt': FieldValue.serverTimestamp(),
    });
  }

  return chatId;
}
class ChatScreen extends StatefulWidget {
  final String chatId;
  final String peerName;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.peerName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  bool sending = false;

  Future<void> sendMessage() async {
    final text = controller.text.trim();

    if (text.isEmpty || sending) return;

    setState(() => sending = true);

    try {
      final uid = auth.currentUser!.uid;
      final chatRef = db.collection('chats').doc(widget.chatId);
      final messageRef = chatRef.collection('messages').doc();

      final batch = db.batch();

      batch.set(messageRef, {
        'text': text,
        'senderId': uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      batch.update(chatRef, {
        'lastMessage': text,
        'lastMessageAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();
      controller.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }

    if (mounted) setState(() => sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final uid = auth.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.peerName,
          style: const TextStyle(color: gold),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<
                QuerySnapshot<Map<String, dynamic>>>(
              stream: db
                  .collection('chats')
                  .doc(widget.chatId)
                  .collection('messages')
                  .orderBy('createdAt')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      snapshot.error.toString(),
                      style: const TextStyle(color: white),
                    ),
                  );
                }

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: gold),
                  );
                }

                final messages = snapshot.data?.docs ?? [];

                if (messages.isEmpty) {
                  return const Center(
                    child: Text(
                      'گفت چیت شروع کریں',
                      style: TextStyle(color: muted),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index].data();
                    final mine = message['senderId'] == uid;

                    return Align(
                      alignment: mine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth:
                              MediaQuery.of(context).size.width * 0.78,
                        ),
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: mine ? const Color(0xFF455334) : panel,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: border),
                        ),
                        child: Text(
                          message['text']?.toString() ?? '',
                          style: const TextStyle(
                            color: white,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
            color: panel,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'پیغام لکھیں...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: sending ? null : sendMessage,
                  icon: const Icon(Icons.send, color: gold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SwatSearch extends SearchDelegate<String> {
  @override
  String get searchFieldLabel => 'یوزرنیم تلاش کریں';

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, ''),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future: findUsername(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: gold),
          );
        }

        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'تلاش میں خرابی پیش آئی',
              style: TextStyle(color: white),
            ),
          );
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(
            child: Text(
              'یہ یوزرنیم موجود نہیں',
              style: TextStyle(color: muted),
            ),
          );
        }

        final data = snapshot.data!.data()!;
        final peerUid = data['uid'] as String;
        final username = data['username'] as String;

        if (peerUid == auth.currentUser!.uid) {
          return const Center(
            child: Text(
              'یہ آپ کا اپنا یوزرنیم ہے',
              style: TextStyle(color: muted),
            ),
          );
        }

        return ListTile(
          leading: const CircleAvatar(
            backgroundColor: dark,
            child: Icon(Icons.person, color: gold),
          ),
          title: Text(
            '@$username',
            style: const TextStyle(color: white),
          ),
          subtitle: const Text(
            'چیٹ شروع کرنے کے لیے دبائیں',
            style: TextStyle(color: muted),
          ),
          onTap: () async {
            final navigator = Navigator.of(context);

            try {
              final chatId = await createOrGetChat(peerUid);

              if (!context.mounted) return;

              close(context, '');
              navigator.push(
                MaterialPageRoute(
                  builder: (_) => ChatScreen(
                    chatId: chatId,
                    peerName: '@$username',
                  ),
                ),
              );
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.toString())),
                );
              }
            }
          },
        );
      },
    );
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> findUsername() {
    String username = query.trim().toLowerCase();

    if (username.startsWith('@')) {
      username = username.substring(1);
    }

    return db.collection('usernames').doc(username).get();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return const Center(
      child: Text(
        'مکمل یوزرنیم لکھ کر تلاش کریں',
        style: TextStyle(color: muted),
      ),
    );
  }
}

class NewsPage extends StatelessWidget {
  const NewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(title: 'News');
  }
}

class UpdatesPage extends StatelessWidget {
  const UpdatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(title: 'Updates');
  }
}

class CallsPage extends StatelessWidget {
  const CallsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(title: 'Calls');
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(title: 'Settings');
  }
}

class SimplePage extends StatelessWidget {
  final String title;

  const SimplePage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(color: gold)),
      ),
      body: Center(
        child: Text(
          title,
          style: const TextStyle(
            color: white,
            fontSize: 24,
          ),
        ),
      ),
    );
  }
}

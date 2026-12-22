import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'core/app_theme.dart';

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
      theme: swatTheme,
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

        if (snapshot.hasError) {
          return ErrorPage(message: snapshot.error.toString());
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

class ProfileGate extends StatefulWidget {
  const ProfileGate({super.key});

  @override
  State<ProfileGate> createState() => _ProfileGateState();
}

class _ProfileGateState extends State<ProfileGate> {
  String? migrationKey;
  Future<void>? migrationFuture;

  Future<void> ensurePublicProfile(
    String uid,
    String username,
  ) async {
    final ref = db.collection('publicProfiles').doc(uid);
    final doc = await ref.get();

    if (!doc.exists) {
      await ref.set({
        'uid': uid,
        'username': username,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> getMigration(String uid, String username) {
    final key = '${uid}_$username';

    if (migrationKey != key) {
      migrationKey = key;
      migrationFuture = ensurePublicProfile(uid, username);
    }

    return migrationFuture!;
  }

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

        return FutureBuilder<void>(
          future: getMigration(uid, username),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState ==
                ConnectionState.waiting) {
              return const LoadingPage();
            }

            if (profileSnapshot.hasError) {
              return ErrorPage(
                message: 'پروفائل محفوظ نہیں ہوسکا: '
                    '${profileSnapshot.error}',
              );
            }

            return HomePage(username: username);
          },
        );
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

  Future<void> resetPassword() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('پہلے اپنی ای میل درج کریں'),
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      await auth.sendPasswordResetEmail(email: email);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'پاس ورڈ بحال کرنے کا لنک آپ کی ای میل پر بھیج دیا گیا ہے',
            ),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'خرابی پیش آگئی')),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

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
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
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
                if (isLogin)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: loading ? null : resetPassword,
                      child: const Text('پاس ورڈ بھول گئے؟'),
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
  final usernameController = TextEditingController();
  bool loading = false;
  String error = '';

  Future<void> saveUsername() async {
    final username = usernameController.text.trim().toLowerCase();

    if (username.length < 3 || username.length > 20) {
      setState(() => error = 'یوزرنیم 3 سے 20 حروف کا ہونا چاہیے۔');
      return;
    }

    if (!RegExp(r'^[a-z0-9_]+$').hasMatch(username)) {
      setState(() => error = 'صرف انگریزی حروف، نمبر اور _ استعمال کریں۔');
      return;
    }

    setState(() {
      loading = true;
      error = '';
    });

    try {
      final user = auth.currentUser!;
      final uid = user.uid;

      final usernameRef = db.collection('usernames').doc(username);
      final userRef = db.collection('users').doc(uid);
      final publicRef = db.collection('publicProfiles').doc(uid);

      await db.runTransaction((transaction) async {
        final usernameDoc = await transaction.get(usernameRef);

        if (usernameDoc.exists) {
          throw Exception('یہ یوزرنیم پہلے سے موجود ہے۔');
        }

        transaction.set(usernameRef, {
          'uid': uid,
          'username': username,
          'createdAt': FieldValue.serverTimestamp(),
        });

        transaction.set(userRef, {
          'uid': uid,
          'username': username,
          'email': user.email,
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        transaction.set(publicRef, {
          'uid': uid,
          'username': username,
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e.toString().replaceAll('Exception: ', '');
        });
      }
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    super.dispose();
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
                const Icon(Icons.person_add_alt_1, size: 60, color: gold),
                const SizedBox(height: 20),
                const Text(
                  'اپنا یوزرنیم بنائیں',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    hintText: 'مثلاً swat_user',
                  ),
                ),
                const SizedBox(height: 12),
                if (error.isNotEmpty)
                  Text(error, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: loading ? null : saveUsername,
                  child: loading
                      ? const CircularProgressIndicator()
                      : const Text('محفوظ کریں'),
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
    return Container(
      decoration: const BoxDecoration(color: dark),
      child: CustomPaint(
        painter: CamoPainter(),
        child: child,
      ),
    );
  }
}

class CamoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF252D20).withOpacity(0.55)
      ..style = PaintingStyle.fill;

    for (double y = 0; y < size.height; y += 90) {
      for (double x = 0; x < size.width; x += 110) {
        final path = Path()
          ..moveTo(x, y + 10)
          ..quadraticBezierTo(x + 35, y - 15, x + 65, y + 20)
          ..quadraticBezierTo(x + 95, y + 55, x + 45, y + 65)
          ..quadraticBezierTo(x + 5, y + 55, x, y + 10)
          ..close();

        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class HomePage extends StatefulWidget {
  final String username;

  const HomePage({
    super.key,
    this.username = '',
  });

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

  final titles = const [
    'SWAT',
    'خبریں',
    'اپ ڈیٹس',
    'کالز',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[selectedIndex]),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SwatSearch()),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.shield, color: gold, size: 48),
                  const SizedBox(height: 12),
                  const Text(
                    'SWAT',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text('@${widget.username}'),
                ],
              ),
            ),
            drawerItem(Icons.person, 'پروفائل', () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SimplePage(title: 'پروفائل'),
                ),
              );
            }),
            drawerItem(Icons.settings, 'سیٹنگز', () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            }),
            drawerItem(Icons.logout, 'لاگ آؤٹ', () async {
              Navigator.pop(context);
              await auth.signOut();
            }),
          ],
        ),
      ),
      body: pages[selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat),
            label: 'چیٹ',
          ),
          NavigationDestination(
            icon: Icon(Icons.newspaper),
            label: 'خبریں',
          ),
          NavigationDestination(
            icon: Icon(Icons.update),
            label: 'اپ ڈیٹس',
          ),
          NavigationDestination(
            icon: Icon(Icons.call),
            label: 'کالز',
          ),
        ],
      ),
    );
  }
}

Widget drawerItem(IconData icon, String title, VoidCallback onTap) {
  return ListTile(
    leading: const Icon(Icons.circle, color: gold),
    title: Text(title),
    onTap: onTap,
  );
}

class ChatsPage extends StatelessWidget {
  const ChatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = auth.currentUser?.uid;

    if (uid == null) {
      return const Center(child: Text('لاگ اِن ضروری ہے'));
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: db
          .collection('chats')
          .where('members', arrayContains: uid)
          .orderBy('lastMessageAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('چیٹس لوڈ نہیں ہو سکیں'));
        }

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final chats = snapshot.data!.docs;

        if (chats.isEmpty) {
          return const Center(
            child: Text('ابھی کوئی چیٹ موجود نہیں۔'),
          );
        }

        return ListView.builder(
          itemCount: chats.length,
          itemBuilder: (context, index) {
            final chat = chats[index].data();
            final members = List<String>.from(chat['members'] ?? []);
            final otherUid = members.firstWhere(
              (id) => id != uid,
              orElse: () => '',
            );

            if (otherUid.isEmpty) {
              return const SizedBox.shrink();
            }

            return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              future: db.collection('publicProfiles').doc(otherUid).get(),
              builder: (context, userSnapshot) {
                final user = userSnapshot.data?.data();
                final username = user?['username'] ?? 'User';

                return ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: gold,
                    child: Icon(Icons.person, color: dark),
                  ),
                  title: Text(username),
                  subtitle: Text(chat['lastMessage'] ?? ''),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatScreen(
                          chatId: chats[index].id,
                          otherUid: otherUid,
                          otherUsername: username.toString(),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}

String makeChatId(String uid1, String uid2) {
  final ids = [uid1, uid2]..sort();
  return '${ids[0]}_${ids[1]}';
}

Future<String> createOrGetChat(String otherUid) async {
  final uid = auth.currentUser!.uid;
  final chatId = makeChatId(uid, otherUid);
  final ref = db.collection('chats').doc(chatId);

  final doc = await ref.get();

  if (!doc.exists) {
    await ref.set({
      'members': [uid, otherUid],
      'lastMessage': '',
      'lastMessageAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  return chatId;
}

class ChatScreen extends StatefulWidget {
  final String chatId;
  final String otherUid;
  final String otherUsername;

  const ChatScreen({
    super.key,
    required this.chatId,
    required this.otherUid,
    required this.otherUsername,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final messageController = TextEditingController();
  bool sending = false;

  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    if (text.isEmpty || sending) return;

    setState(() => sending = true);

    try {
      final uid = auth.currentUser!.uid;
      final chatRef = db.collection('chats').doc(widget.chatId);

      await chatRef.collection('messages').add({
        'senderId': uid,
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await chatRef.update({
        'lastMessage': text,
        'lastMessageAt': FieldValue.serverTimestamp(),
      });

      messageController.clear();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('پیغام نہیں بھیجا جاسکا: $e')),
        );
      }
    }

    if (mounted) setState(() => sending = false);
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uid = auth.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: Text(widget.otherUsername)),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: db
                  .collection('chats')
                  .doc(widget.chatId)
                  .collection('messages')
                  .orderBy('createdAt')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('پیغامات لوڈ نہیں ہوئے'));
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final data = messages[index].data();
                    final mine = data['senderId'] == uid;

                    return Align(
                      alignment: mine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        padding: const EdgeInsets.all(12),
                        constraints: const BoxConstraints(maxWidth: 280),
                        decoration: BoxDecoration(
                          color: mine ? const Color(0xFF465B35) : panel,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          data['text'] ?? '',
                          style: const TextStyle(color: white),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      decoration: const InputDecoration(
                        hintText: 'پیغام لکھیں...',
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: sending ? null : sendMessage,
                    icon: const Icon(Icons.send, color: gold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SwatSearch extends StatefulWidget {
  const SwatSearch({super.key});

  @override
  State<SwatSearch> createState() => _SwatSearchState();
}

class _SwatSearchState extends State<SwatSearch> {
  final controller = TextEditingController();
  bool loading = false;
  String error = '';
  List<Map<String, dynamic>> results = [];

  Future<void> searchUsers() async {
    final username = controller.text.trim().toLowerCase();

    if (username.isEmpty) return;

    setState(() {
      loading = true;
      error = '';
      results = [];
    });

    try {
      final result = await db.collection('usernames').doc(username).get();

      if (result.exists) {
        final data = result.data()!;
        final uid = data['uid'] as String?;

        if (uid != null && uid != auth.currentUser!.uid) {
          final userDoc =
              await db.collection('publicProfiles').doc(uid).get();

          if (userDoc.exists) {
            results.add(userDoc.data()!);
          } else {
            error = 'اس صارف کا عوامی پروفائل دستیاب نہیں۔';
          }
        } else if (uid == auth.currentUser!.uid) {
          error = 'یہ آپ کا اپنا یوزرنیم ہے۔';
        }
      } else {
        error = 'یہ یوزرنیم نہیں ملا۔';
      }
    } catch (e) {
      error = 'تلاش میں مسئلہ پیش آیا: $e';
    }

    if (mounted) setState(() => loading = false);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('صارف تلاش کریں')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'یوزرنیم لکھیں',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: loading ? null : searchUsers,
                ),
              ),
              onSubmitted: (_) => searchUsers(),
            ),
            const SizedBox(height: 15),
            if (loading) const CircularProgressIndicator(),
            if (error.isNotEmpty) Text(error),
            Expanded(
              child: ListView.builder(
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final user = results[index];
                  final username = user['username'] ?? 'User';
                  final otherUid = user['uid'] as String;

                  return ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.person),
                    ),
                    title: Text(username),
                    trailing: const Icon(Icons.chat),
                    onTap: () async {
                      try {
                        final chatId = await createOrGetChat(otherUid);

                        if (!context.mounted) return;

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(
                              chatId: chatId,
                              otherUid: otherUid,
                              otherUsername: username.toString(),
                            ),
                          ),
                        );
                      } catch (e) {
                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('چیٹ شروع نہیں ہوسکی: $e'),
                          ),
                        );
                      }
                    },
                  );
                },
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
    return const SimplePage(title: 'خبریں');
  }
}

class UpdatesPage extends StatelessWidget {
  const UpdatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(title: 'اپ ڈیٹس');
  }
}

class CallsPage extends StatelessWidget {
  const CallsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(title: 'کالز');
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(title: 'سیٹنگز');
  }
}

class SimplePage extends StatelessWidget {
  final String title;

  const SimplePage({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          title,
          style: const TextStyle(fontSize: 24, color: gold),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart'; 
import 'package:shared_preferences/shared_preferences.dart'; // <--- BARU: shared_preferences

// ================= DATA GLOBAL DENGAN PERSISTENSI ==================
class AppData {
  // Gunakan nilai default jika belum ada data tersimpan
  static String username = "admin";
  static String password = "123";

  // Kunci (Keys) untuk Shared Preferences
  static const String _userKey = 'user_username';
  static const String _passKey = 'user_password';

  // 1. FUNGSI UNTUK MEMUAT DATA SAAT APLIKASI DIBUKA
  static Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    // Jika ada data tersimpan, gunakan itu. Jika tidak, gunakan nilai default.
    username = prefs.getString(_userKey) ?? username;
    password = prefs.getString(_passKey) ?? password;
    
    // Optional: print untuk debugging
    // print('Data dimuat: U=$username, P=$password');
  }

  // 2. FUNGSI UNTUK MENYIMPAN DATA SAAT ADA PERUBAHAN
  static Future<void> saveNewCredentials(String newUsername, String newPassword) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Update data di memori
    username = newUsername;
    password = newPassword;
    
    // Simpan data ke penyimpanan lokal (persisten)
    await prefs.setString(_userKey, newUsername);
    await prefs.setString(_passKey, newPassword);
    
    // Optional: print untuk debugging  
    // print('Data disimpan: U=$username, P=$password');
  }
}

// ================= MAIN FUNCTION (ASYNC) ==================
void main() async { 
  // Pastikan Flutter sudah diinisialisasi sebelum memanggil loadData()
  WidgetsFlutterBinding.ensureInitialized();
  
  // MUAT DATA DARI DISK SEBELUM APLIKASI DIBUAT
  await AppData.loadData();
  
  runApp(const EduApp());
}

// ================= EDU APP (MENGELOLA TEMA) ==================
class EduApp extends StatefulWidget {
  const EduApp({super.key});

  // ignore: library_private_types_in_public_api
  static _EduAppState of(BuildContext context) => context.findAncestorStateOfType<_EduAppState>()!;

  @override
  // ignore: library_private_types_in_public_api
  _EduAppState createState() => _EduAppState();
}

class _EduAppState extends State<EduApp> {
  bool _isDarkMode = false; 

  void toggleTheme(bool isDark) {
    setState(() {
      _isDarkMode = isDark;
    });
  }
  
  bool get isDarkMode => _isDarkMode;

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Colors.deepPurple.shade600; 

    final baseTheme = ThemeData(
      primaryColor: primaryColor,
      colorScheme: ColorScheme.fromSeed(seedColor: primaryColor, primary: primaryColor),
      useMaterial3: true,
      textTheme: Typography.englishLike2021.apply(fontFamily: 'Roboto', bodyColor: Colors.black87),
      cardTheme: CardThemeData( 
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor, 
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          elevation: 0, 
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Edu App",
      
      // Light Theme
      theme: baseTheme.copyWith(
        brightness: Brightness.light,
        appBarTheme: baseTheme.appBarTheme.copyWith(
          color: primaryColor, 
          foregroundColor: Colors.white,
          elevation: 0, 
          centerTitle: false, 
        ),
      ),

      // Dark Theme
      darkTheme: baseTheme.copyWith(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.grey.shade900,
        cardColor: Colors.grey.shade800,
        appBarTheme: baseTheme.appBarTheme.copyWith(
          color: Colors.grey.shade900, 
          foregroundColor: Colors.white,
          elevation: 0, 
          centerTitle: false, 
        ),
        textTheme: Typography.englishLike2021.apply(fontFamily: 'Roboto', bodyColor: Colors.white70),
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor, 
          primary: primaryColor,
          brightness: Brightness.dark,
          surface: Colors.grey.shade800,
          onSurface: Colors.white70
        ),
        inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey.shade700)),
            enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.grey.shade700)),
            focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: primaryColor))
        )
      ),
      
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      
      home: const LoginPage(), 
    );
  }
}

// ================= LOGIN PAGE ==================
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  // ignore: library_private_types_in_public_api
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController user = TextEditingController();
  final TextEditingController pass = TextEditingController();

  @override
  void dispose() {
    user.dispose();
    pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.school, size: 90, color: Theme.of(context).primaryColor),
                const SizedBox(height: 20),
                Text("EDU APP", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor)),
                const SizedBox(height: 30),

                TextField(
                  controller: user,
                  decoration: const InputDecoration(labelText: "Username", border: OutlineInputBorder()),
                  style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
                ),
                const SizedBox(height: 15),

                TextField(
                  controller: pass,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder()),
                  style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
                ),
                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (user.text.trim() == AppData.username && pass.text.trim() == AppData.password) {
                        Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const Dashboard()));
                      } else {
                        // Debugging: Coba tampilkan kredensial yang diharapkan
                        // print('Coba login dengan U: ${user.text}, P: ${pass.text}');
                        // print('Kredensial tersimpan: U: ${AppData.username}, P: ${AppData.password}');
                        
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Username atau Password salah!")));
                      }
                    },
                    child: const Text("Login", style: TextStyle(fontSize: 16)),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ================= DASHBOARD ==================

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Row( 
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 250, 
            child: _DashboardSidebar(),
          ),
          Expanded(
            child: DashboardContent(),
          ),
        ],
      ),
    );
  }
}

// Widget Sidebar
class _DashboardSidebar extends StatelessWidget {
  const _DashboardSidebar();
  
  Widget _menuItem(BuildContext c, String title, bool isActive, Widget page) {
    final Color primaryColor = Theme.of(c).primaryColor;
    final Color activeColor = isActive ? primaryColor : Colors.transparent;
    final Color textColor = isActive 
      ? Colors.white 
      : Theme.of(c).textTheme.bodyLarge!.color ?? Colors.black87; 
    

    IconData icon;
    if (title == "Dashboard") {
      icon = Icons.dashboard;
    } else if (title == "Pelajaran") {
      icon = Icons.menu_book; 
    } else if (title == "Kuis") {
      icon = Icons.quiz;
    } else {
      icon = Icons.show_chart;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
      child: InkWell(
        onTap: () {
          if (!isActive) {
             Navigator.push(c, MaterialPageRoute(builder: (c) => page));
          } else {
            ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text('Anda sudah berada di $title')));
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
          decoration: BoxDecoration(
            color: activeColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(icon, color: textColor, size: 20),
              const SizedBox(width: 10),
              Text(title, style: TextStyle(color: textColor, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(2, 0)
          )
        ]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Icon(Icons.menu_book, size: 28, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                Text("EduLite", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor)),
              ],
            ),
          ),
          
          _menuItem(context, "Dashboard", true, const Dashboard()),
          _menuItem(context, "Pelajaran", false, const MateriPage()),
          _menuItem(context, "Kuis", false, const QuizPage()),
          _menuItem(context, "Perkembangan", false, const ProgressPage()),
          
          const Spacer(), 
          
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark ? Colors.grey.shade800 : Colors.grey.shade50, 
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Tips", style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge!.color)),
                  const Divider(height: 10, thickness: 0.5),
                  Text("Belajar secara teratur selama 25 menit, istirahat 5 menit. Tetap konsisten.", 
                       style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall!.color)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// Widget Konten Dashboard
class DashboardContent extends StatelessWidget {
  const DashboardContent({super.key});

  Widget _pointCard(BuildContext context, int points) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).brightness == Brightness.dark 
                   ? Colors.transparent 
                   : Colors.amber.withOpacity(0.2), 
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Total Poin Anda", style: TextStyle(fontSize: 16, color: Theme.of(context).textTheme.bodySmall!.color)),
              const SizedBox(height: 5),
              Text(
                "$points Poin", 
                style: TextStyle(
                  fontSize: 34, 
                  fontWeight: FontWeight.w900, 
                  color: Theme.of(context).primaryColor, 
                ),
              ),
              const SizedBox(height: 5),
              Text("Kumpulkan 500 poin untuk mendapatkan lencana emas!", style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall!.color)),
            ],
          ),
          const Icon(Icons.star, color: Colors.amber, size: 50),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const int currentPoints = 120; 

    return Container(
      color: Theme.of(context).scaffoldBackgroundColor, 
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header dengan Search dan Profil
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("EduLite — Aplikasi Pendidikan", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Theme.of(context).textTheme.bodyMedium!.color)),
                Row(
                  children: [
                    SizedBox(
                      width: 250,
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: "Cari pelajaran...",
                          suffixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: Theme.of(context).cardColor,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                        ),
                        style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
                      ),
                    ),
                    const SizedBox(width: 15),
                    ElevatedButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const ProfilePage())),
                      child: const Text("Profil"),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 30),
            
            // 2. KARTU POIN
            _pointCard(context, currentPoints), 
            
            const SizedBox(height: 30),

            // 3. Kolom Konten Utama
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.15),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Halo, Selamat Belajar 👋", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge!.color)),
                  Text("Pilih pelajaran atau kerjakan kuis untuk mengukur kemampuanmu.", style: TextStyle(color: Theme.of(context).textTheme.bodySmall!.color)),
                  const SizedBox(height: 30),
                  
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Pelajaran Populer
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Pelajaran Populer", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Theme.of(context).textTheme.bodyLarge!.color)),
                            const SizedBox(height: 15),
                            _pelajaranItem(context, "Pengenalan Matematika", "Operasi dasar, bilangan, dan pola.", const MateriPage()),
                            _pelajaranItem(context, "Bahasa Indonesia", "Menulis narasi, ejaan, dan tata bahasa.", const MateriPage()),
                            _pelajaranItem(context, "Sains: Energi", "Konsep energi, sumber, dan perubahan.", const MateriPage()),
                          ],
                        ),
                      ),
                      
                      const SizedBox(width: 30),
                      
                      // Kuis & Latihan
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Kuis & Latihan", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Theme.of(context).textTheme.bodyLarge!.color)),
                            const SizedBox(height: 15),
                            Text("Uji kemampuanmu dengan kuis singkat.", style: TextStyle(color: Theme.of(context).textTheme.bodySmall!.color)),
                            const SizedBox(height: 15),
                            
                            // Tombol Kuis
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const QuizPage())),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.all(20),
                                  side: BorderSide(color: Colors.grey.shade300, width: 2),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  foregroundColor: Theme.of(context).textTheme.bodyLarge!.color,
                                ),
                                child: const Text("Kuis Matematika Dasar", style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _pelajaranItem(BuildContext context, String title, String subtitle, Widget page) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge!.color)),
              Text(subtitle, style: TextStyle(color: Theme.of(context).textTheme.bodySmall!.color, fontSize: 13)),
            ],
          ),
          ElevatedButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => page)),
            child: const Text("Mulai"),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------

// ================= MATERI PAGE (DAN DETAIL) ==================
class MateriPage extends StatelessWidget {
  const MateriPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Materi Pembelajaran")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _card(context, "Matematika Dasar", "Operasi hitung, pecahan, aljabar"),
          _card(context, "Bahasa Indonesia", "Teks eksplanasi, narasi, literasi"),
          _card(context, "IPA", "Sistem tubuh, energi, ruang angkasa"),
          _card(context, "IPS", "Geografi, sejarah, ekonomi dasar"),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, String title, String subtitle) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(Icons.class_outlined, color: Theme.of(context).primaryColor),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge!.color)),
        subtitle: Text(subtitle, style: TextStyle(color: Theme.of(context).textTheme.bodySmall!.color)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MateriDetailPage(title: title, description: subtitle))),
      ),
    );
  }
}

class MateriDetailPage extends StatelessWidget {
  final String title;
  final String description;
  const MateriDetailPage({super.key, required this.title, required this.description});

  final List<String> _chapters = const [
    "Pengenalan Konsep Dasar",
    "Penerapan Praktis",
    "Latihan Soal dan Review",
    "Studi Kasus Lanjutan",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor)),
          const SizedBox(height: 12),
          Text('Deskripsi: $description', style: TextStyle(color: Theme.of(context).textTheme.bodySmall!.color)),
          const SizedBox(height: 18),
          Text('Daftar Bab:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).textTheme.bodyLarge!.color)),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              itemBuilder: (c, i) => ListTile(
                leading: Icon(Icons.radio_button_checked, color: Theme.of(context).primaryColor, size: 18),
                title: Text(_chapters[i], style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color)),
                subtitle: Text('Pelajari konsep utama bab ini.', style: TextStyle(color: Theme.of(context).textTheme.bodySmall!.color)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => BabDetailPage(babTitle: _chapters[i], parentTitle: title))),
              ),
              separatorBuilder: (_, __) => const Divider(),
              itemCount: _chapters.length,
            ),
          ),
        ]),
      ),
    );
  }
}

class BabDetailPage extends StatelessWidget {
  final String babTitle;
  final String parentTitle;
  const BabDetailPage({super.key, required this.babTitle, required this.parentTitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(babTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Materi: $parentTitle', style: TextStyle(fontSize: 16, color: Theme.of(context).textTheme.bodySmall!.color)),
            const SizedBox(height: 10),
            Text(babTitle, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge!.color)),
            const SizedBox(height: 20),
            Text(
              'Ini adalah konten inti dari bab. Misalnya, untuk Matematika Dasar - Pengenalan Konsep, Anda akan menemukan definisi bilangan, jenis-jenisnya, dan contoh soal sederhana. Tujuan dari bab ini adalah meletakkan fondasi pemahaman yang kuat.',
              textAlign: TextAlign.justify,
              style: TextStyle(height: 1.5, color: Theme.of(context).textTheme.bodyMedium!.color),
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: Colors.lightBlue.shade50, borderRadius: BorderRadius.circular(8)),
              child: const Row(children: [
                Icon(Icons.lightbulb_outline, color: Colors.orange),
                SizedBox(width: 10),
                Expanded(child: Text('Tips: Setelah ini, coba kerjakan kuis terkait untuk menguji pemahaman Anda.', style: TextStyle(color: Colors.black87))),
              ]),
            ),
            const SizedBox(height: 30),
            Center(
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bab Selesai ditandai! Mendapat 10 Poin.')));
                },
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Tandai Selesai'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------

// ================= QUIZ PAGE (DAN DETAIL) ==================
class QuizPage extends StatelessWidget {
  const QuizPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Quiz & Gamifikasi")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _quizItem(context, "Matematika - Dasar", Colors.red.shade700, Icons.calculate),
          _quizItem(context, "Bahasa Indonesia - Bacaan", Colors.green.shade700, Icons.book),
          _quizItem(context, "IPA - Hukum Newton", Colors.purple.shade700, Icons.science),
          _quizItem(context, "IPS - Sejarah Singkat", Colors.orange.shade700, Icons.public),
        ],
      ),
    );
  }

  Widget _quizItem(BuildContext context, String title, Color color, IconData icon) {
    return Card(
      elevation: 0, 
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color.withOpacity(0.5), width: 1), 
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        leading: Icon(icon, color: color, size: 32),
        title: Text(title, style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color, fontWeight: FontWeight.bold)),
        trailing: Icon(Icons.play_arrow, color: color, size: 30),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizPlayPage(title: title))),
      ),
    );
  }
}

class QuizPlayPage extends StatefulWidget {
  final String title;
  const QuizPlayPage({super.key, required this.title});

  @override
  State<QuizPlayPage> createState() => _QuizPlayPageState();
}

class _QuizPlayPageState extends State<QuizPlayPage> {
  int _score = 0;
  int _qIndex = 0;
  final List<Map<String, dynamic>> _questions = [
    {"q": "Berapakah hasil dari 2 + 3?", "options": ["4", "5", "6", "7"], "answer": 1},
    {"q": "Apa satuan baku untuk arus listrik?", "options": ["Newton", "Volt", "Ampere", "Liter"], "answer": 2},
    {"q": "Sinonim dari kata 'Agung' adalah?", "options": ["Kecil", "Mulya", "Jumbo", "Rendah"], "answer": 1},
    {"q": "Ibu kota negara Indonesia adalah?", "options": ["Surabaya", "Bandung", "Jakarta", "Medan"], "answer": 2},
  ];

  void _choose(int idx) {
    if ((_questions[_qIndex]['answer'] as int) == idx) _score += 10;
    
    if (_qIndex < _questions.length - 1) {
      setState(() => _qIndex += 1);
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => QuizResultPage(score: _score, totalQuestions: _questions.length, quizTitle: widget.title)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cur = _questions[_qIndex];
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Soal ${_qIndex + 1}/${_questions.length}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Theme.of(context).textTheme.bodySmall!.color)),
              const SizedBox(height: 15),
              Text(cur['q'] as String, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Theme.of(context).textTheme.bodyLarge!.color)),
              const SizedBox(height: 20),
              ...List.generate((cur['options'] as List).length, (i) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _choose(i),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).primaryColor, 
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text((cur['options'] as List)[i]),
                    ),
                  ),
                );
              }),
            ]),
          ),
        ),
      ),
    );
  }
}

class QuizResultPage extends StatelessWidget {
  final int score;
  final int totalQuestions;
  final String quizTitle;
  const QuizResultPage({super.key, required this.score, required this.totalQuestions, required this.quizTitle});

  @override
  Widget build(BuildContext context) {
    final int maxScore = totalQuestions * 10;
    final IconData icon;

    if (score == maxScore) {
      icon = Icons.star;
    } else if (score > (maxScore * 0.7)) {
      icon = Icons.emoji_events;
    } else {
      icon = Icons.sentiment_dissatisfied;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Kuis')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 80, color: score == maxScore ? Colors.amber : Theme.of(context).primaryColor.withOpacity(0.5)),
              const SizedBox(height: 20),
              Text('Kuis $quizTitle Selesai!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge!.color)),
              const SizedBox(height: 10),
              Text('Skor Akhir Anda:', style: TextStyle(fontSize: 18, color: Theme.of(context).textTheme.bodySmall!.color)),
              const SizedBox(height: 5),
              Text('$score Poin', style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: Theme.of(context).primaryColor)),
              Text('Dari $maxScore Poin Maksimal', style: TextStyle(fontSize: 14, color: Theme.of(context).textTheme.bodySmall!.color)),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Kembali ke Daftar Kuis'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------

// ================= LITERASI PAGE (Placeholder) ==================
class LiterasiPage extends StatelessWidget {
  const LiterasiPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Membaca Literasi")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buku(context, "Si Kancil", "Cerita rakyat"),
          _buku(context, "Laskar Pelangi", "Andrea Hirata"),
          _buku(context, "Bumi", "Tere Liye"),
        ],
      ),
    );
  }

  Widget _buku(BuildContext context, String title, String subtitle) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(Icons.book, color: Colors.brown),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge!.color)), 
        subtitle: Text(subtitle, style: TextStyle(color: Theme.of(context).textTheme.bodySmall!.color)), 
        trailing: const Icon(Icons.chrome_reader_mode, size: 16),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailPage(title: title, author: subtitle))),
      ),
    );
  }
}

class BookDetailPage extends StatelessWidget {
  final String title;
  final String author;
  const BookDetailPage({super.key, required this.title, required this.author});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)), 
      body: Padding(
        padding: const EdgeInsets.all(18.0), 
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, 
          children: [
            Text(title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge!.color)), 
            const SizedBox(height: 8), 
            Text('Penulis: $author', style: TextStyle(color: Theme.of(context).textTheme.bodySmall!.color)), 
            const SizedBox(height: 12), 
            Text(
              'Ini adalah ringkasan atau bagian awal dari buku. Di sini, pengguna dapat mulai membaca atau melihat bab-bab yang tersedia. Fitur ini bisa dikembangkan lebih lanjut dengan pembuat bookmark atau penanda progress membaca.',
              textAlign: TextAlign.justify,
              style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
            ),
          ]
        )
      )
    );
  }
}

// -------------------------------------------------------------

// ================= PROGRESS PAGE (DENGAN GRAFIK) ==================
class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  // Data dummy untuk grafik: [Pekan, Poin]
  static const List<Map<String, dynamic>> _weeklyData = [
    {'week': 'P1', 'points': 50},
    {'week': 'P2', 'points': 80},
    {'week': 'P3', 'points': 120},
    {'week': 'P4', 'points': 100},
    {'week': 'P5', 'points': 150},
  ];

  Widget _buildWeeklyBarChart(BuildContext context) {
    final Color primaryColor = Theme.of(context).primaryColor;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 20, right: 20, left: 10, bottom: 10),
        child: SizedBox(
          height: 250,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: 200, 
              barTouchData: BarTouchData(enabled: true),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(_weeklyData[value.toInt()]['week'], style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color, fontWeight: FontWeight.bold, fontSize: 14)),
                      );
                    },
                    reservedSize: 30,
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    interval: 50,
                    getTitlesWidget: (value, meta) {
                      return Text(value.toInt().toString(), style: TextStyle(color: Theme.of(context).textTheme.bodySmall!.color, fontSize: 10));
                    },
                  ),
                ),
              ),
              gridData: FlGridData(
                show: true,
                drawHorizontalLine: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
                  strokeWidth: 1,
                ),
              ),
              borderData: FlBorderData(
                show: true,
                border: Border(
                  bottom: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300, width: 1),
                  left: BorderSide(color: isDark ? Colors.grey.shade700 : Colors.grey.shade300, width: 1),
                ),
              ),
              barGroups: _weeklyData.asMap().entries.map((entry) {
                final int index = entry.key;
                final data = entry.value;
                return BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: data['points'].toDouble(),
                      color: primaryColor.withOpacity(0.8),
                      width: 20,
                      borderRadius: const BorderRadius.only(topLeft: Radius.circular(6), topRight: Radius.circular(6)),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int totalPoints = 120;
    final int lessonsCompleted = 7;
    final double avgScore = 75.5;
    const int targetPoints = 500;

    final double percent = (totalPoints / targetPoints).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(title: const Text("Peningkatan Belajar")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ringkasan Pencapaian', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge!.color)),
            const SizedBox(height: 12),
            Card(
              elevation: 0, 
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: Colors.grey.shade300, width: 1),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _progressRow('Total Poin', '$totalPoints Poin', Colors.amber, context),
                    const SizedBox(height: 12),
                    _progressRow('Materi Selesai', '$lessonsCompleted Materi', Colors.green, context),
                    const SizedBox(height: 12),
                    _progressRow('Rata-rata Kuis', '${avgScore.toStringAsFixed(1)}%', Colors.blue, context),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            
            Text('Peningkatan Poin Mingguan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge!.color)),
            const SizedBox(height: 12),
            _buildWeeklyBarChart(context), 

            const SizedBox(height: 18),
            Text('Progress Poin (Target $targetPoints)', style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge!.color)),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: LinearProgressIndicator(
                value: percent,
                minHeight: 18,
                backgroundColor: Theme.of(context).brightness == Brightness.dark ? Colors.grey.shade700 : Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
              ),
            ),
            const SizedBox(height: 5),
            Text('${(percent * 100).toStringAsFixed(0)}% telah dicapai', style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor)),

            const SizedBox(height: 18),
            Text('Aktivitas Terbaru', style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge!.color)),
            const SizedBox(height: 8),
            Card(child: ListTile(leading: const Icon(Icons.history, color: Colors.teal), title: Text('Menyelesaikan Kuis IPA - Skor 80', style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color)), subtitle: Text('1 Desember', style: TextStyle(color: Theme.of(context).textTheme.bodySmall!.color)))),
            Card(child: ListTile(leading: const Icon(Icons.history, color: Colors.teal), title: Text('Membaca "Si Kancil" selesai', style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color)), subtitle: Text('30 November', style: TextStyle(color: Theme.of(context).textTheme.bodySmall!.color)))),
          ],
        ),
      ),
    );
  }

  Widget _progressRow(String label, String value, Color color, BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(Icons.circle, size: 10, color: color),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color)),
          ],
        ),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge!.color)),
      ],
    );
  }
}

// -------------------------------------------------------------

// ================= PROFILE PAGE (SAVING PERMANENTLY) ==================
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  // ignore: library_private_types_in_public_api
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late TextEditingController _nameController;
  late TextEditingController _newPasswordController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: AppData.username);
    _newPasswordController = TextEditingController(); 
  }

  @override
  void dispose() {
    _nameController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  void _saveChanges() async { // <--- JADIKAN ASYNC
    String newName = _nameController.text.trim();
    String newPass = _newPasswordController.text.trim();

    if (newName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Nama tidak boleh kosong!")));
      return;
    }
    
    // Tentukan password yang akan disimpan: password baru jika diisi, atau password lama jika dikosongkan
    String passwordToSave = newPass.isNotEmpty ? newPass : AppData.password;

    // Panggil fungsi untuk menyimpan ke AppData DAN Shared Preferences (PERSISTENSI)
    await AppData.saveNewCredentials(newName, passwordToSave);

    // Kosongkan field password setelah disimpan
    _newPasswordController.clear();
    
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text("Perubahan profil berhasil disimpan! Nama: ${AppData.username}"),
      backgroundColor: Colors.green,
    ));
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profil Pengguna")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(radius: 60, backgroundColor: Theme.of(context).primaryColor.withOpacity(0.5), child: const Icon(Icons.person, size: 60, color: Colors.white)),
            const SizedBox(height: 10),
            TextButton(onPressed: () {}, child: Text("Ganti Foto", style: TextStyle(color: Theme.of(context).primaryColor))),
            const SizedBox(height: 20),

            TextField(
              controller: _nameController, 
              decoration: const InputDecoration(labelText: "Nama", border: OutlineInputBorder()), 
              style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _newPasswordController, 
              decoration: const InputDecoration(labelText: "Password Baru (Kosongkan jika tidak ingin ganti)", border: OutlineInputBorder()), 
              obscureText: true, 
              style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
            ),

            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveChanges, 
                child: const Text("Simpan Perubahan"),
              ),
            ),
            
            // TOMBOL PENGATURAN
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const SettingsPage())),
                icon: const Icon(Icons.settings),
                label: const Text("Pengaturan"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).primaryColor,
                  side: BorderSide(color: Theme.of(context).primaryColor),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),

            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => const LoginPage())),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text("Logout"),
              ),
            )
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------

// ================= SETTINGS PAGE (FITUR DARK MODE) ==================
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    // Akses state dari EduApp
    final eduAppState = EduApp.of(context);
    final bool isDarkMode = eduAppState.isDarkMode;
    
    return Scaffold(
      appBar: AppBar(title: const Text("Pengaturan Aplikasi")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Kontrol Mode Gelap/Terang
          ListTile(
            leading: Icon(isDarkMode ? Icons.dark_mode : Icons.wb_sunny, color: Theme.of(context).textTheme.bodyLarge!.color),
            title: Text("Mode Gelap", style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color)),
            trailing: Switch(
              value: isDarkMode,
              onChanged: (newValue) {
                // Panggil fungsi toggleTheme di EduApp
                eduAppState.toggleTheme(newValue); 
              },
            ),
          ),
          const Divider(),
          
          ListTile(
            leading: const Icon(Icons.notifications_none),
            title: Text("Notifikasi", style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color)),
            trailing: const Switch(value: true, onChanged: null),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text("Tentang Aplikasi", style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
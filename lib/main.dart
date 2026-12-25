import 'package:flutter/material.dart';
import 'data/school_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SchoolStore.instance.init();
  runApp(const SchoolManagementApp());
}

class SchoolManagementApp extends StatelessWidget {
  const SchoolManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'School Management App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

// ==================== 1. LOGIN SCREEN ====================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String selectedRole = 'Admin';
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final List<String> roles = ['Admin', 'Teacher', 'Student'];

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() {
    Widget nextScreen;
    if (selectedRole == 'Admin') {
      nextScreen = const AdminDashboard();
    } else if (selectedRole == 'Teacher') {
      nextScreen = const TeacherDashboard();
    } else {
      nextScreen = const StudentDashboard();
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => nextScreen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo.shade50,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.school, size: 70, color: Colors.indigo),
                  const SizedBox(height: 12),
                  const Text(
                    'My School App',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const Text(
                    'Apna Role chunein aur Login karein',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 8,
                    children: roles.map((role) {
                      return ChoiceChip(
                        label: Text(role),
                        selected: selectedRole == role,
                        onSelected: (selected) {
                          if (selected) setState(() => selectedRole = role);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _idController,
                    decoration: const InputDecoration(
                      labelText: 'User ID / Mobile',
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        '$selectedRole Login',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Role select karke seedha Login dabayein',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==================== 2. ADMIN DASHBOARD ====================
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _tabIndex = 0;
  final SchoolStore store = SchoolStore.instance;

  void _showAddStudentDialog() {
    final nameCtrl = TextEditingController();
    final rollCtrl = TextEditingController();
    final classCtrl = TextEditingController(text: '10-A');
    final phoneCtrl = TextEditingController();
    final feeCtrl = TextEditingController(text: '2500');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Naya Student Add Karein'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Student Name *'),
              ),
              TextField(
                controller: rollCtrl,
                decoration: const InputDecoration(labelText: 'Roll No *'),
              ),
              TextField(
                controller: classCtrl,
                decoration: const InputDecoration(labelText: 'Class (e.g. 10-A)'),
              ),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Parent Mobile No'),
              ),
              TextField(
                controller: feeCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Monthly Fee (Rs.)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isEmpty || rollCtrl.text.trim().isEmpty) {
                return;
              }
              final newStudent = StudentModel(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: nameCtrl.text.trim(),
                rollNo: rollCtrl.text.trim(),
                className: classCtrl.text.trim().isEmpty ? '10-A' : classCtrl.text.trim(),
                phone: phoneCtrl.text.trim(),
                feeAmount: int.tryParse(feeCtrl.text.trim()) ?? 2500,
                feePaid: false,
                totalDays: 1,
                presentDays: 1,
              );
              await store.addStudent(newStudent);
              if (mounted) {
                setState(() {});
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Student Add aur Save ho gaya!')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAddNoticeDialog() {
    final noticeCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Naya Notice Publish Karein'),
        content: TextField(
          controller: noticeCtrl,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Notice yahan likhein...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (noticeCtrl.text.trim().isEmpty) return;
              await store.addNotice(noticeCtrl.text.trim());
              if (mounted) {
                setState(() {});
                Navigator.pop(ctx);
              }
            },
            child: const Text('Publish'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int totalStudents = store.students.length;
    final int paidCount = store.students.where((s) => s.feePaid).length;
    final int pendingCount = totalStudents - paidCount;

    Widget bodyContent;
    if (_tabIndex == 0) {
      // Tab 0: Overview
      bodyContent = ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              _StatCard(
                title: 'Total Students',
                value: '$totalStudents',
                icon: Icons.people,
                color: Colors.blue,
              ),
              _StatCard(
                title: 'Fees Paid',
                value: '$paidCount',
                icon: Icons.check_circle,
                color: Colors.green,
              ),
              _StatCard(
                title: 'Fees Pending',
                value: '$pendingCount',
                icon: Icons.pending_actions,
                color: Colors.red,
              ),
              _StatCard(
                title: 'Total Notices',
                value: '${store.notices.length}',
                icon: Icons.campaign,
                color: Colors.orange,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Quick Tips:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Card(
            child: ListTile(
              leading: Icon(Icons.info, color: Colors.indigo),
              title: Text('Data Save System Active Hai'),
              subtitle: Text(
                'Niche "Students" tab mein naye bachche add karein aur fees Paid/Pending mark karein.',
              ),
            ),
          ),
        ],
      );
    } else if (_tabIndex == 1) {
      // Tab 1: Students & Fees
      bodyContent = store.students.isEmpty
          ? const Center(child: Text('Koi student nahi hai. + button se add karein.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: store.students.length,
              itemBuilder: (context, index) {
                final s = store.students[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      child: Text(s.rollNo),
                    ),
                    title: Text('${s.name} (${s.className})'),
                    subtitle: Text(
                      'Fee: Rs. ${s.feeAmount} | Att: ${s.attendancePercent.toStringAsFixed(0)}%',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ActionChip(
                          label: Text(
                            s.feePaid ? 'Paid' : 'Pending',
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                          backgroundColor: s.feePaid ? Colors.green : Colors.red,
                          onPressed: () async {
                            await store.toggleFeeStatus(s.id);
                            setState(() {});
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.grey),
                          onPressed: () async {
                            await store.deleteStudent(s.id);
                            setState(() {});
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
    } else {
      // Tab 2: Notices
      bodyContent = store.notices.isEmpty
          ? const Center(child: Text('Koi notice nahi hai.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: store.notices.length,
              itemBuilder: (context, index) {
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.campaign, color: Colors.indigo),
                    title: Text(store.notices[index]),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () async {
                        await store.deleteNotice(index);
                        setState(() {});
                      },
                    ),
                  ),
                );
              },
            );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            ),
          ),
        ],
      ),
      body: bodyContent,
      floatingActionButton: _tabIndex == 1
          ? FloatingActionButton.extended(
              onPressed: _showAddStudentDialog,
              icon: const Icon(Icons.person_add),
              label: const Text('Add Student'),
            )
          : _tabIndex == 2
              ? FloatingActionButton.extended(
                  onPressed: _showAddNoticeDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Notice'),
                )
              : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Overview'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Students & Fees'),
          BottomNavigationBarItem(icon: Icon(Icons.campaign), label: 'Notices'),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

// ==================== 3. TEACHER DASHBOARD ====================
class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  int _tabIndex = 0;
  final SchoolStore store = SchoolStore.instance;
  final Map<String, bool> _todayPresent = {};

  @override
  void initState() {
    super.initState();
    for (var s in store.students) {
      _todayPresent[s.id] = true;
    }
  }

  Future<void> _saveAttendance() async {
    if (store.students.isEmpty) return;
    await store.recordAttendance(_todayPresent);
    int presentCount =
        store.students.where((s) => _todayPresent[s.id] == true).length;
    int absentCount = store.students.length - presentCount;
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved! Present: $presentCount, Absent: $absentCount'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _showAddHomeworkDialog() {
    final subjectCtrl = TextEditingController();
    final classCtrl = TextEditingController(text: '10-A');
    final taskCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Naya Homework Bhejein'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: subjectCtrl,
                decoration: const InputDecoration(labelText: 'Subject (e.g. Maths) *'),
              ),
              TextField(
                controller: classCtrl,
                decoration: const InputDecoration(labelText: 'Class (e.g. 10-A)'),
              ),
              TextField(
                controller: taskCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Homework Details *'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (subjectCtrl.text.trim().isEmpty || taskCtrl.text.trim().isEmpty) {
                return;
              }
              await store.addHomework(
                HomeworkModel(
                  subject: subjectCtrl.text.trim(),
                  className: classCtrl.text.trim().isEmpty ? '10-A' : classCtrl.text.trim(),
                  task: taskCtrl.text.trim(),
                  date: 'Today',
                ),
              );
              if (mounted) {
                setState(() {});
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Homework Post ho gaya!')),
                );
              }
            },
            child: const Text('Post'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget bodyContent;
    if (_tabIndex == 0) {
      // Tab 0: Attendance
      bodyContent = store.students.isEmpty
          ? const Center(
              child: Text('Koi student nahi hai. Pehle Admin se student add karein.'),
            )
          : Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  color: Colors.teal.shade50,
                  child: const Text(
                    'Aaj ki Attendance lagayein aur Save dabayein:',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: store.students.length,
                    itemBuilder: (context, index) {
                      final s = store.students[index];
                      final isPresent = _todayPresent[s.id] ?? true;
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isPresent ? Colors.green : Colors.red,
                            foregroundColor: Colors.white,
                            child: Text(s.rollNo),
                          ),
                          title: Text('${s.name} (${s.className})'),
                          subtitle: Text(
                            '${isPresent ? "Present" : "Absent"} | Total: ${s.attendancePercent.toStringAsFixed(0)}%',
                          ),
                          trailing: Switch(
                            value: isPresent,
                            onChanged: (val) {
                              setState(() => _todayPresent[s.id] = val);
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _saveAttendance,
                      icon: const Icon(Icons.save),
                      label: const Text('Save Attendance'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            );
    } else {
      // Tab 1: Homework
      bodyContent = store.homeworks.isEmpty
          ? const Center(child: Text('Koi homework post nahi kiya gaya hai.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: store.homeworks.length,
              itemBuilder: (context, index) {
                final hw = store.homeworks[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.assignment, color: Colors.teal),
                    title: Text('${hw.subject} (${hw.className})'),
                    subtitle: Text(hw.task),
                    trailing: Text(hw.date, style: const TextStyle(fontSize: 12)),
                  ),
                );
              },
            );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Panel'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            ),
          ),
        ],
      ),
      body: bodyContent,
      floatingActionButton: _tabIndex == 1
          ? FloatingActionButton.extended(
              onPressed: _showAddHomeworkDialog,
              icon: const Icon(Icons.add),
              label: const Text('Post Homework'),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.fact_check), label: 'Attendance'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Homework'),
        ],
      ),
    );
  }
}

// ==================== 4. STUDENT DASHBOARD ====================
class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  final SchoolStore store = SchoolStore.instance;
  int _selectedStudentIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (store.students.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Student Panel'),
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              ),
            ),
          ],
        ),
        body: const Center(
          child: Text('Koi student record nahi hai. Admin panel se add karein.'),
        ),
      );
    }

    if (_selectedStudentIndex >= store.students.length) {
      _selectedStudentIndex = 0;
    }
    final student = store.students[_selectedStudentIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student / Parent Panel'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Student Chunein (Test karne ke liye):',
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(store.students.length, (i) {
                final s = store.students[i];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('${s.name} (${s.rollNo})'),
                    selected: _selectedStudentIndex == i,
                    onSelected: (_) => setState(() => _selectedStudentIndex = i),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 14),

          // Profile & Attendance Card
          Card(
            color: Colors.deepPurple.shade50,
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                child: Icon(Icons.person),
              ),
              title: Text(
                '${student.name} (Class ${student.className})',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'Roll No: ${student.rollNo} | Attendance: ${student.attendancePercent.toStringAsFixed(1)}% (${student.presentDays}/${student.totalDays} days)',
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Fees Status Card
          Card(
            child: ListTile(
              leading: Icon(
                Icons.currency_rupee,
                color: student.feePaid ? Colors.green : Colors.red,
              ),
              title: const Text('Fees Status'),
              subtitle: Text(
                'Monthly Fee: Rs. ${student.feeAmount} - ${student.feePaid ? "PAID" : "PENDING"}',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: student.feePaid ? Colors.green : Colors.red,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Homework List
          const Text(
            'Aaj ka Homework',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          if (store.homeworks.isEmpty)
            const Card(child: ListTile(title: Text('Aaj koi homework nahi hai.')))
          else
            ...store.homeworks.map(
              (hw) => Card(
                child: ListTile(
                  leading: const Icon(Icons.assignment, color: Colors.orange),
                  title: Text('${hw.subject} (${hw.className})'),
                  subtitle: Text(hw.task),
                ),
              ),
            ),

          const SizedBox(height: 16),

          // Notices List
          const Text(
            'School Notices',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          if (store.notices.isEmpty)
            const Card(child: ListTile(title: Text('Koi naya notice nahi hai.')))
          else
            ...store.notices.map(
              (n) => Card(
                child: ListTile(
                  leading: const Icon(Icons.notifications_active, color: Colors.red),
                  title: Text(n),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

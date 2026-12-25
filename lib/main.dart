import 'package:flutter/material.dart';

void main() {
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
  String selectedRole = 'Student';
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

                  // Role Selection Chips
                  Wrap(
                    spacing: 8,
                    children: roles.map((role) {
                      return ChoiceChip(
                        label: Text(role),
                        selected: selectedRole == role,
                        onSelected: (selected) {
                          if (selected) {
                            setState(() => selectedRole = role);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: _idController,
                    decoration: const InputDecoration(
                      labelText: 'User ID / Email',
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
                    'Demo Mode: Seedha Login button dabayein',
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
  final List<String> notices = [
    'Kal school subah 8:00 baje khulega.',
    'Annual Sports Day registration shuru ho gaya hai.',
  ];

  void _addNoticeDialog() {
    final TextEditingController noticeCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Naya Notice Bhejein'),
        content: TextField(
          controller: noticeCtrl,
          decoration: const InputDecoration(hintText: 'Notice yahan likhein...'),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (noticeCtrl.text.trim().isNotEmpty) {
                setState(() {
                  notices.insert(0, noticeCtrl.text.trim());
                });
              }
              Navigator.pop(context);
            },
            child: const Text('Publish'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNoticeDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Notice'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: const [
              _StatCard(title: 'Total Students', value: '450', icon: Icons.people, color: Colors.blue),
              _StatCard(title: 'Total Teachers', value: '28', icon: Icons.person_outline, color: Colors.green),
              _StatCard(title: 'Classes', value: '12', icon: Icons.class_, color: Colors.orange),
              _StatCard(title: 'Fees Collected', value: '85%', icon: Icons.currency_rupee, color: Colors.purple),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'School Notices',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...notices.map(
            (n) => Card(
              child: ListTile(
                leading: const Icon(Icons.campaign, color: Colors.indigo),
                title: Text(n),
              ),
            ),
          ),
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
            Icon(icon, color: color, size: 30),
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
  final List<Map<String, dynamic>> students = [
    {'name': 'Aarav Sharma', 'roll': '101', 'present': true},
    {'name': 'Ananya Verma', 'roll': '102', 'present': true},
    {'name': 'Rohan Gupta', 'roll': '103', 'present': false},
    {'name': 'Priya Singh', 'roll': '104', 'present': true},
    {'name': 'Kabir Khan', 'roll': '105', 'present': true},
  ];

  void _saveAttendance() {
    int presentCount = students.where((s) => s['present'] == true).length;
    int absentCount = students.length - presentCount;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Attendance Saved! Present: $presentCount, Absent: $absentCount'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Panel (Class 10-A)'),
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
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.teal.shade50,
            child: const Text(
              'Aaj ki Attendance lagayein (Tap karein Present/Absent badalne ke liye):',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: students.length,
              itemBuilder: (context, index) {
                final student = students[index];
                final bool isPresent = student['present'];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isPresent ? Colors.green : Colors.red,
                      foregroundColor: Colors.white,
                      child: Text(student['roll']),
                    ),
                    title: Text(student['name']),
                    subtitle: Text(isPresent ? 'Present' : 'Absent'),
                    trailing: Switch(
                      value: isPresent,
                      activeColor: Colors.green,
                      onChanged: (val) {
                        setState(() {
                          student['present'] = val;
                        });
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
      ),
    );
  }
}

// ==================== 4. STUDENT DASHBOARD ====================
class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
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
        children: const [
          Card(
            child: ListTile(
              leading: Icon(Icons.person, color: Colors.deepPurple, size: 40),
              title: Text('Aarav Sharma (Class 10-A)', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Roll No: 101 | Attendance: 92%'),
            ),
          ),
          SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(Icons.assignment, color: Colors.orange),
              title: Text('Aaj ka Homework'),
              subtitle: Text('Maths: Exercise 4.2 solve karein\nScience: Chapter 3 yaad karein'),
            ),
          ),
          SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(Icons.currency_rupee, color: Colors.green),
              title: Text('Fees Status'),
              subtitle: Text('December mahine ki fees: Paid (Rs. 2,500)'),
            ),
          ),
          SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(Icons.notifications_active, color: Colors.red),
              title: Text('School Notice'),
              subtitle: Text('Parent-Teacher Meeting (PTM) is Saturday 10:00 AM ko hai.'),
            ),
          ),
        ],
      ),
    );
  }
}

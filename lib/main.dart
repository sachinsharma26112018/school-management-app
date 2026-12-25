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
      title: 'Smart School',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

// ==================== SHARED TIMETABLE VIEW ====================
class TimetableView extends StatelessWidget {
  const TimetableView({super.key});

  @override
  Widget build(BuildContext context) {
    final timetable = SchoolStore.instance.timetable;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: timetable.entries.map((entry) {
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ExpansionTile(
            leading: const Icon(Icons.calendar_today, color: Colors.indigo),
            title: Text(
              entry.key,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            initiallyExpanded: entry.key == 'Monday',
            children: entry.value
                .map(
                  (period) => ListTile(
                    dense: true,
                    leading: const Icon(Icons.access_time, size: 18),
                    title: Text(period),
                  ),
                )
                .toList(),
          ),
        );
      }).toList(),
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
  bool _isLoading = false;
  final TextEditingController _idController =
      TextEditingController(text: 'admin');
  final TextEditingController _passwordController =
      TextEditingController(text: '1234');
  final List<String> roles = ['Admin', 'Teacher', 'Student'];

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onRoleChanged(String role) {
    setState(() {
      selectedRole = role;
      if (role == 'Admin') {
        _idController.text = 'admin';
      } else if (role == 'Teacher') {
        _idController.text = 'teacher';
      } else {
        _idController.text = '101';
      }
      _passwordController.text = '1234';
    });
  }

  Future<void> _login() async {
    final id = _idController.text.trim();
    final pwd = _passwordController.text.trim();

    if (SchoolStore.instance.isCloudConnected) {
      setState(() => _isLoading = true);
      await SchoolStore.instance.syncFromCloud();
      if (!mounted) return;
      setState(() => _isLoading = false);
    }

    if (selectedRole == 'Admin') {
      if (id.toLowerCase() == 'admin' && pwd == '1234') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminDashboard()),
        );
      } else {
        _showError('Galat Admin ID ya Password! (Demo: admin / 1234)');
      }
    } else if (selectedRole == 'Teacher') {
      if (id.toLowerCase() == 'teacher' && pwd == '1234') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const TeacherDashboard()),
        );
      } else {
        _showError('Galat Teacher ID ya Password! (Demo: teacher / 1234)');
      }
    } else {
      final student = SchoolStore.instance.authenticateStudent(id, pwd);
      if (student != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => StudentDashboard(studentId: student.id),
          ),
        );
      } else {
        _showError('Galat Roll No ya Password! (Demo: 101 / 1234)');
      }
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCloud = SchoolStore.instance.isCloudConnected;
    return Scaffold(
      backgroundColor: Colors.indigo.shade50,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 4,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.school, size: 68, color: Colors.indigo),
                  const SizedBox(height: 10),
                  Text(
                    SchoolStore.instance.schoolName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Chip(
                    avatar: Icon(
                      isCloud ? Icons.cloud_done : Icons.phone_android,
                      size: 16,
                      color: isCloud ? Colors.green : Colors.orange,
                    ),
                    label: Text(
                      isCloud ? 'Online Cloud Sync On' : 'Offline Local Mode',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    children: roles.map((role) {
                      return ChoiceChip(
                        label: Text(role),
                        selected: selectedRole == role,
                        onSelected: (selected) {
                          if (selected) _onRoleChanged(role);
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _idController,
                    decoration: InputDecoration(
                      labelText: selectedRole == 'Student'
                          ? 'Student Roll No'
                          : 'User ID',
                      prefixIcon: const Icon(Icons.person),
                      border: const OutlineInputBorder(),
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
                      onPressed: _isLoading ? null : _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              '$selectedRole Login',
                              style: const TextStyle(fontSize: 16),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Demo IDs (Password: 1234):\nAdmin: admin | Teacher: teacher | Student: 101, 102, 103',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, color: Colors.black54),
                    ),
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

  Future<void> _refreshData() async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await store.syncFromCloud();
    if (mounted) setState(() {});
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Cloud se naya data aa gaya!'
              : store.isCloudConnected
                  ? 'Sync fail hua (Internet check karein)'
                  : 'Offline Mode active hai',
        ),
      ),
    );
  }

  void _showSchoolNameDialog() {
    final nameCtrl = TextEditingController(text: store.schoolName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('School ka Naam Badlein'),
        content: TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(labelText: 'School Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final nav = Navigator.of(ctx);
              await store.setSchoolName(nameCtrl.text);
              nav.pop();
              if (mounted) setState(() {});
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAddStudentDialog() {
    final nameCtrl = TextEditingController();
    final rollCtrl = TextEditingController();
    final classCtrl = TextEditingController(text: '10-A');
    final phoneCtrl = TextEditingController();
    final feeCtrl = TextEditingController(text: '2500');
    final pwdCtrl = TextEditingController(text: '1234');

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
              TextField(
                controller: pwdCtrl,
                decoration: const InputDecoration(labelText: 'Login Password'),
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
              final nav = Navigator.of(ctx);
              final messenger = ScaffoldMessenger.of(context);
              final newStudent = StudentModel(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                name: nameCtrl.text.trim(),
                rollNo: rollCtrl.text.trim(),
                className: classCtrl.text.trim().isEmpty
                    ? '10-A'
                    : classCtrl.text.trim(),
                phone: phoneCtrl.text.trim(),
                password: pwdCtrl.text.trim().isEmpty ? '1234' : pwdCtrl.text.trim(),
                feeAmount: int.tryParse(feeCtrl.text.trim()) ?? 2500,
                feePaid: false,
                totalDays: 1,
                presentDays: 1,
              );
              await store.addStudent(newStudent);
              nav.pop();
              if (mounted) setState(() {});
              messenger.showSnackBar(
                const SnackBar(content: Text('Student Save ho gaya!')),
              );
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
              final nav = Navigator.of(ctx);
              await store.addNotice(noticeCtrl.text.trim());
              nav.pop();
              if (mounted) setState(() {});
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
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.edit, color: Colors.indigo),
              title: Text(store.schoolName),
              subtitle: const Text('School ka naam badalne ke liye tap karein'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: _showSchoolNameDialog,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: Icon(
                store.isCloudConnected ? Icons.cloud_done : Icons.cloud_off,
                color: store.isCloudConnected ? Colors.green : Colors.orange,
              ),
              title: Text(
                store.isCloudConnected
                    ? 'Online Cloud Database Connected'
                    : 'Offline Local Storage Mode',
              ),
              subtitle: Text(
                store.isCloudConnected
                    ? 'Sabhi phones par data internet se sync ho raha hai.'
                    : 'Alag-alag phones par sync karne ke liye school_store.dart mein Supabase URL & Key daalein.',
              ),
            ),
          ),
        ],
      );
    } else if (_tabIndex == 1) {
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
                      'Fee: Rs. ${s.feeAmount} | Pass: ${s.password} | Marks: ${s.percentage.toStringAsFixed(0)}%',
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
                            if (mounted) setState(() {});
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.grey),
                          onPressed: () async {
                            await store.deleteStudent(s.id);
                            if (mounted) setState(() {});
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
    } else {
      bodyContent = store.notices.isEmpty
          ? const Center(child: Text('Koi notice nahi hai.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: store.notices.length,
              itemBuilder: (context, index) {
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.campaign, color: Colors.indigo),
                    title: Text(store.notices[index].message),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () async {
                        await store.deleteNotice(index);
                        if (mounted) setState(() {});
                      },
                    ),
                  ),
                );
              },
            );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Admin - ${store.schoolName}'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshData),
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
        type: BottomNavigationBarType.fixed,
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Overview'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Students'),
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
            Text(value,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(title,
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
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
    _initAttendanceMap();
  }

  void _initAttendanceMap() {
    for (var s in store.students) {
      _todayPresent.putIfAbsent(s.id, () => true);
    }
  }

  Future<void> _refreshData() async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await store.syncFromCloud();
    _initAttendanceMap();
    if (mounted) setState(() {});
    messenger.showSnackBar(
      SnackBar(
        content: Text(ok ? 'Data Refresh ho gaya!' : 'Offline Mode / Check Internet'),
      ),
    );
  }

  Future<void> _saveAttendance() async {
    if (store.students.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    await store.recordAttendance(_todayPresent);
    int presentCount =
        store.students.where((s) => _todayPresent[s.id] == true).length;
    int absentCount = store.students.length - presentCount;
    if (mounted) setState(() {});
    messenger.showSnackBar(
      SnackBar(
        content: Text('Saved! Present: $presentCount, Absent: $absentCount'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showEditMarksDialog(StudentModel student) {
    final Map<String, TextEditingController> controllers = {
      for (var entry in student.marks.entries)
        entry.key: TextEditingController(text: entry.value.toString()),
    };

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Marks: ${student.name}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: controllers.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TextField(
                  controller: entry.value,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: '${entry.key} (Out of 100)',
                    border: const OutlineInputBorder(),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final nav = Navigator.of(ctx);
              final messenger = ScaffoldMessenger.of(context);
              final Map<String, int> updated = {};
              controllers.forEach((subject, ctrl) {
                final val = int.tryParse(ctrl.text.trim()) ?? 0;
                updated[subject] = val.clamp(0, 100);
              });
              await store.updateMarks(student.id, updated);
              nav.pop();
              if (mounted) setState(() {});
              messenger.showSnackBar(
                SnackBar(content: Text('${student.name} ke marks save ho gaye!')),
              );
            },
            child: const Text('Save Marks'),
          ),
        ],
      ),
    );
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
                decoration:
                    const InputDecoration(labelText: 'Subject (e.g. Maths) *'),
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
              if (subjectCtrl.text.trim().isEmpty ||
                  taskCtrl.text.trim().isEmpty) {
                return;
              }
              final nav = Navigator.of(ctx);
              final messenger = ScaffoldMessenger.of(context);
              await store.addHomework(
                HomeworkModel(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  subject: subjectCtrl.text.trim(),
                  className: classCtrl.text.trim().isEmpty
                      ? '10-A'
                      : classCtrl.text.trim(),
                  task: taskCtrl.text.trim(),
                  date: 'Today',
                ),
              );
              nav.pop();
              if (mounted) setState(() {});
              messenger.showSnackBar(
                const SnackBar(content: Text('Homework Post ho gaya!')),
              );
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
      bodyContent = store.students.isEmpty
          ? const Center(
              child: Text('Koi student nahi hai. Admin panel se add karein.'),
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
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                isPresent ? Colors.green : Colors.red,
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
    } else if (_tabIndex == 1) {
      bodyContent = store.students.isEmpty
          ? const Center(child: Text('Koi student nahi hai.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: store.students.length,
              itemBuilder: (context, index) {
                final s = store.students[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      child: Text(s.rollNo),
                    ),
                    title: Text(s.name),
                    subtitle: Text(
                      'Total: ${s.totalMarks}/${s.maxMarks} (${s.percentage.toStringAsFixed(1)}%) - Grade ${s.grade}',
                    ),
                    trailing: ElevatedButton(
                      onPressed: () => _showEditMarksDialog(s),
                      child: const Text('Marks'),
                    ),
                  ),
                );
              },
            );
    } else if (_tabIndex == 2) {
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
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () async {
                        await store.deleteHomework(index);
                        if (mounted) setState(() {});
                      },
                    ),
                  ),
                );
              },
            );
    } else {
      bodyContent = const TimetableView();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Teacher - ${store.schoolName}'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshData),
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
      floatingActionButton: _tabIndex == 2
          ? FloatingActionButton.extended(
              onPressed: _showAddHomeworkDialog,
              icon: const Icon(Icons.add),
              label: const Text('Post Homework'),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.fact_check), label: 'Attendance'),
          BottomNavigationBarItem(icon: Icon(Icons.grade), label: 'Marks'),
          BottomNavigationBarItem(
              icon: Icon(Icons.assignment), label: 'Homework'),
          BottomNavigationBarItem(
              icon: Icon(Icons.schedule), label: 'Timetable'),
        ],
      ),
    );
  }
}

// ==================== 4. STUDENT DASHBOARD ====================
class StudentDashboard extends StatefulWidget {
  final String studentId;

  const StudentDashboard({super.key, required this.studentId});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  int _tabIndex = 0;
  final SchoolStore store = SchoolStore.instance;

  Future<void> _refreshData() async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await store.syncFromCloud();
    if (mounted) setState(() {});
    messenger.showSnackBar(
      SnackBar(
        content: Text(ok ? 'Latest Data Load ho gaya!' : 'Offline Mode / Check Internet'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (store.students.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Student Panel')),
        body: const Center(child: Text('Student record nahi mila.')),
      );
    }

    final student = store.students.firstWhere(
      (s) => s.id == widget.studentId,
      orElse: () => store.students.first,
    );

    Widget bodyContent;
    if (_tabIndex == 0) {
      bodyContent = ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
                  leading:
                      const Icon(Icons.notifications_active, color: Colors.red),
                  title: Text(n.message),
                ),
              ),
            ),
        ],
      );
    } else if (_tabIndex == 1) {
      bodyContent = ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
          const Text(
            'Class Timetable',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          ...store.timetable.entries.map((entry) {
            return Card(
              child: ExpansionTile(
                leading: const Icon(Icons.schedule, color: Colors.deepPurple),
                title: Text(entry.key,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                children: entry.value
                    .map((p) => ListTile(dense: true, title: Text(p)))
                    .toList(),
              ),
            );
          }),
        ],
      );
    } else {
      bodyContent = ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.deepPurple,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Text(
                    store.schoolName,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Report Card - ${student.name}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _ResultPill(
                        label: 'Total',
                        value: '${student.totalMarks}/${student.maxMarks}',
                      ),
                      _ResultPill(
                        label: 'Percent',
                        value: '${student.percentage.toStringAsFixed(1)}%',
                      ),
                      _ResultPill(label: 'Grade', value: student.grade),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Subject-wise Marks',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          ...student.marks.entries.map((e) {
            final bool passed = e.value >= 33;
            return Card(
              child: ListTile(
                leading: Icon(
                  passed ? Icons.check_circle : Icons.error,
                  color: passed ? Colors.green : Colors.red,
                ),
                title: Text(e.key,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                trailing: Text(
                  '${e.value} / 100',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            );
          }),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${student.name} (${store.schoolName})'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshData),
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
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.menu_book), label: 'Study & Time'),
          BottomNavigationBarItem(
              icon: Icon(Icons.assessment), label: 'Report Card'),
        ],
      ),
    );
  }
}

class _ResultPill extends StatelessWidget {
  final String label;
  final String value;

  const _ResultPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}

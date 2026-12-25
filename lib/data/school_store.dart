import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StudentModel {
  final String id;
  String name;
  String rollNo;
  String className;
  String phone;
  String password;
  int feeAmount;
  bool feePaid;
  int totalDays;
  int presentDays;
  Map<String, int> marks;

  StudentModel({
    required this.id,
    required this.name,
    required this.rollNo,
    required this.className,
    required this.phone,
    this.password = '1234',
    required this.feeAmount,
    required this.feePaid,
    this.totalDays = 20,
    this.presentDays = 18,
    Map<String, int>? marks,
  }) : marks = marks ??
            {
              'Maths': 78,
              'Science': 74,
              'English': 82,
              'Hindi': 80,
            };

  double get attendancePercent =>
      totalDays == 0 ? 0 : (presentDays / totalDays) * 100;

  int get totalMarks => marks.values.fold(0, (sum, m) => sum + m);
  int get maxMarks => marks.length * 100;
  double get percentage => maxMarks == 0 ? 0 : (totalMarks / maxMarks) * 100;

  String get grade {
    final p = percentage;
    if (p >= 90) return 'A+';
    if (p >= 75) return 'A';
    if (p >= 60) return 'B';
    if (p >= 45) return 'C';
    if (p >= 33) return 'D';
    return 'Needs Improvement';
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'roll_no': rollNo,
        'class_name': className,
        'phone': phone,
        'password': password,
        'fee_amount': feeAmount,
        'fee_paid': feePaid,
        'total_days': totalDays,
        'present_days': presentDays,
        'marks': marks,
      };

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    final Map<String, int> parsedMarks = {};
    if (map['marks'] is Map) {
      (map['marks'] as Map).forEach((k, v) {
        parsedMarks[k.toString()] = (v as num?)?.toInt() ?? 0;
      });
    }
    if (parsedMarks.isEmpty) {
      parsedMarks.addAll({
        'Maths': 78,
        'Science': 74,
        'English': 82,
        'Hindi': 80,
      });
    }

    final rawPwd = map['password']?.toString() ?? '';

    return StudentModel(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      rollNo: (map['roll_no'] ?? map['rollNo'] ?? '').toString(),
      className: (map['class_name'] ?? map['className'] ?? '10-A').toString(),
      phone: map['phone']?.toString() ?? '',
      password: rawPwd.isEmpty ? '1234' : rawPwd,
      feeAmount: ((map['fee_amount'] ?? map['feeAmount']) as num?)?.toInt() ?? 2500,
      feePaid: (map['fee_paid'] ?? map['feePaid']) == true,
      totalDays: ((map['total_days'] ?? map['totalDays']) as num?)?.toInt() ?? 20,
      presentDays: ((map['present_days'] ?? map['presentDays']) as num?)?.toInt() ?? 18,
      marks: parsedMarks,
    );
  }
}

class NoticeModel {
  final String id;
  final String message;

  NoticeModel({required this.id, required this.message});

  Map<String, dynamic> toMap() => {
        'id': id,
        'message': message,
      };

  factory NoticeModel.fromMap(Map<String, dynamic> map) => NoticeModel(
        id: map['id']?.toString() ?? '',
        message: map['message']?.toString() ?? '',
      );
}

class HomeworkModel {
  final String id;
  final String subject;
  final String className;
  final String task;
  final String date;

  HomeworkModel({
    required this.id,
    required this.subject,
    required this.className,
    required this.task,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'subject': subject,
        'class_name': className,
        'task': task,
        'date': date,
      };

  factory HomeworkModel.fromMap(Map<String, dynamic> map) => HomeworkModel(
        id: map['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
        subject: map['subject']?.toString() ?? '',
        className: (map['class_name'] ?? map['className'] ?? '10-A').toString(),
        task: map['task']?.toString() ?? '',
        date: map['date']?.toString() ?? 'Today',
      );
}

class SchoolStore {
  SchoolStore._();
  static final SchoolStore instance = SchoolStore._();

  // ==================== SUPABASE KEYS YAHAN DAALEIN ====================
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseKey = 'YOUR_SUPABASE_PUBLISHABLE_KEY';
  // =====================================================================

  static bool get isCloudConfigured =>
      supabaseUrl.startsWith('https://') &&
      !supabaseUrl.contains('YOUR_SUPABASE_URL') &&
      supabaseKey.isNotEmpty &&
      !supabaseKey.contains('YOUR_SUPABASE');

  bool _supabaseReady = false;
  bool get isCloudConnected => _supabaseReady;
  String? lastCloudError;

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  String schoolName = 'Smart Public School';
  List<StudentModel> students = [];
  List<NoticeModel> notices = [];
  List<HomeworkModel> homeworks = [];

  final Map<String, List<String>> timetable = {
    'Monday': [
      '08:30 AM - Maths',
      '09:30 AM - Science',
      '10:30 AM - English',
      '11:30 AM - Hindi',
    ],
    'Tuesday': [
      '08:30 AM - Science',
      '09:30 AM - Maths',
      '10:30 AM - Social Studies',
      '11:30 AM - Computer',
    ],
    'Wednesday': [
      '08:30 AM - English',
      '09:30 AM - Maths',
      '10:30 AM - Science',
      '11:30 AM - Hindi',
    ],
    'Thursday': [
      '08:30 AM - Maths',
      '09:30 AM - Social Studies',
      '10:30 AM - English',
      '11:30 AM - Computer',
    ],
    'Friday': [
      '08:30 AM - Science',
      '09:30 AM - Hindi',
      '10:30 AM - Maths',
      '11:30 AM - Sports / Activity',
    ],
    'Saturday': [
      '08:30 AM - English',
      '09:30 AM - Revision Test',
      '10:30 AM - Drawing / Art',
      '11:30 AM - Half Day',
    ],
  };

  Future<void> init() async {
    await _loadLocal();

    if (isCloudConfigured) {
      try {
        await Supabase.initialize(
          url: supabaseUrl,
          publishableKey: supabaseKey,
        );
        _supabaseReady = true;
        await syncFromCloud();
      } catch (e) {
        lastCloudError = e.toString();
        debugPrint('Supabase init error: $e');
      }
    }
  }

  Future<void> _loadLocal() async {
    final String? savedName = await _prefs.getString('school_name');
    if (savedName != null && savedName.trim().isNotEmpty) {
      schoolName = savedName;
    }

    final String? studentsJson = await _prefs.getString('students_data');
    if (studentsJson != null) {
      final List decoded = jsonDecode(studentsJson);
      students = decoded
          .map((e) => StudentModel.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      students = [
        StudentModel(
          id: '1',
          name: 'Aarav Sharma',
          rollNo: '101',
          className: '10-A',
          phone: '9876543210',
          password: '1234',
          feeAmount: 2500,
          feePaid: true,
          totalDays: 25,
          presentDays: 23,
          marks: {'Maths': 92, 'Science': 88, 'English': 85, 'Hindi': 90},
        ),
        StudentModel(
          id: '2',
          name: 'Ananya Verma',
          rollNo: '102',
          className: '10-A',
          phone: '9876501234',
          password: '1234',
          feeAmount: 2500,
          feePaid: false,
          totalDays: 25,
          presentDays: 22,
          marks: {'Maths': 76, 'Science': 81, 'English': 79, 'Hindi': 84},
        ),
        StudentModel(
          id: '3',
          name: 'Rohan Gupta',
          rollNo: '103',
          className: '10-A',
          phone: '9812345678',
          password: '1234',
          feeAmount: 2500,
          feePaid: true,
          totalDays: 25,
          presentDays: 20,
          marks: {'Maths': 65, 'Science': 60, 'English': 72, 'Hindi': 68},
        ),
      ];
    }

    final String? noticesJson = await _prefs.getString('notices_data');
    if (noticesJson != null) {
      final List decoded = jsonDecode(noticesJson);
      notices = decoded.map((e) {
        if (e is String) {
          return NoticeModel(id: e.hashCode.toString(), message: e);
        }
        return NoticeModel.fromMap(Map<String, dynamic>.from(e));
      }).toList();
    } else {
      notices = [
        NoticeModel(
          id: '1',
          message: 'Parent-Teacher Meeting (PTM) is Saturday 10:00 AM ko hai.',
        ),
        NoticeModel(
          id: '2',
          message: 'Half-Yearly Exam agle mahine ki 10 tarikh se shuru honge.',
        ),
      ];
    }

    final String? hwJson = await _prefs.getString('homeworks_data');
    if (hwJson != null) {
      final List decoded = jsonDecode(hwJson);
      homeworks = decoded
          .map((e) => HomeworkModel.fromMap(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      homeworks = [
        HomeworkModel(
          id: '1',
          subject: 'Maths',
          className: '10-A',
          task: 'Exercise 4.2 ke sabhi sawal solve karke layein.',
          date: 'Today',
        ),
        HomeworkModel(
          id: '2',
          subject: 'Science',
          className: '10-A',
          task: 'Chapter 3 ke important diagrams yaad karein.',
          date: 'Today',
        ),
      ];
    }
  }

  Future<void> _saveLocal() async {
    await _prefs.setString('school_name', schoolName);
    await _prefs.setString(
      'students_data',
      jsonEncode(students.map((s) => s.toMap()).toList()),
    );
    await _prefs.setString(
      'notices_data',
      jsonEncode(notices.map((n) => n.toMap()).toList()),
    );
    await _prefs.setString(
      'homeworks_data',
      jsonEncode(homeworks.map((h) => h.toMap()).toList()),
    );
  }

  Future<bool> syncFromCloud() async {
    if (!_supabaseReady) return false;
    try {
      final client = Supabase.instance.client;

      final settingsData =
          await client.from('school_settings').select().limit(1);
      if (settingsData.isNotEmpty) {
        final name = settingsData.first['school_name']?.toString() ?? '';
        if (name.isNotEmpty) schoolName = name;
      }

      final studentsData = await client
          .from('students')
          .select()
          .order('roll_no', ascending: true);
      students = studentsData.map((e) => StudentModel.fromMap(e)).toList();

      final noticesData =
          await client.from('notices').select().order('id', ascending: false);
      notices = noticesData.map((e) => NoticeModel.fromMap(e)).toList();

      final hwData =
          await client.from('homeworks').select().order('id', ascending: false);
      homeworks = hwData.map((e) => HomeworkModel.fromMap(e)).toList();

      lastCloudError = null;
      await _saveLocal();
      return true;
    } catch (e) {
      lastCloudError = e.toString();
      debugPrint('Cloud sync error: $e');
      return false;
    }
  }

  StudentModel? authenticateStudent(String rollNo, String password) {
    for (final s in students) {
      if (s.rollNo.trim().toLowerCase() == rollNo.trim().toLowerCase() &&
          s.password == password) {
        return s;
      }
    }
    return null;
  }

  Future<void> setSchoolName(String name) async {
    if (name.trim().isEmpty) return;
    schoolName = name.trim();
    await _saveLocal();
    if (_supabaseReady) {
      try {
        await Supabase.instance.client
            .from('school_settings')
            .upsert({'id': 1, 'school_name': schoolName});
      } catch (e) {
        debugPrint('Cloud error: $e');
      }
    }
  }

  Future<void> addStudent(StudentModel student) async {
    students.add(student);
    await _saveLocal();
    if (_supabaseReady) {
      try {
        await Supabase.instance.client.from('students').upsert(student.toMap());
      } catch (e) {
        debugPrint('Cloud error: $e');
      }
    }
  }

  Future<void> deleteStudent(String id) async {
    students.removeWhere((s) => s.id == id);
    await _saveLocal();
    if (_supabaseReady) {
      try {
        await Supabase.instance.client.from('students').delete().eq('id', id);
      } catch (e) {
        debugPrint('Cloud error: $e');
      }
    }
  }

  Future<void> toggleFeeStatus(String id) async {
    final index = students.indexWhere((s) => s.id == id);
    if (index == -1) return;
    students[index].feePaid = !students[index].feePaid;
    await _saveLocal();
    if (_supabaseReady) {
      try {
        await Supabase.instance.client
            .from('students')
            .update({'fee_paid': students[index].feePaid}).eq('id', id);
      } catch (e) {
        debugPrint('Cloud error: $e');
      }
    }
  }

  Future<void> recordAttendance(Map<String, bool> presentMap) async {
    for (var s in students) {
      s.totalDays += 1;
      if (presentMap[s.id] == true) {
        s.presentDays += 1;
      }
    }
    await _saveLocal();
    if (_supabaseReady && students.isNotEmpty) {
      try {
        await Supabase.instance.client
            .from('students')
            .upsert(students.map((s) => s.toMap()).toList());
      } catch (e) {
        debugPrint('Cloud error: $e');
      }
    }
  }

  Future<void> updateMarks(String studentId, Map<String, int> newMarks) async {
    final index = students.indexWhere((s) => s.id == studentId);
    if (index == -1) return;
    students[index].marks = newMarks;
    await _saveLocal();
    if (_supabaseReady) {
      try {
        await Supabase.instance.client
            .from('students')
            .update({'marks': newMarks}).eq('id', studentId);
      } catch (e) {
        debugPrint('Cloud error: $e');
      }
    }
  }

  Future<void> addNotice(String text) async {
    final notice = NoticeModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      message: text,
    );
    notices.insert(0, notice);
    await _saveLocal();
    if (_supabaseReady) {
      try {
        await Supabase.instance.client.from('notices').upsert(notice.toMap());
      } catch (e) {
        debugPrint('Cloud error: $e');
      }
    }
  }

  Future<void> deleteNotice(int index) async {
    final id = notices[index].id;
    notices.removeAt(index);
    await _saveLocal();
    if (_supabaseReady) {
      try {
        await Supabase.instance.client.from('notices').delete().eq('id', id);
      } catch (e) {
        debugPrint('Cloud error: $e');
      }
    }
  }

  Future<void> addHomework(HomeworkModel hw) async {
    homeworks.insert(0, hw);
    await _saveLocal();
    if (_supabaseReady) {
      try {
        await Supabase.instance.client.from('homeworks').upsert(hw.toMap());
      } catch (e) {
        debugPrint('Cloud error: $e');
      }
    }
  }

  Future<void> deleteHomework(int index) async {
    final id = homeworks[index].id;
    homeworks.removeAt(index);
    await _saveLocal();
    if (_supabaseReady) {
      try {
        await Supabase.instance.client.from('homeworks').delete().eq('id', id);
      } catch (e) {
        debugPrint('Cloud error: $e');
      }
    }
  }
}

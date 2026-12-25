import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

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
        'rollNo': rollNo,
        'className': className,
        'phone': phone,
        'password': password,
        'feeAmount': feeAmount,
        'feePaid': feePaid,
        'totalDays': totalDays,
        'presentDays': presentDays,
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
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      rollNo: map['rollNo'] ?? '',
      className: map['className'] ?? '10-A',
      phone: map['phone'] ?? '',
      password: rawPwd.isEmpty ? '1234' : rawPwd,
      feeAmount: (map['feeAmount'] as num?)?.toInt() ?? 2500,
      feePaid: map['feePaid'] ?? false,
      totalDays: (map['totalDays'] as num?)?.toInt() ?? 20,
      presentDays: (map['presentDays'] as num?)?.toInt() ?? 18,
      marks: parsedMarks,
    );
  }
}

class HomeworkModel {
  final String subject;
  final String className;
  final String task;
  final String date;

  HomeworkModel({
    required this.subject,
    required this.className,
    required this.task,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'subject': subject,
        'className': className,
        'task': task,
        'date': date,
      };

  factory HomeworkModel.fromMap(Map<String, dynamic> map) => HomeworkModel(
        subject: map['subject'] ?? '',
        className: map['className'] ?? '10-A',
        task: map['task'] ?? '',
        date: map['date'] ?? '',
      );
}

class SchoolStore {
  SchoolStore._();
  static final SchoolStore instance = SchoolStore._();

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  String schoolName = 'Smart Public School';
  List<StudentModel> students = [];
  List<String> notices = [];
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
      notices = List<String>.from(jsonDecode(noticesJson));
    } else {
      notices = [
        'Parent-Teacher Meeting (PTM) is Saturday 10:00 AM ko hai.',
        'Half-Yearly Exam agle mahine ki 10 tarikh se shuru honge.',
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
          subject: 'Maths',
          className: '10-A',
          task: 'Exercise 4.2 ke sabhi sawal solve karke layein.',
          date: 'Today',
        ),
        HomeworkModel(
          subject: 'Science',
          className: '10-A',
          task: 'Chapter 3 ke important diagrams yaad karein.',
          date: 'Today',
        ),
      ];
    }
  }

  Future<void> saveAll() async {
    await _prefs.setString('school_name', schoolName);
    await _prefs.setString(
      'students_data',
      jsonEncode(students.map((s) => s.toMap()).toList()),
    );
    await _prefs.setString('notices_data', jsonEncode(notices));
    await _prefs.setString(
      'homeworks_data',
      jsonEncode(homeworks.map((h) => h.toMap()).toList()),
    );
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
    if (name.trim().isNotEmpty) {
      schoolName = name.trim();
      await saveAll();
    }
  }

  Future<void> addStudent(StudentModel student) async {
    students.add(student);
    await saveAll();
  }

  Future<void> deleteStudent(String id) async {
    students.removeWhere((s) => s.id == id);
    await saveAll();
  }

  Future<void> toggleFeeStatus(String id) async {
    final index = students.indexWhere((s) => s.id == id);
    if (index != -1) {
      students[index].feePaid = !students[index].feePaid;
      await saveAll();
    }
  }

  Future<void> recordAttendance(Map<String, bool> presentMap) async {
    for (var s in students) {
      s.totalDays += 1;
      if (presentMap[s.id] == true) {
        s.presentDays += 1;
      }
    }
    await saveAll();
  }

  Future<void> updateMarks(String studentId, Map<String, int> newMarks) async {
    final index = students.indexWhere((s) => s.id == studentId);
    if (index != -1) {
      students[index].marks = newMarks;
      await saveAll();
    }
  }

  Future<void> addNotice(String text) async {
    notices.insert(0, text);
    await saveAll();
  }

  Future<void> deleteNotice(int index) async {
    notices.removeAt(index);
    await saveAll();
  }

  Future<void> addHomework(HomeworkModel hw) async {
    homeworks.insert(0, hw);
    await saveAll();
  }

  Future<void> deleteHomework(int index) async {
    homeworks.removeAt(index);
    await saveAll();
  }
}

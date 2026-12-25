import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StudentModel {
  final String id;
  String name;
  String rollNo;
  String className;
  String phone;
  int feeAmount;
  bool feePaid;
  int totalDays;
  int presentDays;

  StudentModel({
    required this.id,
    required this.name,
    required this.rollNo,
    required this.className,
    required this.phone,
    required this.feeAmount,
    required this.feePaid,
    this.totalDays = 20,
    this.presentDays = 18,
  });

  double get attendancePercent =>
      totalDays == 0 ? 0 : (presentDays / totalDays) * 100;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'rollNo': rollNo,
        'className': className,
        'phone': phone,
        'feeAmount': feeAmount,
        'feePaid': feePaid,
        'totalDays': totalDays,
        'presentDays': presentDays,
      };

  factory StudentModel.fromMap(Map<String, dynamic> map) => StudentModel(
        id: map['id'] ?? '',
        name: map['name'] ?? '',
        rollNo: map['rollNo'] ?? '',
        className: map['className'] ?? '10-A',
        phone: map['phone'] ?? '',
        feeAmount: (map['feeAmount'] as num?)?.toInt() ?? 2500,
        feePaid: map['feePaid'] ?? false,
        totalDays: (map['totalDays'] as num?)?.toInt() ?? 20,
        presentDays: (map['presentDays'] as num?)?.toInt() ?? 18,
      );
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

  List<StudentModel> students = [];
  List<String> notices = [];
  List<HomeworkModel> homeworks = [];

  Future<void> init() async {
    // Load Students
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
          feeAmount: 2500,
          feePaid: true,
          totalDays: 25,
          presentDays: 23,
        ),
        StudentModel(
          id: '2',
          name: 'Ananya Verma',
          rollNo: '102',
          className: '10-A',
          phone: '9876501234',
          feeAmount: 2500,
          feePaid: false,
          totalDays: 25,
          presentDays: 22,
        ),
        StudentModel(
          id: '3',
          name: 'Rohan Gupta',
          rollNo: '103',
          className: '10-A',
          phone: '9812345678',
          feeAmount: 2500,
          feePaid: true,
          totalDays: 25,
          presentDays: 20,
        ),
      ];
    }

    // Load Notices
    final String? noticesJson = await _prefs.getString('notices_data');
    if (noticesJson != null) {
      notices = List<String>.from(jsonDecode(noticesJson));
    } else {
      notices = [
        'Parent-Teacher Meeting (PTM) is Saturday 10:00 AM ko hai.',
        'Annual Sports Day ke liye registration shuru ho gaya hai.',
      ];
    }

    // Load Homeworks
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
}

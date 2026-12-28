// file: lib/student_provider.dart
import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:localstorage/localstorage.dart';
import 'student_model.dart';

class StudentProvider with ChangeNotifier {
  final LocalStorage storage;
  List<Student> _students = [];
  String _sortBy = 'name'; // 'name' or 'age'

  StudentProvider({required this.storage}) {
    _loadSortFromStorage();
    _loadStudentsFromStorage();
  }

  // Challenge 3: a sorted copy of the list, so the saved order never changes.
  List<Student> get students {
    final sorted = [..._students];
    if (_sortBy == 'age') {
      sorted.sort((a, b) => a.age.compareTo(b.age));
    } else {
      sorted.sort((a, b) => _fullName(a).compareTo(_fullName(b)));
    }
    return sorted;
  }

  String get sortBy => _sortBy;

  String _fullName(Student student) =>
      '${student.firstName} ${student.lastName}'.toLowerCase();

  void _loadSortFromStorage() {
    _sortBy = storage.getItem('sortBy') ?? 'name';
  }

  void setSortBy(String sortBy) {
    _sortBy = sortBy;
    storage.setItem('sortBy', sortBy);
    notifyListeners();
  }

  void _loadStudentsFromStorage() async {
    var data = storage.getItem('students');
    if (data != null) {
      _students = List<Student>.from((jsonDecode(data) as List)
          .map((item) => Student.fromMap(item as Map<String, dynamic>)));
      notifyListeners();
    }
  }

  void _saveToStorage() {
    storage.setItem('students',
        jsonEncode(_students.map((student) => student.toMap()).toList()));
  }

  void addStudent(Student student) {
    _students.add(student);
    _saveToStorage();
    notifyListeners();
  }

  void deleteStudent(int id) {
    _students.removeWhere((element) => element.id == id);
    _saveToStorage();
    notifyListeners();
  }

  void updateStudent(Student student) {
    var index = _students.indexWhere((element) => element.id == student.id);
    if (index != -1) {
      _students[index] = student;
      _saveToStorage();
      notifyListeners();
    }
  }
}

import 'package:supabase_flutter/supabase_flutter.dart';

import '../Model/student_model (2).dart';

class StudentController {
  final supabase = Supabase.instance.client;

  // #4: Get all students from Supabase
  Future<List<Student>> getStudents() async {
    final data = await supabase.from('students').select();
    return data.map((item) => Student.fromMap(item)).toList();
  }

  // #4: Add student to Supabase
  Future<void> addStudent(Student student) async {
    await supabase.from('students').insert(student.toMap());
  }

  // #5: Delete student from Supabase by ID
  Future<void> deleteStudent(int id) async {
    await supabase.from('students').delete().eq('id', id);
  }

  // #6: Filter students by name (case-insensitive search)
  // If query is empty, return all students
  List<Student> searchStudents(List<Student> students, String query) {
    if (query.isEmpty) {
      return students;
    }
    return students
        .where((student) =>
            student.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  // #7: Calculate the class average
  // Sum all student averages and divide by total students
  // Return 0 if list is empty
  double getClassAverage(List<Student> students) {
    if (students.isEmpty) {
      return 0.0;
    }
    double totalAverage =
        students.fold(0.0, (sum, student) => sum + student.average);
    return totalAverage / students.length;
  }

  // Count students who passed
  int countPassed(List<Student> students) {
    int count = 0;
    for (var student in students) {
      if (student.status == 'Passed') count++;
    }
    return count;
  }

  // #8: Count students who failed
  // Similar to countPassed but check for 'Failed' status
  int countFailed(List<Student> students) {
    int count = 0;
    for (var student in students) {
      if (student.status == 'Failed') count++;
    }
    return count;
  }
}
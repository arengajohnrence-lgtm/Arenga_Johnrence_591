import 'package:modelhandling/Model/student.dart';

class Studentservice {
  Future<List<Student>> fetchStudent() async {
    await Future.delayed(const Duration(seconds: 2));

    final rawData = [
      {'id': '26-0345-93', 'name': 'Jose Chen', 'age': '17', 'gpa': '2.0'},
      {'id': '26-0345-93', 'name': 'Manuel Char', 'age': '18', 'gpa': '3.0'},
      {
        'id': '26-0345-93',
        'name': 'Automatik Char',
        'age': '17',
        'gpa': '1.67',
      },
    ];

    return rawData.map((data) => Student.fromMap(data)).toList();
  }
}

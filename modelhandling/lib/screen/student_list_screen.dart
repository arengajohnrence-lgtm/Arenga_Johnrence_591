import 'package:flutter/material.dart';
import 'package:modelhandling/Data/studentdata.dart';
import 'package:modelhandling/Model/student.dart';

class StudentListScreen extends StatefulWidget {
  const StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final Studentservice _studentservice = Studentservice();

  List<Student> students = [];
  bool loading = false;
  String? errormessage;

  Future<void> loadStudent() async {
    setState(() {
      loading = true;
      errormessage = null;
    });

    try {
      final loadedStudents = await _studentservice.fetchStudent();
      setState(() {
        students = loadedStudents;
      });
    } catch (e) {
      setState(() {
        errormessage = 'failed to load student';
      });
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  void initState() {
    loadStudent();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : (students.isEmpty
                ? Center(child: Text(errormessage ?? 'No students found'))
                : ListView.builder(
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final student = students[index];
                      return ListTile(
                        title: Text(student.name),
                        subtitle: Text(
                          'age: ${student.age} | GPA: ${student.gpa}',
                        ),
                      );
                    },
                  )),
    );
  }
}

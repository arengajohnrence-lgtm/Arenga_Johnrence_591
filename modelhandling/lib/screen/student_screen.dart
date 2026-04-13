
import 'package:flutter/material.dart';
import '../controller/student_controller.dart';
import '../Model/student.dart';

class StudentScreen extends StatefulWidget {
  const StudentScreen({super.key});

  @override
  State<StudentScreen> createState() => _StudentScreenState();
}

class _StudentScreenState extends State<StudentScreen> {
  // Instantiate the controller
  final StudentController _controller = StudentController();

  // Text controllers for input fields
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _quizController = TextEditingController();
  final TextEditingController _activityController = TextEditingController();
  final TextEditingController _examController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  List<Student> _allStudents = [];
  List<Student> _filteredStudents = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStudents();
    _searchController.addListener(_filterStudents);
  }

  // #9: Load students from Supabase and display
  Future<void> _loadStudents() async {
    try {
      setState(() => _isLoading = true);
      final students = await _controller.getStudents();
      setState(() {
        _allStudents = students;
        _filteredStudents = students;
        _isLoading = false;
      });
    } catch (e) {
      _showMessage('Error loading students: $e');
      setState(() => _isLoading = false);
    }
  }

  // Filter students by search query
  void _filterStudents() {
    final query = _searchController.text;
    setState(() {
      _filteredStudents =
          _controller.searchStudents(_allStudents, query);
    });
  }

  // Helper: show a snackbar message
  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  // #10: Create Student object from text fields and add to Supabase
  Future<void> _addStudent() async {
    final name = _nameController.text.trim();
    final quiz = double.tryParse(_quizController.text.trim()) ?? 0.0;
    final activity = double.tryParse(_activityController.text.trim()) ?? 0.0;
    final exam = double.tryParse(_examController.text.trim()) ?? 0.0;

    if (name.isEmpty) {
      _showMessage('Please enter student name.');
      return;
    }

    try {
      final student = Student(
        name: name,
        quiz: quiz,
        activity: activity,
        exam: exam,
      );
      await _controller.addStudent(student);
      _showMessage('Student added successfully!');

      // Clear inputs after adding
      _nameController.clear();
      _quizController.clear();
      _activityController.clear();
      _examController.clear();

      // Reload students
      await _loadStudents();
    } catch (e) {
      _showMessage('Error adding student: $e');
    }
  }

  // #11: Call controller.deleteStudent() in dialog
  Future<void> _deleteStudent(int id) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this student?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _controller.deleteStudent(id);
                _showMessage('Student deleted successfully!');
                await _loadStudents();
              } catch (e) {
                _showMessage('Error deleting student: $e');
              }
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Delete'),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quizController.dispose();
    _activityController.dispose();
    _examController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final classAverage = _controller.getClassAverage(_allStudents);
    final passed = _controller.countPassed(_allStudents);
    final failed = _controller.countFailed(_allStudents);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Grade Calculator'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Statistics Card
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Class Statistics',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Class Average:',
                                      style:
                                          TextStyle(fontWeight: FontWeight.bold)),
                                  Text(
                                    classAverage.toStringAsFixed(2),
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Passed:',
                                      style:
                                          TextStyle(fontWeight: FontWeight.bold)),
                                  Text(
                                    '$passed',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Failed:',
                                      style:
                                          TextStyle(fontWeight: FontWeight.bold)),
                                  Text(
                                    '$failed',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Add Student Form
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Add New Student',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Name',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _quizController,
                                  decoration: const InputDecoration(
                                    labelText: 'Quiz',
                                    border: OutlineInputBorder(),
                                  ),
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: _activityController,
                                  decoration: const InputDecoration(
                                    labelText: 'Activity',
                                    border: OutlineInputBorder(),
                                  ),
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _examController,
                            decoration: const InputDecoration(
                              labelText: 'Exam',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _addStudent,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue.shade800,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: const Text('Add Student'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Search Bar
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      labelText: 'Search Student by Name',
                      border: OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Student List
                  const Text(
                    'Students',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_filteredStudents.isEmpty)
                    const Center(
                      child: Text('No students found.'),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _filteredStudents.length,
                      itemBuilder: (context, index) {
                        final student = _filteredStudents[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        student.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Quiz: ${student.quiz} | Activity: ${student.activity} | Exam: ${student.exam}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Text(
                                            'Average: ${student.average.toStringAsFixed(2)}',
                                            style:
                                                const TextStyle(fontSize: 12),
                                          ),
                                          const SizedBox(width: 12),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: student.status ==
                                                      'Passed'
                                                  ? Colors.green
                                                  : Colors.red,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              student.status,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () {
                                    if (student.id != null) {
                                      _deleteStudent(student.id!);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
    );
  }
}

 
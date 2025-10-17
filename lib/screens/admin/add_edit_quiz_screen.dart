// In file: lib/screens/admin/add_edit_quiz_screen.dart

import 'package:flutter/material.dart';
import 'package:finale_fire_test_115/models/quiz_model.dart';
import 'package:finale_fire_test_115/models/question_model.dart';
import 'package:finale_fire_test_115/services/firestore_service.dart';

class AddEditQuizScreen extends StatefulWidget {
  final QuizModel? quiz;

  AddEditQuizScreen({this.quiz});

  @override
  _AddEditQuizScreenState createState() => _AddEditQuizScreenState();
}

class _AddEditQuizScreenState extends State<AddEditQuizScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirestoreService _firestoreService = FirestoreService();
  
  late String _quizId;
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  
  bool _isNewQuiz = true;

  @override
  void initState() {
    super.initState();
    _isNewQuiz = widget.quiz == null;
    _quizId = widget.quiz?.id ?? ''; // If it's a new quiz, the ID is initially empty
    _titleController = TextEditingController(text: widget.quiz?.title ?? '');
    _descriptionController = TextEditingController(text: widget.quiz?.description ?? '');
  }
  
  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // ============== ฟังก์ชัน Dialog ที่สมบูรณ์แบบ ==================
  void _showQuestionDialog({QuestionModel? question}) {
      final isEditing = question != null;
      final _questionFormKey = GlobalKey<FormState>();

      String questionText = isEditing ? question.questionText : '';
      List<String> options = isEditing ? List.from(question.options) : ['', '', '', ''];
      int correctOptionIndex = isEditing ? question.correctOptionIndex : 0;
      
      // Use list of controllers for options for easier management
      List<TextEditingController> optionControllers = List.generate(4, (index) => TextEditingController(text: options[index]));

      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(isEditing ? 'Edit Question' : 'Add New Question'),
            content: SingleChildScrollView(
              child: Form(
                key: _questionFormKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      initialValue: questionText,
                      decoration: InputDecoration(labelText: 'Question Text', border: OutlineInputBorder()),
                      validator: (val) => val!.isEmpty ? 'This field is required' : null,
                      onSaved: (val) => questionText = val!,
                    ),
                    SizedBox(height: 16),
                    ...List.generate(4, (index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: TextFormField(
                          controller: optionControllers[index],
                          decoration: InputDecoration(labelText: 'Option ${index + 1}', border: OutlineInputBorder()),
                          validator: (val) => val!.isEmpty ? 'This field is required' : null,
                          onSaved: (val) => options[index] = val!,
                        ),
                      );
                    }),
                    SizedBox(height: 16),
                    // StatefulBuilder is crucial to update the state inside the dialog
                    StatefulBuilder(builder: (context, setDialogState){
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                              Text('Select the correct answer:'),
                             ...List.generate(4, (index) => RadioListTile<int>(
                                contentPadding: EdgeInsets.zero,
                                title: Text('Option ${index + 1}'),
                                value: index,
                                groupValue: correctOptionIndex,
                                onChanged: (val) {
                                  if(val != null) {
                                      setDialogState(() => correctOptionIndex = val);
                                  }
                                },
                              ))
                          ],
                        );
                    }),
                  ],
                ),
              ),
            ),
             actions: [
                TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('Cancel')),
                ElevatedButton(
                  child: Text('Save Question'),
                  onPressed: () async {
                      if(_questionFormKey.currentState!.validate()){
                          _questionFormKey.currentState!.save();
                          
                          final questionData = {
                            'questionText': questionText,
                            'options': options,
                            'correctOptionIndex': correctOptionIndex
                          };
                          
                          if (isEditing) {
                             await _firestoreService.updateQuestion(_quizId, question.id, questionData);
                          } else {
                             await _firestoreService.addQuestion(_quizId, questionData);
                          }

                          Navigator.of(context).pop();
                      }
                  }
                ),
            ],
          );
        },
      );
  }
  // ==========================================================
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNewQuiz ? 'Create New Quiz' : 'Edit Quiz'),
        actions: [
          // Save button for the Quiz Title/Description
          IconButton(
            icon: Icon(Icons.save),
            tooltip: 'Save Quiz Details',
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                _formKey.currentState!.save();
                
                final quizData = {
                  'title': _titleController.text,
                  'description': _descriptionController.text,
                };

                if (_isNewQuiz) {
                  // If it's a new quiz, add it to Firestore and get the new ID
                  final docRef = await _firestoreService.addQuiz(quizData);
                   setState(() {
                      _quizId = docRef.id;
                      _isNewQuiz = false; // It's no longer a new quiz
                   });
                   ScaffoldMessenger.of(context).showSnackBar(
                     SnackBar(content: Text('Quiz details saved! You can now add questions below.'))
                   );
                } else {
                  // If we are editing, just update the existing document
                  await _firestoreService.updateQuiz(_quizId, quizData);
                  ScaffoldMessenger.of(context).showSnackBar(
                     SnackBar(content: Text('Quiz details updated successfully.'))
                   );
                   FocusScope.of(context).unfocus(); // Hide keyboard
                }
              }
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
             Form(
                key: _formKey,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                    TextFormField(
                        controller: _titleController,
                        decoration: InputDecoration(labelText: 'Quiz Title', border: OutlineInputBorder()),
                        validator: (val) => val!.isEmpty ? 'Please enter a title' : null,
                    ),
                    SizedBox(height: 16),
                    TextFormField(
                        controller: _descriptionController,
                        decoration: InputDecoration(labelText: 'Quiz Description', border: OutlineInputBorder()),
                        validator: (val) => val!.isEmpty ? 'Please enter a description' : null,
                    ),
                    ],
                ),
            ),
             Divider(height: 40),
             Text('Questions', style: Theme.of(context).textTheme.headlineMedium),
             Expanded(
               child: _isNewQuiz 
                 // If it's a new Quiz, show a message
                 ? Center(child: Text('Save the quiz details first to enable adding questions.')) 
                 // If it's an existing Quiz, show the list of questions
                 : StreamBuilder<List<QuestionModel>>(
                  stream: _firestoreService.getQuestions(_quizId),
                  builder: (context, snapshot) {
                      if(snapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator());
                      }
                      final questions = snapshot.data ?? [];
                      if(questions.isEmpty) {
                        return Center(
                         child: Text(
                           'No questions yet.\nPress the "+" button to add your first question.',
                           textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey[600]),)
                      );
                      }
                      
                      return ListView.builder(
                        itemCount: questions.length,
                        itemBuilder: (context, index){
                           final question = questions[index];
                           return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                 title: Text(question.questionText, maxLines: 2, overflow: TextOverflow.ellipsis,),
                                 subtitle: Text('Correct Answer: Option ${question.correctOptionIndex + 1}'),
                                 trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                       IconButton(
                                          icon: Icon(Icons.edit, color: Theme.of(context).primaryColor),
                                          onPressed: () => _showQuestionDialog(question: question),
                                       ),
                                       IconButton(
                                          icon: Icon(Icons.delete, color: Colors.redAccent),
                                          onPressed: () async {
                                              final confirm = await showDialog<bool>(
                                                context: context,
                                                builder: (context) => AlertDialog(
                                                  title: Text('Delete Question?'),
                                                  content: Text('Are you sure you want to delete this question? This cannot be undone.'),
                                                  actions: [
                                                    TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text('Cancel')),
                                                    TextButton(
                                                      child: Text('DELETE', style: TextStyle(color: Colors.red)),
                                                      onPressed: () => Navigator.of(context).pop(true), 
                                                    ),
                                                  ],
                                                ),
                                              );
                                              
                                              if (confirm == true) {
                                                await _firestoreService.deleteQuestion(_quizId, question.id);
                                              }
                                          },
                                       ),
                                    ],
                                 ),
                              ),
                           );
                        }
                      );
                  }
               ),
             )
          ],
        ),
      ),
      // The FloatingActionButton is only visible once the quiz has been saved for the first time
       floatingActionButton: _isNewQuiz ? null : FloatingActionButton(
        tooltip: 'Add Question',
        child: Icon(Icons.add),
        onPressed: () => _showQuestionDialog(),
      ),
    );
  }
}
import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:quiz_app/Screens/result_screen.dart';

class QuizScreen extends StatefulWidget {
  final String category;
  final String categoryId;
  final String userId;

  const QuizScreen({super.key, required this.category, required this.categoryId, required this.userId});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

enum AnswerStatus { correct, wrong, dropped }

class _QuizScreenState extends State<QuizScreen> {
  List<Map<String, dynamic>> questions = [];
  int currentQuestionIndex = 0;
  List<String> options = [];
  bool loading = true;
  Timer? _timer;
  int count = 15;

  String? selectedOption;

  List<AnswerStatus> answerStatuses = [];


  void startTimer() {
    _timer?.cancel();
    setState(() {
      count = 15; // Reset to 15 each new question
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (count > 1) {
        setState(() {
          count--;
        });
      } else {
        timer.cancel();
        handleTimeout();
      }
    });
  }

  void handleTimeout() {
    answerStatuses.add(AnswerStatus.dropped);

    if (currentQuestionIndex < questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
      });
      prepareOptions();
      startTimer();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            answerStatuses: answerStatuses,
          ),
        ),
      );
    }
  }


  @override
  void initState() {
    super.initState();
    fetchQuizzes();
  }

  Future<void> fetchQuizzes() async {
    setState(() {
      loading = true;
    });
    try {
      // OpenTDB API URL with fixed category=12 (Entertainment: Music), 10 easy questions, multiple choice
      final url = Uri.parse(
          "https://opentdb.com/api.php?amount=10&category=${widget.categoryId}&difficulty=easy&type=multiple");
      final response = await http.get(url);
      print('Status code: ${response.statusCode}');
      print('Response body: ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> results = data['results'];
        print("Fetched ${results.length} questions");

        // Each result has question, correct_answer, incorrect_answers (list)
        setState(() {
          questions = results.map<Map<String, dynamic>>((item) {
            return {
              "question": htmlDecode(item['question']),
              "correct_answer": htmlDecode(item['correct_answer']),
              "incorrect_answers": (item['incorrect_answers'] as List<dynamic>)
                  .map((e) => htmlDecode(e as String))
                  .toList(),
            };
          }).toList();
          if (questions.isNotEmpty) {
            prepareOptions();
          }
          loading = false;
        });

      } else {
        print("API error: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching quiz data: $e");
    }
    setState(() {
      loading = false;
    });
  }

  // Prepare options for current question - mix correct + incorrect answers
  void prepareOptions() {
    if (questions.isEmpty) return;
    final current = questions[currentQuestionIndex];
    options = List<String>.from(current['incorrect_answers']);
    options.add(current['correct_answer']);
    options.shuffle();
    selectedOption = null;
    setState(() {});
    startTimer();
  }


  void nextQuestion() {
    if (selectedOption == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select an option")));
      return;
    }
    _timer?.cancel();

    // Check if correct or wrong
    if (selectedOption == questions[currentQuestionIndex]['correct_answer']) {
      answerStatuses.add(AnswerStatus.correct);
    } else {
      answerStatuses.add(AnswerStatus.wrong);
    }

    if (currentQuestionIndex < questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
      });
      prepareOptions();
      startTimer();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            answerStatuses: answerStatuses,
          ),
        ),
      );
    }
  }



  // Utility to decode HTML entities like &quot; &amp; etc. from OpenTDB
  String htmlDecode(String input) {
    return input
        .replaceAll('&quot;', '"')
        .replaceAll("&#039;", "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&eacute;', 'é')
        .replaceAll('&ouml;', 'ö')
        .replaceAll('&rsquo;', '’')
        .replaceAll('&ldquo;', '“')
        .replaceAll('&rdquo;', '”');
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
          body: Stack(
              children: [
                SizedBox(
                  height: double.infinity,
                  width: double.infinity,
                  child: Image.asset(
                    "assets/images/red_bg3.jpg",
                    fit: BoxFit.cover,
                  ),
                ),

                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0), // Adjust blur level
                  child: Container(
                    color: Colors.white.withAlpha(25), // Transparent overlay
                  ),
                ),
                Center(child: CircularProgressIndicator()),
              ])
      );
    }

    if (questions.isEmpty) {
      return Scaffold(
          body: Stack(
            children: [
            SizedBox(
            height: double.infinity,
            width: double.infinity,
            child: Image.asset(
              "assets/images/red_bg3.jpg",
              fit: BoxFit.cover,
            ),
          ),

          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0), // Adjust blur level
            child: Container(
              color: Colors.white.withAlpha(25), // Transparent overlay
            ),
          ),
          Center(child: Text("No questions available.")),
          ])
    );
    }

    final question = questions[currentQuestionIndex]['question'];

    return Scaffold(
      body: Stack(
        children: [
          SizedBox(
            height: double.infinity,
            width: double.infinity,
            child: Image.asset(
              "assets/images/red_bg3.jpg",
              fit: BoxFit.cover,
            ),
          ),

          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0), // Adjust blur level
            child: Container(
              color: Colors.white.withAlpha(25), // Transparent overlay
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text('Category: ${widget.category}', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic, fontSize: 22),),
                  SizedBox(height: 10,),
                  Stack(
                    children: [
                      Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 35.0),
                          child: Card(
                            color: Colors.deepOrange.withAlpha(100),
                            child: SizedBox(
                              width: double.infinity,
                              child: Padding(
                                padding: const EdgeInsets.all(20.0),
                                child: Column(
                                  children: [
                                    const SizedBox(height: 40),
                                    Text(
                                      "Question ${currentQuestionIndex + 1}/${questions.length}",
                                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      question,
                                      style: const TextStyle(fontSize: 18, color: Colors.white),
                                    ),
                                    const SizedBox(height: 10),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.topCenter,
                        child: CircleAvatar(
                          radius: 45,
                          backgroundColor: Colors.red,
                          child: Text('${count}',style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),),
                        ),
                      ),
                    ],
                  ),
            
                  const SizedBox(height: 20),
                  for (int i = 0; i < options.length; i++)
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      decoration: BoxDecoration(
                        color: selectedOption == options[i] ? Colors.deepPurple : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selectedOption == options[i] ? Colors.white : Colors.white24,
                          width: 2,
                        ),
                      ),
                      child: ListTile(
                        title: Center(
                          child: Text(
                            options[i],
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: selectedOption == options[i] ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                        onTap: () {
                          setState(() {
                            selectedOption = options[i];
                          });
                        },
                      ),
                    ),
            
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.navigate_next, color: Colors.white),
                      label: Text('Next', style: TextStyle(fontSize: 18)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        foregroundColor: Colors.white,
                        minimumSize: Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        textStyle: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onPressed: nextQuestion,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}


import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:quiz_app/Screens/home_Screen.dart';
import 'package:quiz_app/Screens/quiz_screen.dart';


class ResultScreen extends StatefulWidget {
  final List<AnswerStatus> answerStatuses;
  ResultScreen({required this.answerStatuses, Key? key}) : super(key: key);

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  @override
  Widget build(BuildContext context) {
    int correct = widget.answerStatuses.where((a) => a == AnswerStatus.correct).length;
    int wrong = widget.answerStatuses.where((a) => a == AnswerStatus.wrong).length;
    int dropped = widget.answerStatuses.where((a) => a == AnswerStatus.dropped).length;

    int total = correct + wrong + dropped;
    double percent = total == 0 ? 0 : (correct / total) * 100;

    return Scaffold(
      body: Stack(
        children: [
          // Background
          Container(
            height: double.infinity,
            width: double.infinity,
            child: Image.asset(
              "assets/images/red_bg3.jpg",
              fit: BoxFit.cover,
            ),
          ),
          // Blur effect
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8.0, sigmaY: 8.0),
            child: Container(
              color: Colors.black.withOpacity(0.4),
            ),
          ),
          // Content
          SafeArea(
            child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(height: 30),
                        Column(
                            children: [
                              Icon(
                                percent >= 80
                                    ? Icons.emoji_events
                                    : percent >= 50
                                    ? Icons.star
                                    : Icons.celebration_outlined,
                                color: Colors.amberAccent,
                                size: 60,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'Quiz Results',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              SizedBox(height: 16),
                              AnimatedScoreCircle(
                                label: "Score",
                                score: correct,
                                total: total,
                                color: Colors.deepOrange,
                              ),
                            ],
                          ),
                        SizedBox(height: 44),
                        // Statistics row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ResultStatCard(
                              label: "Correct",
                              icon: Icons.check_circle,
                              value: correct,
                              color: Colors.green,
                            ),
                            SizedBox(width: 10),
                            ResultStatCard(
                              label: "Wrong",
                              icon: Icons.cancel,
                              value: wrong,
                              color: Colors.red,
                            ),
                            SizedBox(width: 10),
                            ResultStatCard(
                              label: "Skipped",
                              icon: Icons.hourglass_empty,
                              value: dropped,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                        SizedBox(height: 40),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 50, 16, 50),
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pushReplacement(
                                  context, MaterialPageRoute(builder: (context) => HomeScreen()));
                            },
                            icon: Icon(Icons.home, color: Colors.white),
                            label: Text('Go Home', style: TextStyle(fontSize: 18)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepOrange,
                              foregroundColor: Colors.white,
                              minimumSize: Size(double.infinity, 56),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              textStyle: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

// Fancy animated progress circle for score
class AnimatedScoreCircle extends StatelessWidget {
  final String label;
  final int score;
  final int total;
  final Color color;

  const AnimatedScoreCircle({
    required this.label,
    required this.score,
    required this.total,
    required this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    double percent = total == 0 ? 0 : (score / total);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: percent),
      duration: Duration(milliseconds: 1500),
      curve: Curves.easeOut,
      builder: (context, value, _) {
        return SizedBox(
          width: 120,
          height: 120,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: value,
                strokeWidth: 12,
                backgroundColor: Colors.white24,
                valueColor: AlwaysStoppedAnimation(color),
              ),
              Center(
                child: Text(
                  "${(value * 100).toInt()}%",
                  style: TextStyle(
                    color: color,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Statistic card widget
class ResultStatCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final int value;
  final Color color;

  const ResultStatCard({
    required this.label,
    required this.icon,
    required this.value,
    required this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: color.withOpacity(0.85),
      child: SizedBox(
        width: 100,
        height: 120,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 5),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 34),
              SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 3),
              Text(
                value.toString(),
                style: TextStyle(
                  fontSize: 27,
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  shadows: [
                    Shadow(
                      blurRadius: 4,
                      color: Colors.black38,
                      offset: Offset(1, 2),
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

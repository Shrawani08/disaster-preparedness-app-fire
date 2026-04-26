import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'homepage.dart';

class mkQuiz extends StatefulWidget {
  const mkQuiz({super.key});

  @override
  State<mkQuiz> createState() => _mkQuizState();
}

class _mkQuizState extends State<mkQuiz> with TickerProviderStateMixin {
  int _questionIndex = 0;
  int _totalScore = 0;
  int? _selectedIndex;
  bool _isAnswered = false;

  // Track user selections for the report
  final List<int?> _userAnswers = [];

  late AnimationController _timerController;
  Timer? _timer;
  int _remainingTime = 10;

  final List<Map<String, Object>> _questions = [
    {
      'question': 'If your clothes catch fire, what should you do immediately?',
      'explanation': 'Stop, Drop, and Roll is the standard procedure to smother flames and prevent them from reaching your face.',
      'answers': [
        {'text': 'Run for water', 'isCorrect': false},
        {'text': 'Stop, Drop, and Roll', 'isCorrect': true},
        {'text': 'Fan the flames with your hands', 'isCorrect': false},
        {'text': 'Take your clothes off quickly', 'isCorrect': false},
      ],
    },
    {
      'question': 'What should you do if a room is filling with smoke?',
      'explanation': 'Smoke rises, so the cleanest air is near the floor. Staying low helps you breathe and see better.',
      'answers': [
        {'text': 'Stand tall to see better', 'isCorrect': false},
        {'text': 'Cover your mouth and stay low to the floor', 'isCorrect': true},
        {'text': 'Open all the windows', 'isCorrect': false},
        {'text': 'Hide in a closet', 'isCorrect': false},
      ],
    },
    {
      'question': 'In the PASS method for fire extinguishers, what does the first "S" stand for?',
      'explanation': 'PASS stands for: Pull the pin, Aim at the base, Squeeze the lever, and Sweep from side to side.',
      'answers': [
        {'text': 'Sweep', 'isCorrect': false},
        {'text': 'Squeeze the lever', 'isCorrect': true},
        {'text': 'Stay back', 'isCorrect': false},
        {'text': 'Spray', 'isCorrect': false},
      ],
    },
    {
      'question': 'Why should you touch a door with the back of your hand before opening?',
      'explanation': 'The back of the hand is more sensitive to heat and prevents your palm from being burned, which could hinder your ability to crawl or climb.',
      'answers': [
        {'text': 'To check if the door is locked', 'isCorrect': false},
        {'text': 'To check for heat/fire on the other side', 'isCorrect': true},
        {'text': 'To feel for vibrations', 'isCorrect': false},
        {'text': 'To clean the handle', 'isCorrect': false},
      ],
    },
    {
      'question': 'How often should you test your home smoke alarms?',
      'explanation': 'Testing monthly ensures the batteries and sensors are functioning correctly before an actual emergency.',
      'answers': [
        {'text': 'Once a year', 'isCorrect': false},
        {'text': 'Every month', 'isCorrect': true},
        {'text': 'Only when they beep', 'isCorrect': false},
        {'text': 'Every six months', 'isCorrect': false},
      ],
    },
    {
      'question': 'What is the best way to put out a small grease fire in a pan?',
      'explanation': 'Water causes grease fires to explode. Smothering the fire with a lid removes the oxygen source.',
      'answers': [
        {'text': 'Throw water on it', 'isCorrect': false},
        {'text': 'Slide a lid over it and turn off heat', 'isCorrect': true},
        {'text': 'Use a wet towel', 'isCorrect': false},
        {'text': 'Blow on it', 'isCorrect': false},
      ],
    },
    {
      'question': 'If trapped in a fire, what is the best way to signal for help?',
      'explanation': 'Signaling with a bright object at a window makes it easier for firefighters to locate you from outside.',
      'answers': [
        {'text': 'Hide under the bed', 'isCorrect': false},
        {'text': 'Wave a bright cloth or light at the window', 'isCorrect': true},
        {'text': 'Keep the door open', 'isCorrect': false},
        {'text': 'Shout as loud as possible constantly', 'isCorrect': false},
      ],
    },
    {
      'question': 'What should every family have for a fire emergency?',
      'explanation': 'A clear escape plan ensures everyone knows how to get out and where to meet, reducing panic.',
      'answers': [
        {'text': 'An escape plan and meeting place', 'isCorrect': true},
        {'text': 'Heavy blankets in every room', 'isCorrect': false},
        {'text': 'Storage bins in hallways', 'isCorrect': false},
        {'text': 'A map of the local fire station', 'isCorrect': false},
      ],
    },
    {
      'question': 'What should you NEVER use to put out an electrical fire?',
      'explanation': 'Water conducts electricity and can lead to severe electric shock or spreading the fire.',
      'answers': [
        {'text': 'A Class C fire extinguisher', 'isCorrect': false},
        {'text': 'Baking soda', 'isCorrect': false},
        {'text': 'Water', 'isCorrect': true},
        {'text': 'A fire blanket', 'isCorrect': false},
      ],
    },
    {
      'question': 'During a fire in a multi-story building, you should use:',
      'explanation': 'Elevators can fail or become smoke traps during a fire. Always use the stairs.',
      'answers': [
        {'text': 'The elevator', 'isCorrect': false},
        {'text': 'The stairs', 'isCorrect': true},
        {'text': 'The roof access', 'isCorrect': false},
        {'text': 'The balcony', 'isCorrect': false},
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _timerController = AnimationController(vsync: this, duration: const Duration(seconds: 10));
    _startTimer();
  }

  void _startTimer() {
    _remainingTime = 10;
    _selectedIndex = null;
    _isAnswered = false;
    _timerController.reset();
    _timerController.forward();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime > 0) {
        setState(() => _remainingTime--);
      } else {
        _handleTimeUp();
      }
    });
  }

  void _handleTimeUp() {
    _submitAnswer(-1);
  }

  void _submitAnswer(int index) {
    if (_isAnswered) return;
    _timer?.cancel();

    setState(() {
      _selectedIndex = index;
      _isAnswered = true;
      _userAnswers.add(index); // Store the answer for the report
      if (index != -1) {
        final isCorrect = (_questions[_questionIndex]['answers'] as List)[index]['isCorrect'] as bool;
        if (isCorrect) _totalScore += 10;
      }
    });

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) {
        setState(() {
          if (_questionIndex < _questions.length - 1) {
            _questionIndex++;
            _startTimer();
          } else {
            _questionIndex++;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topLeft,
            radius: 1.5,
            colors: [Colors.blue.withOpacity(0.1), Colors.transparent],
          ),
        ),
        child: SafeArea(
          child: _questionIndex < _questions.length ? _buildQuizView() : _buildResultView(),
        ),
      ),
    );
  }

  Widget _buildQuizView() {
    double progress = (_questionIndex + 1) / _questions.length;
    var currentAnswers = _questions[_questionIndex]['answers'] as List<Map<String, Object>>;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          const SizedBox(height: 20),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.white10,
            color: Colors.blueAccent,
            minHeight: 8,
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(height: 30),
          _buildHeader(),
          const SizedBox(height: 40),
          _buildQuestionCard(),
          const SizedBox(height: 30),
          Expanded(
            child: ListView.builder(
              itemCount: currentAnswers.length,
              itemBuilder: (context, index) => _buildOption(index, currentAnswers[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          "Question ${_questionIndex + 1}/${_questions.length}",
          style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600),
        ),
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 50, height: 50,
              child: CircularProgressIndicator(
                value: _remainingTime / 10,
                strokeWidth: 4,
                color: _remainingTime <= 3 ? Colors.redAccent : Colors.blueAccent,
                backgroundColor: Colors.white10,
              ),
            ),
            Text("$_remainingTime", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildQuestionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: Text(
        _questions[_questionIndex]['question'] as String,
        style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold, height: 1.4),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildOption(int index, Map<String, Object> answer) {
    bool isSelected = _selectedIndex == index;
    bool isCorrect = answer['isCorrect'] as bool;

    Color getBorderColor() {
      if (!_isAnswered) return isSelected ? Colors.blueAccent : Colors.white10;
      if (isCorrect) return Colors.greenAccent;
      if (isSelected && !isCorrect) return Colors.redAccent;
      return Colors.white10;
    }

    Color getFillColor() {
      if (!_isAnswered) return isSelected ? Colors.blueAccent.withOpacity(0.1) : Colors.white.withOpacity(0.02);
      if (isCorrect) return Colors.greenAccent.withOpacity(0.1);
      if (isSelected && !isCorrect) return Colors.redAccent.withOpacity(0.1);
      return Colors.white.withOpacity(0.02);
    }

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        _submitAnswer(index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: getFillColor(),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: getBorderColor(), width: 2),
        ),
        child: Row(
          children: [
            Text(
              "${String.fromCharCode(65 + index)}.",
              style: TextStyle(
                color: isSelected ? Colors.blueAccent : Colors.white38,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                answer['text'] as String,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
            if (_isAnswered && isCorrect) const Icon(Icons.check_circle, color: Colors.greenAccent),
            if (_isAnswered && isSelected && !isCorrect) const Icon(Icons.cancel, color: Colors.redAccent),
          ],
        ),
      ),
    );
  }

  Widget _buildResultView() {
    final int maxScore = _questions.length * 10;
    final double percentage = _totalScore / maxScore;

    String title;
    String suggestion;
    IconData statusIcon;
    Color statusColor;

    if (percentage >= 0.9) {
      title = "Safety Expert!";
      suggestion = "Outstanding! You have a sharp mind for fire safety.";
      statusIcon = Icons.verified_user_rounded;
      statusColor = Colors.greenAccent;
    } else if (percentage >= 0.7) {
      title = "Great Job!";
      suggestion = "You have a solid understanding. Review the PASS method.";
      statusIcon = Icons.thumb_up_rounded;
      statusColor = Colors.blueAccent;
    } else if (percentage >= 0.5) {
      title = "Keep Practicing";
      suggestion = "You know the basics, but some areas need work.";
      statusIcon = Icons.info_outline_rounded;
      statusColor = Colors.orangeAccent;
    } else {
      title = "Need Improvement";
      suggestion = "Fire safety is critical! Please review the basics immediately.";
      statusIcon = Icons.warning_amber_rounded;
      statusColor = Colors.redAccent;
    }

    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Icon(Icons.emoji_events_outlined, size: 80, color: Colors.amber.withOpacity(0.9)),
              const SizedBox(height: 10),
              const Text("Quiz Completed!", style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 30),

              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  children: [
                    Text(
                      "${(percentage * 100).toInt()}%",
                      style: TextStyle(color: statusColor, fontSize: 54, fontWeight: FontWeight.bold),
                    ),
                    Text("Score: $_totalScore / $maxScore", style: const TextStyle(color: Colors.white38, fontSize: 16)),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // QUIZ REPORT BUTTON
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => QuizReportScreen(questions: _questions, userAnswers: _userAnswers),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.blueAccent.withOpacity(0.5)),
                  ),
                  child: const Center(
                    child: Text(
                      "View Quiz Report",
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(statusIcon, color: statusColor, size: 24),
                        const SizedBox(width: 10),
                        Text(title, style: TextStyle(color: statusColor, fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      suggestion,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              Row(
                children: [
                  _buildAnimatedButton(
                    icon: Icons.home_rounded,
                    color: Colors.white.withOpacity(0.1),
                    isOutlined: true,
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const Homepage()),
                      );
                    },
                  ),
                  const SizedBox(width: 20),
                  _buildAnimatedButton(
                    icon: Icons.refresh_rounded,
                    color: Colors.blueAccent,
                    isOutlined: false,
                    onPressed: () {
                      setState(() {
                        _questionIndex = 0;
                        _totalScore = 0;
                        _userAnswers.clear(); // Reset answers
                      });
                      _startTimer();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    required bool isOutlined,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          height: 65,
          decoration: BoxDecoration(
            color: isOutlined ? Colors.transparent : color,
            borderRadius: BorderRadius.circular(20),
            border: isOutlined ? Border.all(color: Colors.white24, width: 2) : null,
          ),
          child: Icon(icon, color: Colors.white, size: 30),
        ),
      ),
    );
  }
}

// --- QUIZ REPORT SCREEN ---
class QuizReportScreen extends StatelessWidget {
  final List<Map<String, Object>> questions;
  final List<int?> userAnswers;

  const QuizReportScreen({super.key, required this.questions, required this.userAnswers});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("Quiz Report", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: questions.length,
        itemBuilder: (context, index) {
          final question = questions[index];
          final answers = question['answers'] as List<Map<String, Object>>;
          final userAnswerIndex = userAnswers.length > index ? userAnswers[index] : -1;

          // Find correct answer text
          String correctAnswerText = answers.firstWhere((a) => a['isCorrect'] == true)['text'] as String;

          // Check if user was correct
          bool isCorrect = userAnswerIndex != -1 && (answers[userAnswerIndex!]['isCorrect'] as bool);

          return Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Q${index + 1}: ${question['question']}",
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                _reportRow("Your Answer:",
                    userAnswerIndex == -1 ? "Timed Out" : answers[userAnswerIndex!]['text'] as String,
                    userAnswerIndex == -1 ? Colors.orangeAccent : (isCorrect ? Colors.greenAccent : Colors.redAccent)
                ),
                const SizedBox(height: 8),
                if (!isCorrect)
                  _reportRow("Correct Answer:", correctAnswerText, Colors.greenAccent),
                const Divider(color: Colors.white10, height: 30),
                const Text("Explanation:", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                const SizedBox(height: 5),
                Text(
                  question['explanation'] as String,
                  style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _reportRow(String label, String value, Color valueColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white38, fontSize: 14)),
        const SizedBox(width: 8),
        Expanded(child: Text(value, style: TextStyle(color: valueColor, fontSize: 14, fontWeight: FontWeight.w600))),
      ],
    );
  }
}
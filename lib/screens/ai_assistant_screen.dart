import 'package:flutter/material.dart';

class Message {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  Message({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({Key? key}) : super(key: key);

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final List<Message> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<String> _suggestions = [
    'How can I lose weight?',
    'How can I gain weight?',
    'What foods should I eat?',
    'How can I improve my BMI?',
    'What exercises should I do?',
  ];

  @override
  void initState() {
    super.initState();
    // Add welcome message from coach
    _messages.add(
      Message(
        text: "Hi! I am Nova, your offline AI health coach. Ask me anything about fitness, diet, BMI, or select a suggestion below to get started!",
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add(
        Message(text: text, isUser: true, timestamp: DateTime.now()),
      );
    });

    _controller.clear();
    _scrollToBottom();

    // Simulate AI thinking and reply
    Future.delayed(const Duration(milliseconds: 600), () {
      final reply = _generateResponse(text);
      if (mounted) {
        setState(() {
          _messages.add(
            Message(text: reply, isUser: false, timestamp: DateTime.now()),
          );
        });
        _scrollToBottom();
      }
    });
  }

  String _generateResponse(String query) {
    final lower = query.toLowerCase();

    if (lower.contains('lose weight') || lower.contains('slimming') || lower.contains('shed weight')) {
      return '''To lose weight healthily, try these key strategies:

• **Caloric Deficit**: Consume slightly fewer calories than your body burns (around 300-500 kcal deficit).
• **Balanced Diet**: Focus on whole foods, high protein (keeps you full), fiber, and healthy fats.
• **Portion Control**: Avoid large portions and limit processed sugars and refined grains.
• **Hydration**: Drink water before meals to naturally reduce calorie intake.
• **Strength Training**: Incorporate weight lifting or bodyweight exercises 3-4 times a week to maintain muscle mass while losing fat.''';
    }

    if (lower.contains('gain weight') || lower.contains('bulking') || lower.contains('build muscle')) {
      return '''To gain healthy weight and build muscle, consider the following:

• **Caloric Surplus**: Consume about 300-500 calories more than your daily maintenance limit.
• **Protein Rich Diet**: Aim for 1.6 to 2.2g of protein per kg of bodyweight (eggs, chicken, lentils, dairy).
• **Nutrient-Dense Foods**: Add avocados, nuts, peanut butter, oats, and whole grains to your meals.
• **Progressive Overload**: Perform heavy resistance exercises (squats, deadlifts, chest presses) to ensure the weight gained turns into muscle rather than fat.
• **Frequent Meals**: Eat 5-6 smaller meals per day instead of 3 large ones.''';
    }

    if (lower.contains('food') || lower.contains('eat') || lower.contains('diet') || lower.contains('meal')) {
      return '''Here are high-quality, nutrient-dense foods recommended for overall wellness:

• **Proteins**: Eggs, chicken breast, fish, tofu, Greek yogurt, lentils, and chickpeas.
• **Carbohydrates**: Oats, brown rice, sweet potatoes, quinoa, and whole wheat products.
• **Healthy Fats**: Extra virgin olive oil, almonds, walnuts, chia seeds, and avocados.
• **Vitamins & Fibers**: Leafy greens (spinach, kale), broccoli, berries, apples, and citrus fruits.
• **Hydration**: Always prioritize drinking at least 2.5 to 3 liters of pure water daily.''';
    }

    if (lower.contains('bmi') || lower.contains('improve bmi') || lower.contains('normal bmi')) {
      return '''Your Body Mass Index (BMI) is a starting point indicator. To get to a healthy range (18.5 - 24.9):

• **If Underweight (<18.5)**: Focus on structured weight gain through resistance exercise and nutrient-rich calorie surplus.
• **If Overweight or Obese (25+)**: Engage in aerobic activity (brisk walking, running, swimming) and create a mild caloric deficit.
• **Track Regularly**: Log your weight at the same time in the morning once or twice a week to monitor trends.
• **Seek Balance**: Aim for consistency rather than rapid changes to avoid rebound weight fluctuations.''';
    }

    if (lower.contains('exercise') || lower.contains('workout') || lower.contains('sport') || lower.contains('run')) {
      return '''Here is a beginner-friendly weekly fitness routine:

• **Cardio (3 days/week)**: 30 minutes of brisk walking, cycling, swimming, or running to boost heart health.
• **Strength Training (2 days/week)**: Full-body workouts focusing on squats, pushups, lunges, and core exercises.
• **Flexibility (Daily)**: 10 minutes of light stretching or yoga to maintain range of motion and reduce injury risk.
• **Rest & Recovery**: Ensure 7-8 hours of sleep for muscles to repair and regenerate effectively.''';
    }

    if (lower.contains('hello') || lower.contains('hi') || lower.contains('hey')) {
      return "Hello! How can I support your fitness goals today? Feel free to ask about weight control, healthy foods, exercise, or BMI.";
    }

    // Default response fallback
    return '''I understand you are interested in wellness! As an offline assistant, here are general health pillars you can focus on:

• **Stay Active**: Walk 8,000 to 10,000 steps daily.
• **Eat Clean**: Limit fast foods, sugary sodas, and industrial trans fats.
• **Sleep Well**: Target 7 to 9 hours of quality restful sleep.
• **Monitor Progress**: Keep tracking weight and BMI logs regularly to stay self-aware.''';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              backgroundColor: theme.colorScheme.primary.withOpacity(0.12),
              child: Icon(Icons.fitness_center, color: theme.colorScheme.primary, size: 20),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Coach Nova',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Offline Assistant',
                  style: TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Chat list
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16.0),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return _buildMessageBubble(context, message);
              },
            ),
          ),

          // Suggestions List
          if (_messages.length == 1)
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                itemCount: _suggestions.length,
                itemBuilder: (context, index) {
                  final suggestion = _suggestions[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: ActionChip(
                      label: Text(suggestion),
                      onPressed: () => _sendMessage(suggestion),
                    ),
                  );
                },
              ),
            ),

          // Input field row
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.send,
                    onSubmitted: _sendMessage,
                    decoration: InputDecoration(
                      hintText: 'Ask Nova a fitness question...',
                      filled: true,
                      fillColor: theme.cardColor,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide(
                          color: theme.dividerColor.withOpacity(0.2),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  onPressed: () => _sendMessage(_controller.text),
                  mini: true,
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(BuildContext context, Message message) {
    final theme = Theme.of(context);
    final isMe = message.isUser;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isMe
              ? theme.colorScheme.primary
              : theme.colorScheme.secondaryContainer.withOpacity(0.4),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 16),
          ),
        ),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        child: Text(
          message.text,
          style: TextStyle(
            color: isMe
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSecondaryContainer,
            fontSize: 14,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:weathersphere_pro/core/widgets/gradient_background.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});
  
  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [];
  final ScrollController _scrollController = ScrollController();
  
  @override
  void initState() {
    super.initState();
    // Add welcome message
    _messages.add({
      'role': 'assistant',
      'text': 'Hello! I\'m your weather assistant. I can help you with:\n• Weather forecasts\n• Air quality information\n• Travel recommendations\n• Clothing suggestions\n• General weather questions\n\nWhat would you like to know?',
    });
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
      _messages.add({'role': 'user', 'text': text.trim()});
    });
    _scrollToBottom();
    
    // Simulate thinking delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      
      // Simple Q&A logic
      String response = _getResponse(text);
      
      setState(() {
        _messages.add({'role': 'assistant', 'text': response});
      });
      _scrollToBottom();
    });
  }
  
  String _getResponse(String query) {
    final lowerQuery = query.toLowerCase();
    
    if (lowerQuery.contains('rain') || lowerQuery.contains('precipitation') || lowerQuery.contains('shower')) {
      return 'Based on current conditions, there\'s a chance of rain. I recommend checking the 5-day forecast for detailed precipitation information. Don\'t forget to carry an umbrella!';
    } else if (lowerQuery.contains('travel') || lowerQuery.contains('safe') || lowerQuery.contains('trip')) {
      return 'Current weather conditions are suitable for travel. No severe weather alerts at this time. You can add multiple cities to the Travel Planner to track weather for your journey.';
    } else if (lowerQuery.contains('aqi') || lowerQuery.contains('air quality') || lowerQuery.contains('pollution')) {
      return 'The current Air Quality Index is moderate. It\'s generally safe for most people. You can check the AQI screen for detailed pollutant information and health recommendations.';
    } else if (lowerQuery.contains('wear') || lowerQuery.contains('clothing') || lowerQuery.contains('outfit')) {
      return 'Based on current temperature, I recommend wearing light clothing. For specific recommendations, check the clothing recommendation feature in the app.';
    } else if (lowerQuery.contains('temperature') || lowerQuery.contains('temp') || lowerQuery.contains('hot') || lowerQuery.contains('cold')) {
      return 'You can check the current temperature and forecast on the home screen. The app shows both actual and "feels like" temperatures for better planning.';
    } else if (lowerQuery.contains('wind') || lowerQuery.contains('breeze')) {
      return 'Wind conditions are displayed on the weather details screen. You can see wind speed, direction, and gusts there.';
    } else if (lowerQuery.contains('forecast') || lowerQuery.contains('weather') || lowerQuery.contains('tomorrow')) {
      return 'You can view the 5-day forecast by tapping on any city or using the "5-Day Forecast" button on the home screen. It shows hourly and daily predictions.';
    } else if (lowerQuery.contains('hello') || lowerQuery.contains('hi') || lowerQuery.contains('hey')) {
      return 'Hello! How can I help you with weather information today?';
    } else if (lowerQuery.contains('help') || lowerQuery.contains('what can you do')) {
      return 'I can help you with:\n• Weather forecasts and conditions\n• Air quality information\n• Travel weather planning\n• Clothing recommendations\n• General weather questions\n\nJust ask me anything!';
    } else {
      return 'I\'m here to help with weather-related questions. Try asking about:\n• Rain and precipitation\n• Travel safety\n• Air quality\n• Clothing recommendations\n• Temperature and forecasts\n• Wind conditions\n\nWhat would you like to know?';
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Assistant'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: GradientBackground(
        child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isUser = message['role'] == 'user';
                
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                    ),
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!isUser) ...[
                          Icon(
                            Icons.smart_toy,
                            size: 20,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            message['text']!,
                            style: TextStyle(
                              color: isUser ? Colors.white : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.black87
                          : Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Ask about weather...',
                      hintStyle: TextStyle(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey[600]
                            : Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onSubmitted: (text) {
                      if (text.isNotEmpty) {
                        _sendMessage(text);
                        _controller.clear();
                      }
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () {
                    if (_controller.text.isNotEmpty) {
                      _sendMessage(_controller.text);
                      _controller.clear();
                    }
                  },
                ),
              ],
            ),
          ),
        ],
        ),
      ),
    );
  }
}


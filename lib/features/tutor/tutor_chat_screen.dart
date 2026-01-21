import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/constants/app_constants.dart';
import '../../shared/theme/app_theme.dart';

class TutorChatScreen extends ConsumerStatefulWidget {
  const TutorChatScreen({
    required this.problemId,
    super.key,
  });

  final String problemId;

  @override
  ConsumerState<TutorChatScreen> createState() => _TutorChatScreenState();
}

class _TutorChatScreenState extends ConsumerState<TutorChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  final List<String> _suggestedQuestions = [
    'Explain this step in more detail',
    'Why did we use this formula?',
    'What if the interest rate was different?',
    'Show me a similar problem',
    "What's the intuition behind this?",
  ];

  @override
  void initState() {
    super.initState();
    // Add initial system message
    _messages.add(
      ChatMessage(
        role: MessageRole.assistant,
        content:
            "I'm here to help you understand this problem better. Feel free to ask any follow-up questions!",
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(
        role: MessageRole.user,
        content: text,
      ));
      _isLoading = true;
    });

    _messageController.clear();
    _scrollToBottom();

    // TODO: Call actual AI API for follow-up
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _messages.add(ChatMessage(
        role: MessageRole.assistant,
        content: _generateMockResponse(text),
      ));
      _isLoading = false;
    });

    _scrollToBottom();
  }

  String _generateMockResponse(String question) {
    // Mock responses for demonstration
    final lowerQuestion = question.toLowerCase();

    if (lowerQuestion.contains('formula')) {
      return '''Great question! The formula used here is fundamental to finance.

The Time Value of Money formula states that money today is worth more than the same amount in the future due to its potential earning capacity.

Key components:
• PV = Present Value
• FV = Future Value
• r = Interest rate per period
• n = Number of periods

The relationship is: FV = PV × (1 + r)^n

This concept underlies virtually all financial calculations, from bond pricing to capital budgeting.''';
    }

    if (lowerQuestion.contains('step') || lowerQuestion.contains('detail')) {
      return '''Let me break this down further:

1. First, we identify the given information
2. Then we determine what we're solving for
3. We select the appropriate formula
4. We substitute the values carefully
5. We calculate step by step, checking units

The key insight here is that we're discounting future cash flows back to today's value using the required rate of return.''';
    }

    if (lowerQuestion.contains('different') || lowerQuestion.contains('what if')) {
      return '''That's a great "what if" question! Sensitivity analysis is crucial in finance.

If the interest rate increased:
• The present value would decrease
• The discount factor would be larger
• The bond price would fall (inverse relationship)

If the interest rate decreased:
• The present value would increase
• Less discounting of future cash flows
• The bond price would rise

This inverse relationship between interest rates and present values is one of the most important concepts in finance!''';
    }

    return '''That's an excellent question! Let me explain:

The concept here relates to the fundamental principle that investors require compensation for:
1. Time preference - people prefer money now
2. Inflation - purchasing power erodes over time
3. Risk - uncertainty about receiving future payments

Understanding these principles helps you approach any TVM problem systematically.

Would you like me to elaborate on any of these points?''';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Tutor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              _showFollowUpInfo(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isLoading) {
                  return _buildLoadingBubble();
                }
                return _buildMessageBubble(_messages[index]);
              },
            ),
          ),

          // Suggested questions
          if (_messages.length < 3)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Suggested questions:',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _suggestedQuestions.take(3).map((question) {
                      return ActionChip(
                        label: Text(
                          question,
                          style: const TextStyle(fontSize: 12),
                        ),
                        onPressed: () => _sendMessage(question),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

          // Input field
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'Ask a follow-up question...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                      textInputAction: TextInputAction.send,
                      onSubmitted: _sendMessage,
                    ),
                  ),
                  const SizedBox(width: 12),
                  FloatingActionButton(
                    onPressed: () => _sendMessage(_messageController.text),
                    mini: true,
                    child: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final isUser = message.role == MessageRole.user;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.smart_toy,
                size: 18,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isUser
                    ? AppTheme.primaryColor
                    : Colors.grey[100],
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
              ),
              child: Text(
                message.content,
                style: TextStyle(
                  color: isUser ? Colors.white : AppTheme.textPrimary,
                ),
              ),
            ),
          ),
          if (isUser) const SizedBox(width: 40),
        ],
      ),
    );
  }

  Widget _buildLoadingBubble() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.smart_toy,
              size: 18,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDot(0),
                _buildDot(1),
                _buildDot(2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 600 + (index * 200)),
      builder: (context, value, child) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.3 + (value * 0.4)),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }

  void _showFollowUpInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('AI Tutor'),
        content: const Text(
          'Ask follow-up questions to deepen your understanding of the problem.\n\n'
          'Free users: 2 follow-ups per problem\n'
          'Starter: 5 follow-ups per problem\n'
          'Pro: Unlimited follow-ups',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.role,
    required this.content,
  });

  final MessageRole role;
  final String content;
}

enum MessageRole {
  user,
  assistant,
}

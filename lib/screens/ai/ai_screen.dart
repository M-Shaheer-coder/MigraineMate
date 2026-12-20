import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/ai_service.dart';
import '../../widgets/aurora_background.dart';
import '../../widgets/glass_card.dart';

class AiScreen extends StatefulWidget {
  const AiScreen({super.key});

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final _input = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();

  final List<Map<String, String>> _messages = [];

  bool _busy = false;

  Future<void> _send() async {
    final question = _input.text.trim();

    if (question.isEmpty || _busy) return;

    setState(() {
      _messages.add({
        'role': 'user',
        'text': question,
      });

      _input.clear();
      _busy = true;
    });

    _scrollToBottom();

    try {
      final answer = await AiService().ask(question);

      if (!mounted) return;

      setState(() {
        _messages.add({
          'role': 'assistant',
          'text': answer,
        });
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _messages.add({
          'role': 'assistant',
          'text': 'Sorry, I could not get an AI response.\n\n'
              'Error: $e\n\n'
              'Please try again.',
        });
      });
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });

        _scrollToBottom();
      }
    }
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
  void dispose() {
    _input.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Wellness Companion'),
        backgroundColor: Colors.transparent,
      ),
      body: AuroraBackground(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'Educational support only — not a diagnosis or treatment plan.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFB8B8D2),
                  fontSize: 12,
                ),
              ),
            ),
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                children: [
                  if (_messages.isEmpty)
                    const GlassCard(
                      child: Text(
                        'Hi! I am your MigraineMate AI assistant. '
                        'Ask me about migraines, wellness, technology, '
                        'education, or general knowledge. How can I help?',
                      ),
                    ),
                  ..._messages.map(
                    (message) => Align(
                      alignment: message['role'] == 'user'
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        constraints: const BoxConstraints(
                          maxWidth: 330,
                        ),
                        child: GlassCard(
                          child: Text(message['text']!),
                        ),
                      ),
                    ),
                  ),
                  if (_busy)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text('MigraineMate AI is thinking...'),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: KeyboardListener(
                      focusNode: _focusNode,
                      onKeyEvent: (event) {
                        if (event is KeyDownEvent &&
                            event.logicalKey == LogicalKeyboardKey.enter &&
                            !HardwareKeyboard.instance.isShiftPressed) {
                          _send();
                        }
                      },
                      child: TextField(
                        controller: _input,
                        focusNode: null,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: InputDecoration(
                          hintText: 'Ask MigraineMate anything...',
                          filled: true,
                          suffixIcon: Icon(
                            Icons.chat_bubble_outline_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 52,
                    height: 52,
                    child: IconButton(
                      onPressed: _busy ? null : _send,
                      tooltip: 'Send message',
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFFD8BD91),
                        foregroundColor: const Color(0xFF182B37),
                        disabledBackgroundColor: const Color(0xFFD8BD91),
                        disabledForegroundColor: const Color(0xFF182B37),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(
                        Icons.send_rounded,
                        size: 23,
                      ),
                    ),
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

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/session.dart';
import '../../design/tokens.g.dart';
import '../../design/widgets/buttons.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _text = TextEditingController();
  final _messages = <Map<String, dynamic>>[];
  String? _conversationId;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _messages.add({'role': 'patient', 'text': text});
      _text.clear();
    });
    try {
      final response = await ref
          .read(authSessionProvider)
          .dio
          .post<dynamic>(
            '/v1/patient/chat/messages',
            data: {'conversationId': _conversationId, 'text': text},
          );
      final data =
          (response.data as Map<String, dynamic>)['data']
              as Map<String, dynamic>;
      final assistant = data['assistantMessage'] as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        _conversationId = data['conversationId'] as String;
        _messages.add({'role': 'assistant', 'text': assistant['text']});
      });
    } on DioException {
      if (mounted) setState(() => _error = 'Could not send. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: hero_base,
      appBar: AppBar(title: const Text('Solace support')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(gutter),
              child: Text(
                'Information and support only. No diagnosis or treatment decisions.',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: body_muted),
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: gutter),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final message = _messages[index];
                  final assistant = message['role'] == 'assistant';
                  return Align(
                    alignment: assistant
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 520),
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: assistant ? Theme.of(context).cardColor : accent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(message['text'] as String),
                    ),
                  );
                },
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: gutter),
                child: Text(_error!, style: const TextStyle(color: bot_clay)),
              ),
            Padding(
              padding: const EdgeInsets.all(gutter),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      maxLines: 3,
                      minLines: 1,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Ask about approved health information',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PrimaryPill(
                    label: _busy ? 'Sending…' : 'Send',
                    onPressed: _busy ? null : _send,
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

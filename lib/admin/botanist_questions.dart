import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BotanistQuestionsScreen extends StatefulWidget {
  const BotanistQuestionsScreen({super.key});

  @override
  State<BotanistQuestionsScreen> createState() =>
      _BotanistQuestionsScreenState();
}

class _BotanistQuestionsScreenState extends State<BotanistQuestionsScreen> {
  final supabase = Supabase.instance.client;
  Map<String, String> _userNames = {};

  @override
  void initState() {
    super.initState();
    _loadUserNames();
  }

  Future<void> _loadUserNames() async {
    try {
      final users = await supabase.from('users').select('id,name,email');
      final names = <String, String>{};
      for (final user in users) {
        final id = user['id']?.toString();
        if (id == null) continue;
        names[id] =
            user['name']?.toString() ?? user['email']?.toString() ?? 'User';
      }
      if (mounted) setState(() => _userNames = names);
    } catch (error) {
      debugPrint('Botanist question user lookup failed: $error');
    }
  }

  Future<void> _answerQuestion(Map<String, dynamic> question) async {
    final controller = TextEditingController(
      text: question['answer']?.toString() ?? '',
    );
    final answer = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Answer question'),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 3,
          maxLines: 8,
          maxLength: 2000,
          decoration: const InputDecoration(
            labelText: 'Response',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Save answer'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (answer == null || answer.isEmpty) return;

    try {
      await supabase
          .from('botanist_questions')
          .update({'answer': answer, 'status': 'answered'})
          .eq('id', question['id']);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Answer saved.')));
      }
    } catch (error) {
      debugPrint('Botanist answer save failed: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save the answer: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Botanist Questions'),
        backgroundColor: const Color(0xFF00A844),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: supabase
            .from('botanist_questions')
            .stream(primaryKey: ['id'])
            .order('created_at', ascending: false),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Could not load questions: ${snapshot.error}'),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final questions = snapshot.data ?? [];
          if (questions.isEmpty) {
            return const Center(child: Text('No questions submitted yet.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: questions.length,
            itemBuilder: (context, index) {
              final question = questions[index];
              final userId = question['user_id']?.toString();
              final answer = question['answer']?.toString();
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _userNames[userId] ?? 'User',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(question['question']?.toString() ?? ''),
                      if (answer != null && answer.isNotEmpty) ...[
                        const Divider(height: 24),
                        Text('Answer: $answer'),
                      ],
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => _answerQuestion(question),
                          icon: const Icon(Icons.reply),
                          label: Text(
                            question['status'] == 'answered'
                                ? 'Edit answer'
                                : 'Answer',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

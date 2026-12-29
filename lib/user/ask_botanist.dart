import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AskBotanistScreen extends StatefulWidget {
  const AskBotanistScreen({super.key});

  @override
  State<AskBotanistScreen> createState() => _AskBotanistScreenState();
}

class _AskBotanistScreenState extends State<AskBotanistScreen> {
  final supabase = Supabase.instance.client;
  final _questionController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  Future<void> _submitQuestion() async {
    final user = supabase.auth.currentUser;
    final question = _questionController.text.trim();
    if (user == null) {
      _showMessage('Please sign in to ask a question.');
      return;
    }
    if (question.isEmpty) {
      _showMessage('Enter your question first.');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await supabase.from('botanist_questions').insert({
        'user_id': user.id,
        'question': question,
        'status': 'pending',
      });
      _questionController.clear();
      if (mounted) _showMessage('Your question was sent to the botanist.');
    } catch (error) {
      debugPrint('Question submission failed: $error');
      if (mounted) _showMessage('Could not submit your question: $error');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('Please sign in first.')));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF00A844),
        foregroundColor: Colors.white,
        title: Text('Ask a Botanist', style: GoogleFonts.poppins()),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _questionController,
                      minLines: 3,
                      maxLines: 5,
                      maxLength: 2000,
                      decoration: const InputDecoration(
                        labelText: 'Your question',
                        hintText: 'Ask about tree care, diseases, or growth...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: _isSubmitting ? null : _submitQuestion,
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send),
                      label: const Text('Send question'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'My questions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: supabase
                  .from('botanist_questions')
                  .stream(primaryKey: ['id'])
                  .eq('user_id', user.id)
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
                  return const Center(
                    child: Text('No questions submitted yet.'),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: questions.length,
                  itemBuilder: (context, index) {
                    final item = questions[index];
                    final createdAt = DateTime.tryParse(
                      item['created_at']?.toString() ?? '',
                    );
                    final answer = item['answer']?.toString().trim();
                    final isAnswered = item['status'] == 'answered';
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    createdAt == null
                                        ? 'Question'
                                        : DateFormat.yMMMd().format(createdAt),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.labelMedium,
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    isAnswered ? 'Answered' : 'Pending',
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(item['question']?.toString() ?? ''),
                            if (answer != null && answer.isNotEmpty) ...[
                              const Divider(height: 24),
                              const Text(
                                'Botanist response',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(answer),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

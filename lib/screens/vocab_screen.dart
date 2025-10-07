import 'package:flutter/material.dart';
import '../api/api_client.dart';

class VocabScreen extends StatefulWidget {
  final Map<String, dynamic> lesson;
  const VocabScreen({required this.lesson, super.key});
  @override
  State<VocabScreen> createState() => _VocabScreenState();
}

class _VocabScreenState extends State<VocabScreen> {
  Future<List<Map<String, dynamic>>> fetchVocab() async {
    final res = await dio.get('/lessons/${widget.lesson['_id']}/vocab');
    return (res.data as List).cast<Map<String, dynamic>>();
  }

  @override
  Widget build(BuildContext c) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.lesson['title'] ?? 'Vocabulary')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: fetchVocab(),
        builder: (ctx, s) {
          if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          if (s.hasError) return Center(child: Text('Error: ${s.error}'));
          final list = s.data ?? [];
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) => ListTile(
              title: Text(list[i]['word'] ?? ''),
              subtitle: Text(list[i]['meaning'] ?? ''),
            ),
          );
        },
      ),
    );
  }
}
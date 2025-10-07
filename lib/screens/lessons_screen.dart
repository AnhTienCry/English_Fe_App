import 'package:flutter/material.dart';
import '../api/api_client.dart';

class LessonsScreen extends StatefulWidget {
  const LessonsScreen({super.key});
  @override
  State<LessonsScreen> createState() => _LessonsScreenState();
}

class _LessonsScreenState extends State<LessonsScreen> {
  Future<List<Map<String, dynamic>>> fetchLessons() async {
    final res = await dio.get('/lessons');
    return (res.data as List).cast<Map<String, dynamic>>();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Danh sách bài học')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: fetchLessons(),
        builder: (ctx, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final lessons = snapshot.data ?? [];
          // Nhóm bài học theo level
          final levels = <String, List<Map<String, dynamic>>>{};
          for (var lesson in lessons) {
            final level = lesson['level'] ?? 'Unknown';
            levels.putIfAbsent(level, () => []).add(lesson);
          }
          return ListView(
            children: levels.entries.map((entry) {
              return ExpansionTile(
                title: Text('Level: ${entry.key}'),
                children: entry.value.map((lesson) => ListTile(
                  title: Text(lesson['title'] ?? ''),
                  subtitle: Text(lesson['description'] ?? ''),
                  onTap: () {
                    // Chuyển sang màn vocab hoặc chi tiết bài học
                  },
                )).toList(),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../models/story.dart';
import 'new_story_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final List<Story> _stories = [];

  void _openNewStoryScreen() async {
    final newStory = await Navigator.push<Story>(
      context,
      MaterialPageRoute(
        builder: (context) => const NewStoryScreen(),
        fullscreenDialog: true,
      ),
    );

    if (newStory != null) {
      setState(() {
        _stories.insert(0, newStory); // Newest first [cite: 137]
      });
    }
  }

  void _shareStory(Story story) {
    final String shareText = '${story.topic ?? ''}\n${story.content}'.trim();
    if (story.image != null) {
      Share.shareXFiles([XFile(story.image!.path)], text: shareText);
    } else {
      Share.share(shareText);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Diary'),
        centerTitle: true,
      ),
      body: _stories.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.book, size: 100, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'There are no stories',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ],
        ),
      )
          : ListView.builder(
        itemCount: _stories.length,
        itemBuilder: (context, index) {
          final story = _stories[index];
          return Container(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      child: Icon(Icons.person),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Jetsada Wijit', // Student name [cite: 30]
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          timeago.format(story.timestamp),
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (story.topic != null && story.topic!.isNotEmpty)
                  Text(
                    story.topic!,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                const SizedBox(height: 4),
                Text(story.content),
                const SizedBox(height: 12),
                if (story.image != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(story.image!),
                  ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.favorite_border),
                      onPressed: () {}, // No function required [cite: 35]
                    ),
                    IconButton(
                      icon: const Icon(Icons.chat_bubble_outline),
                      onPressed: () {}, // No function required [cite: 35]
                    ),
                    IconButton(
                      icon: const Icon(Icons.share),
                      onPressed: () => _shareStory(story),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openNewStoryScreen,
        child: const Icon(Icons.add),
      ),
    );
  }
}

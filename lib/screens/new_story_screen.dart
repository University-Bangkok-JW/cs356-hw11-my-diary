import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/story.dart';

class NewStoryScreen extends StatefulWidget {
  const NewStoryScreen({super.key});

  @override
  State<NewStoryScreen> createState() => _NewStoryScreenState();
}

class _NewStoryScreenState extends State<NewStoryScreen> {
  final TextEditingController _topicController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  bool _isSaveEnabled = false;

  @override
  void initState() {
    super.initState();
    _contentController.addListener(() {
      setState(() {
        _isSaveEnabled = _contentController.text.trim().isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _topicController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  void _saveStory() {
    if (_contentController.text.trim().isEmpty) return;

    final story = Story(
      topic: _topicController.text.trim(),
      content: _contentController.text.trim(),
      image: _selectedImage,
      timestamp: DateTime.now(),
    );

    Navigator.pop(context, story);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Story'),
        centerTitle: true,
        automaticallyImplyLeading: false, // Prevents the default back button on the left
        actions: [
          IconButton(
            icon: const Icon(Icons.close), // X moved to the right
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8), // Padding for the right edge
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _topicController,
              decoration: const InputDecoration(
                hintText: 'Add a topic',
                border: InputBorder.none,
              ),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Expanded(
              child: TextField(
                controller: _contentController,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(
                  hintText: "What's new?",
                  border: InputBorder.none,
                ),
              ),
            ),
            if (_selectedImage != null)
              Stack(
                alignment: Alignment.topRight,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 16),
                    constraints: const BoxConstraints(maxHeight: 250),
                    child: Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_selectedImage!),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 24,
                    right: 8,
                    child: CircleAvatar(
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.white),
                        onPressed: () {
                          setState(() {
                            _selectedImage = null;
                          });
                        },
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
      // Placed the buttons above the keyboard matching the UI design
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: 16.0,
            right: 16.0,
            // Adds padding if keyboard is open to keep it visible
            bottom: MediaQuery.of(context).viewInsets.bottom > 0 ? 8.0 : 16.0,
            top: 8.0,
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.camera_alt_outlined),
                onPressed: () => _pickImage(ImageSource.camera),
              ),
              IconButton(
                icon: const Icon(Icons.photo_library_outlined),
                onPressed: () => _pickImage(ImageSource.gallery),
              ),
              const Spacer(),
              // Save button moved to the bottom right
              FilledButton(
                onPressed: _isSaveEnabled ? _saveStory : null,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.blue.withOpacity(0.1),
                  foregroundColor: Colors.blue,
                  disabledBackgroundColor: Colors.grey.shade100,
                  disabledForegroundColor: Colors.grey,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

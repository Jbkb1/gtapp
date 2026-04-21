import 'package:flutter/material.dart';
import 'dart:io';

class FinishPostPage extends StatefulWidget {
  final File? mediaFile; // The image or video file selected
  final bool isVideo;    // Flag to indicate if the file is a video

  const FinishPostPage({super.key, required this.mediaFile, required this.isVideo});

  @override
  _FinishPostPageState createState() => _FinishPostPageState();
}

class _FinishPostPageState extends State<FinishPostPage> {
  final TextEditingController _captionController = TextEditingController();
  bool _postToGroup = false; // Checkbox state for posting to a group
  bool _postToProfile = true; // Checkbox state for posting to profile

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Finish Post'),
        backgroundColor: Colors.black,
        actions: [
          // Post Button
          TextButton(
            onPressed: _finishPost,
            child: Text(
              'Post',
              style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Preview Section
            widget.mediaFile != null
                ? Expanded(
                    child: Center(
                      child: widget.isVideo
                          ? Icon(
                              Icons.video_library,
                              size: 100,
                              color: Colors.grey,
                            ) // Replace with a video player for full functionality
                          : Image.file(widget.mediaFile!),
                    ),
                  )
                : Expanded(
                    child: Center(
                      child: Text(
                        'No media selected',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    ),
                  ),
            SizedBox(height: 16),
            // Caption Input
            TextField(
              controller: _captionController,
              maxLines: 3,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Write a caption...',
              ),
            ),
            SizedBox(height: 16),
            // Posting Options
            Text(
              'Post to:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                Checkbox(
                  value: _postToProfile,
                  onChanged: (value) {
                    setState(() {
                      _postToProfile = value ?? false;
                    });
                  },
                ),
                Text('Main Profile'),
              ],
            ),
            Row(
              children: [
                Checkbox(
                  value: _postToGroup,
                  onChanged: (value) {
                    setState(() {
                      _postToGroup = value ?? false;
                    });
                  },
                ),
                Text('Specific Group'),
              ],
            ),
            // If posting to a group, show group selection
            _postToGroup
                ? Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: DropdownButtonFormField<String>(
                      hint: Text('Select a group'),
                      items: [
                        DropdownMenuItem(value: 'Fitness Group', child: Text('Fitness Group')),
                        DropdownMenuItem(value: 'Tech Group', child: Text('Tech Group')),
                        DropdownMenuItem(value: 'Cooking Group', child: Text('Cooking Group')),
                      ],
                      onChanged: (value) {
                        // Handle group selection
                      },
                    ),
                  )
                : SizedBox(),
          ],
        ),
      ),
    );
  }

  // Handle post submission
  void _finishPost() {
    final caption = _captionController.text.trim();

    if (!_postToProfile && !_postToGroup) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select where to post.')),
      );
      return;
    }

    // Example of handling post logic
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Post created with caption: "$caption"')),
    );

    // Navigate back or to the feed page
    Navigator.pop(context);
  }
}

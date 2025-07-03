import 'package:flutter/material.dart';
import 'package:video_trimmer/video_trimmer.dart';

/*
 class VideoTrimmerScreen extends StatefulWidget {
  final Trimmer trimmer;

  VideoTrimmerScreen({required this.trimmer});

  @override
  _VideoTrimmerScreenState createState() => _VideoTrimmerScreenState();
}

class _VideoTrimmerScreenState extends State<VideoTrimmerScreen> {
  double _startValue = 0.0;
  double _endValue = 0.0;
  bool _isPlaying = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Trim Video'),
        backgroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Expanded(
            child: VideoViewer(trimmer: widget.trimmer),
          ),
          Container(
            padding: const EdgeInsets.all(8.0),
            child: TrimViewer(
              trimmer: widget.trimmer,
              viewerHeight: 50.0,
              viewerWidth: MediaQuery.of(context).size.width,
              onChangeStart: (value) {
                setState(() {
                  _startValue = value;
                });
              },
              onChangeEnd: (value) {
                setState(() {
                  _endValue = value;
                });
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () async {
                  if (_isPlaying) {
                    await widget.trimmer.pauseVideoPlayback();
                  } else {
                    await widget.trimmer.startVideoPlayback(
                      from: _startValue,
                      to: _endValue,
                    );
                  }
                  setState(() {
                    _isPlaying = !_isPlaying;
                  });
                },
                child: Text(_isPlaying ? 'Pause' : 'Play'),
              ),
              ElevatedButton(
                onPressed: () async {
                  await widget.trimmer.saveTrimmedVideo(
                    startValue: _startValue,
                    endValue: _endValue,
                    onSave: (outputPath) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Video saved to $outputPath')),
                      );
                    },
                  );
                },
                child: Text('Save'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
  */

import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Art Therapy',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const ArtTherapyPage(),
    );
  }
}

class ArtTherapyPage extends StatelessWidget {
  const ArtTherapyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.palette, size: 120, color: Colors.blue),
            const SizedBox(height: 20),
            const Text(
              'Art Therapy',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.lightBlueAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const StartDrawingPage()),
                );
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                child: Text(
                  'Start Drawing',
                  style: TextStyle(fontSize: 18, color: Colors.black),
                ),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.lightBlueAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SavedWorksPage()),
                );
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                child: Text(
                  'Saved Works',
                  style: TextStyle(fontSize: 18, color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Drawing {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;

  Drawing({
    required this.points,
    required this.color,
    required this.strokeWidth,
  });
}

class DrawingPainter extends CustomPainter {
  final List<Drawing> drawings;

  DrawingPainter({required this.drawings});

  @override
  void paint(Canvas canvas, Size size) {
    for (var drawing in drawings) {
      final paint = Paint()
        ..color = drawing.color
        ..strokeWidth = drawing.strokeWidth
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      for (int i = 0; i < drawing.points.length - 1; i++) {
        if (drawing.points[i] != null && drawing.points[i + 1] != null) {
          canvas.drawLine(drawing.points[i], drawing.points[i + 1], paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class StartDrawingPage extends StatefulWidget {
  const StartDrawingPage({super.key});

  @override
  _StartDrawingPageState createState() => _StartDrawingPageState();
}

class _StartDrawingPageState extends State<StartDrawingPage> {
  List<Offset> points = [];
  List<Drawing> drawings = [];
  Color selectedColor = Colors.black;
  double strokeWidth = 4.0;
  final GlobalKey _globalKey = GlobalKey();

  void _startDrawing(DragStartDetails details) {
    setState(() {
      points.add(details.localPosition);
    });
  }

  void _whileDrawing(DragUpdateDetails details) {
    setState(() {
      points.add(details.localPosition);
    });
  }

  void _endDrawing() {
    setState(() {
      drawings.add(Drawing(
        points: List.from(points),
        color: selectedColor,
        strokeWidth: strokeWidth,
      ));
      points.clear();
    });
  }

  void _undoLastDrawing() {
    if (drawings.isNotEmpty) {
      setState(() {
        drawings.removeLast();
      });
    }
  }

  Future<void> _saveDrawing() async {
    final boundary = _globalKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;

    final image = await boundary.toImage();
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final Uint8List pngBytes = byteData!.buffer.asUint8List();

    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/drawing_${DateTime.now().millisecondsSinceEpoch}.png');
    await file.writeAsBytes(pngBytes);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Drawing saved successfully!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Start Drawing'),
      ),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              onPanStart: _startDrawing,
              onPanUpdate: _whileDrawing,
              onPanEnd: (details) => _endDrawing(),
              child: RepaintBoundary(
                key: _globalKey,
                child: CustomPaint(
                  size: Size.infinite,
                  painter: DrawingPainter(drawings: drawings),
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                icon: const Icon(Icons.brush, size: 30),
                onPressed: () {
                  setState(() {
                    selectedColor = Colors.black;
                  });
                },
              ),
              IconButton(
                icon: const Icon(Icons.undo, size: 30),
                onPressed: _undoLastDrawing,
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _saveDrawing,
        child: const Icon(Icons.save),
      ),
    );
  }
}

class SavedWorksPage extends StatelessWidget {
  const SavedWorksPage({super.key});

  Future<List<File>> _getSavedDrawings() async {
    final directory = await getApplicationDocumentsDirectory();
    final files = directory.listSync()
        .where((file) => file is File && file.path.endsWith('.png'))
        .cast<File>()
        .toList();
    return files;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Works')),
      body: FutureBuilder<List<File>>(
        future: _getSavedDrawings(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No saved works available'));
          }
          return GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: Image.file(snapshot.data![index]),
              );
            },
          );
        },
      ),
    );
  }
}
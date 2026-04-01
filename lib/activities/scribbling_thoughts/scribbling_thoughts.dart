import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ScribbNotes',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: ScribblingThoughtsPage(),
    );
  }
}

class ScribblingThoughtsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true, // Extend the background behind the AppBar
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);// Add navigation logic if needed
          },
        ),
        backgroundColor: Colors.transparent, // Make AppBar transparent
        elevation: 0, // Remove shadow
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.purple, Colors.blue],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/scribbling_thoughts/notes.jpg',
                width: 150,
                height: 150,
              ),
              SizedBox(height: 20),
              Text(
                '"Scribble your thoughts, unleash your creativity!"',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 40),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ScribblePage()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                  textStyle: TextStyle(fontSize: 20),
                ),
                child: Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ScribblePage extends StatefulWidget {
  @override
  _ScribblePageState createState() => _ScribblePageState();
}

class _ScribblePageState extends State<ScribblePage> {
  List<Offset> points = [];
  List<Drawing> drawings = [];
  Color selectedColor = Colors.black;
  double strokeWidth = 4.0;
  bool isErasing = false;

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
        color: isErasing ? Colors.white : selectedColor,
        strokeWidth: isErasing ? strokeWidth * 2 : strokeWidth,
      ));
      points.clear();
    });
  }

  void _clearCanvas() {
    setState(() {
      drawings.clear();
    });
  }

  void _saveDrawing() async {
    final boundary = _globalKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;

    final image = await boundary.toImage();
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final Uint8List pngBytes = byteData!.buffer.asUint8List();

    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/drawing_${DateTime.now().millisecondsSinceEpoch}.png');
    await file.writeAsBytes(pngBytes);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Drawing saved to history!')),
    );
  }

  final GlobalKey _globalKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Scribble Board'),
        actions: [
          IconButton(
            icon: Icon(Icons.undo),
            onPressed: _clearCanvas,
          ),
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _saveDrawing,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: RepaintBoundary(
              key: _globalKey,
              child: GestureDetector(
                onPanStart: _startDrawing,
                onPanUpdate: _whileDrawing,
                onPanEnd: (details) => _endDrawing(),
                child: CustomPaint(
                  size: Size.infinite,
                  painter: DrawingPainter(drawings: drawings),
                ),
              ),
            ),
          ),
          Container(
            color: Colors.grey[200],
            padding: EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildColorButton(Colors.black),
                _buildColorButton(Colors.red),
                _buildColorButton(Colors.green),
                _buildColorButton(Colors.blue),
                IconButton(
                  icon: Icon(Icons.auto_delete),
                  onPressed: () {
                    setState(() {
                      isErasing = !isErasing;
                    });
                  },
                  color: isErasing ? Colors.red : Colors.grey,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => HistoryPage()),
                );
              },
              child: Text('History'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorButton(Color color) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedColor = color;
        });
      },
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selectedColor == color ? Colors.black : Colors.transparent,
            width: 2,
          ),
        ),
      ),
    );
  }
}

class Drawing {
  List<Offset> points;
  Color color;
  double strokeWidth;

  Drawing({required this.points, required this.color, required this.strokeWidth});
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
        ..strokeCap = StrokeCap.round;

      for (int i = 0; i < drawing.points.length - 1; i++) {
        canvas.drawLine(drawing.points[i], drawing.points[i + 1], paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class HistoryPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('History'),
      ),
      body: FutureBuilder<List<File>>(
        future: _getSavedDrawings(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error loading history'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No history available'));
          } else {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Image.file(snapshot.data![index]),
                  trailing: IconButton(
                    icon: Icon(Icons.delete),
                    onPressed: () async {
                      await snapshot.data![index].delete();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Drawing deleted')),
                      );
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => HistoryPage()),
                      );
                    },
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }

  Future<List<File>> _getSavedDrawings() async {
    final directory = await getApplicationDocumentsDirectory();
    final files = directory.listSync().whereType<File>().toList();
    return files.where((file) => file.path.endsWith('.png')).toList();
  }
}
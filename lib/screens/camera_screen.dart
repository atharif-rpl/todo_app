import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter_todo_firebase_project/auth/login_screen.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class CameraScreen extends StatefulWidget {
  final CameraDescription camera;
  const CameraScreen({super.key, required this.camera});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  late CameraController controller;
  late Future<void> _initializeCamera;
  XFile? imageFile;
  String message = '';

  @override
  void initState() {
    super.initState();
    controller = CameraController(widget.camera, ResolutionPreset.medium);
    _initializeCamera = controller.initialize();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> takePicture() async {
    try {
      await _initializeCamera;
      final image = await controller.takePicture();

      final face = await detectFace(File(image.path));

      if (face.isNotEmpty) {
        setState(() {
          message = 'Face detected: ${face.length}';
        });
      } else {
        setState(() {
          message = 'No face detected';
        });
      }

      setState(() {
        imageFile = image;
        message = 'Picture taken successfully!';
      });
    } catch (e) {
      setState(() {
        message = 'Error taking picture: $e';
      });
    }
  }

  Future<List<Face>> detectFace(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final option = FaceDetectorOptions(
      performanceMode: FaceDetectorMode.accurate,
      enableContours: true,
      enableLandmarks: true,
      enableClassification: true,
    );
    final facedetector = FaceDetector(options: option);

    final faces = await facedetector.processImage(inputImage);
    await facedetector.close();
    return faces;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Camera Screen')),
      body: Center(
        child: Column(
          children: [
            Text(message),
            FutureBuilder(
              future: _initializeCamera,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  if (imageFile != null) {
                    return Image.file(File(imageFile!.path));
                  } else {
                    return AspectRatio(
                      aspectRatio: controller.value.aspectRatio,
                      child: CameraPreview(controller),
                    );
                  }
                } else if (snapshot.hasError) {
                  return Text('Error initializing camera: ${snapshot.error}');
                } else {
                  return const CircularProgressIndicator();
                }
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                takePicture();
              },
              onLongPress: () {
                setState(() {
                  imageFile = null;
                });
              },
              child: Icon(Icons.camera),
            ),
            const SizedBox(height: 10),
            Text(message),
          ],
        ),
      ),
      floatingActionButton: imageFile != null
          ? FloatingActionButton(
             onPressed: () {
               Navigator.push(context, MaterialPageRoute(
                builder: (context) => LoginScreen(),));
             },
             child: Icon(Icons.login),
            )
          : 
          Text("ABSEN MAJAH DULU")
    );
  }
}

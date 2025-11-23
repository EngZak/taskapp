import 'dart:io';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/note.dart';
import '../../viewmodels/notes/notes_vm.dart';

class NotesScreen extends StatefulWidget {
  NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  TextEditingController txtcontroller = TextEditingController();
  String? imagePath;


  final List<Color> bubbleColors = [
    Colors.blue.shade200,
    Colors.green.shade200,
    Colors.orange.shade200,
    Colors.purple.shade200,
    Colors.red.shade200,
    Colors.yellow.shade200,
    Colors.brown.shade200,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Chat")),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: context.read<NotesVm>().loadAllNotes(),
              builder: (ctx, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(child: Text("Error: ${snap.error}"));
                }
                if (!snap.hasData || snap.data!.docs.isEmpty) {
                  return const Center(child: Text("No notes yet"));
                }
                List<QueryDocumentSnapshot<Map<String, dynamic>>> notes = snap.data!.docs;

                return ListView.builder(
                  reverse: false,
                  itemCount: notes.length,
                  padding:  EdgeInsets.all(12),
                  itemBuilder: (ctx, index) {
                    Map<String, dynamic> note = notes[index].data();
                    String img = (note["image"] as String?) ?? "";
                    DateTime createdAt = note["createdAt"] != null
                        ? (note["createdAt"] as Timestamp).toDate()
                        : DateTime.now();

                    Color color = bubbleColors[index % bubbleColors.length];

                    return Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        margin:  EdgeInsets.symmetric(vertical: 6),
                        padding:  EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              note["note"] ?? "",
                              style:  TextStyle(fontSize: 16),
                            ),
                            if (img.isNotEmpty)
                              Padding(
                                padding:  EdgeInsets.only(top: 8),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(img,
                                      height: 180, fit: BoxFit.cover),
                                ),
                              ),
                             SizedBox(height: 4),
                            Text(
                              DateFormat('dd MMM yyyy • hh:mm a')
                                  .format(createdAt),
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey.shade700),
                            )
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),


          if (imagePath != null)
            Padding(
              padding:  EdgeInsets.symmetric(horizontal: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(File(imagePath!),
                    height: 140, fit: BoxFit.cover),
              ),
            ),


          Padding(
            padding:  EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: txtcontroller,
                    decoration:
                     InputDecoration(hintText: "Write a Note message..."),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.camera_alt),
                  onPressed: () async {
                    ImagePicker picker = ImagePicker();
                    XFile? image =
                    await picker.pickImage(source: ImageSource.camera);
                    if (image != null) {
                      setState(() => imagePath = image.path);
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.photo),
                  onPressed: () async {
                    ImagePicker picker = ImagePicker();
                    XFile? image =
                    await picker.pickImage(source: ImageSource.gallery);
                    if (image != null) {
                      setState(() => imagePath = image.path);
                    }
                  },
                ),
                FloatingActionButton.small(
                  onPressed: () async {
                    if (txtcontroller.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                         SnackBar(
                            content: Text("Note text is required")),
                      );
                      return;
                    }
                    Note n = Note(
                      id: null,
                      note: txtcontroller.text.trim(),
                    );
                    bool success =
                    await context.read<NotesVm>().addNewNote(
                      n,
                      image: imagePath != null
                          ? File(imagePath!)
                          : null,
                    );
                    if (success) {
                      txtcontroller.clear();
                      setState(() => imagePath = null);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                         SnackBar(content: Text("Failed to save")),
                      );
                    }
                  },
                  child:  Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

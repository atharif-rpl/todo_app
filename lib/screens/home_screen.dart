import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final user = FirebaseAuth.instance.currentUser;
  TextEditingController todoController = TextEditingController();
  TextEditingController editController = TextEditingController();
  String massage = "";
  String search = "";
  Future<void> addTodo() async {
    try {
      await FirebaseFirestore.instance.collection("todo").add({
        "title": todoController.text,
        "time": FieldValue.serverTimestamp(),
        "check": false,
      });
      setState(() {
        massage = "Berhasil Menambahkan Data ${todoController.text}";
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(massage)));
      todoController.clear();
    } catch (e) {
      setState(() {
        massage = "error $e ";
      });
    }
  }

  Future<void> editTodo(id) async {
    try {
      await FirebaseFirestore.instance.collection('todo').doc(id).update({
        'title': editController.text,
      });
      setState(() {
        massage = "Berhasil Mengedit Data ${editController.text}";
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(massage)));
    } catch (e) {
      setState(() {
        massage = "Berhasil Mengedit Data ${editController.text}";
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(massage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("TODO APP"),
        actions: [
          IconButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    //buat pop up
                    title: Text("Log Out"),
                    content: Text("Apakah anda yakin ingin logout?"),
                    actions: [
                      //tombol di pop up
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context); //nutup pop up
                        },
                        child: Text("No"),
                      ),

                      TextButton(
                        onPressed: () async {
                          await FirebaseAuth.instance.signOut();
                          Navigator.pop(context);
                        },
                        child: Text("Yes"),
                      ),
                    ],
                  );
                },
              );
            },
            icon: Icon(Icons.exit_to_app),
          ),
        ],
      ),
      body: Center(
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: "Search Todo",
                labelText: "Search",
                border: OutlineInputBorder(

                )
              ),
              onChanged: (value) {
                setState(() {
                  search = value.toLowerCase();
                });
              },
            ),
            Text(
              "selamat datang ${user!.displayName ?? 'user'}",
              style: TextStyle(
                fontSize: 20,
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
            Expanded(
              child: StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection('todo')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text(snapshot.error.toString()));
                  }
                  final data = snapshot.data!.docs;
                  final searchData = data.where((element) {
                   final keyword = element['title'].toString().toLowerCase();
                   return keyword.contains(search);
                  }).toList();
                  if(searchData.isEmpty){
                   return Center(child: Text("Todo tidak ditemukan $search"),);
                  }
                  return ListView.builder(
                    itemCount: data.length,
                    itemBuilder: (context, Index) {
                      final todo = searchData[Index];
                      return Card(
                        child: ListTile(
                          leading: Checkbox(
                            value: todo['check'],
                            onChanged: (value) async {
                              await FirebaseFirestore.instance
                                  .collection('todo')
                                  .doc(todo.id)
                                  .update({'check': value});
                            },
                          ),

                          title: Text(todo['title'], style: TextStyle(
                            decoration: todo['check'] ? TextDecoration.lineThrough : TextDecoration.none
                          ),),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () {
                                  editController.text = todo['title'];
                                  showDialog(
                                    context: context,
                                    builder: (context) {
                                      return AlertDialog(
                                        title: Text("Edit Todo"),
                                        content: Text("Masukkan todo baru"),

                                        actions: [
                                          TextField(
                                            controller: editController,
                                            decoration: InputDecoration(
                                              labelText: 'edit',
                                              hintText: "Masukkan todo baru",
                                              border: OutlineInputBorder(),
                                            ),
                                          ),
                                          SizedBox(
                                            width: double.infinity,
                                            child: ElevatedButton(
                                              onPressed: () {
                                                editTodo(todo.id);
                                                Navigator.pop(context);
                                              },
                                              child: Text("submit"),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                                icon: Icon(Icons.edit, color: Colors.blue),
                              ),
                              IconButton(
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) {
                                      return AlertDialog(
                                        title: Text("Hapus Todo"),
                                        content: Text(
                                          "Apakah anda yakin ingin menghapus todo ini?",
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },
                                            child: Text("No"),
                                          ),
                                          TextButton(
                                            onPressed: () async {
                                              await FirebaseFirestore.instance
                                                  .collection('todo')
                                                  .doc(todo.id)
                                                  .delete();
                                              Navigator.pop(context);
                                            },
                                            child: Text("Yes"),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                                icon: Icon(Icons.delete, color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsetsGeometry.all(10),
        child: TextField(
          controller: todoController,
          decoration: InputDecoration(
            suffixIcon: IconButton(
              onPressed: () {
                addTodo();
              },
              icon: Icon(Icons.send),
            ),
            border: OutlineInputBorder(),
          ),
        ),
      ),
    );
  }
}

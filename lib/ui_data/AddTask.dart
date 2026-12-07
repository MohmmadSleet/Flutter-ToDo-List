import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'HomePage.dart';

class AddTask extends StatefulWidget {

  @override
  State<AddTask> createState() {
    return _AddTaskState();
  }
}

class _AddTaskState extends State<AddTask> {

  TextEditingController txtTitle = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: Text("Add Task"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: Padding(
        padding: EdgeInsets.all(20),
        child: ListView(
          children: [

            SizedBox(height: 30),

            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.indigo,
              child: Icon(
                Icons.add_task,
                size: 60,
                color: Colors.white,
              ),
            ),

            SizedBox(height: 20),

            Text(
              "Create New Task",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),

            SizedBox(height: 5),

            Text(
              "Enter your task details",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),

            SizedBox(height: 30),

            TextField(
              controller: txtTitle,
              decoration: InputDecoration(
                labelText: "Task Title",
                prefixIcon: Icon(
                  Icons.task,
                  color: Colors.indigo,
                ),
                border: OutlineInputBorder(),
              ),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: addTask,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                padding: EdgeInsets.all(15),
              ),
              child: Text(
                "Save Task",
                style: TextStyle(fontSize: 16),
              ),
            ),

            SizedBox(height: 10),

            TextButton(
              child: Text(
                "Cancel",
                style: TextStyle(
                  color: Colors.indigo,
                  fontSize: 16,
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
              },
            ),

          ],
        ),
      ),
    );
  }


  Future<void> addTask() async {

    if (txtTitle.text.trim().isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Enter task title")),
      );

      return;
    }

    var cpro = Provider.of<TaskController>(
      context, listen: false,
    );

    String? error = await cpro.addTask(txtTitle.text.trim());

    if (!mounted) return;

    if (error == null) {

      Navigator.pop(context);

    } else {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );

    }
  }


  @override
  void dispose() {
    txtTitle.dispose();
    super.dispose();
  }

}
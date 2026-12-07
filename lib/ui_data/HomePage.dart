import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../Models/User.dart';
import '../Models/Task.dart';
import 'Login.dart';
import 'AddTask.dart';
import 'EditTask.dart';
import 'ProfilePage.dart';

class HomePage extends StatelessWidget {

  final User user;
  HomePage(this.user);

  @override
  Widget build(BuildContext context) {

    var cpro = Provider.of<TaskController>(context);

    return Scaffold(

      appBar: AppBar(
        title: Text("My Tasks"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      // Drawer
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [

            UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                color: Colors.indigo,
              ),

              accountName: Text(user.username),
              accountEmail: Text(user.email),

              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person,
                  size: 45,
                  color: Colors.indigo,
                ),
              ),
            ),

            ListTile(
              leading: Icon(
                Icons.list,
                color: Colors.indigo,
              ),
              title: Text("My Tasks"),
              onTap: () {
                Navigator.pop(context);
              },
            ),

            Divider(),

            ExpansionTile(
              leading: Icon(
                Icons.settings,
                color: Colors.indigo,
              ),
              title: Text("Account"),
              children: [

                ListTile(
                  leading: Icon(
                    Icons.person,
                    color: Colors.indigo,
                  ),
                  title: Text("My Profile"),
                  onTap: () {

                    Navigator.pop(context);

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProfilePage(
                          user,
                              () {
                            logout(context);
                          },
                        ),
                      ),
                    );
                  },
                ),

                ListTile(
                  leading: Icon(
                    Icons.logout,
                    color: Colors.red,
                  ),
                  title: Text(
                    "Logout",
                    style: TextStyle(
                      color: Colors.red,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    logout(context);
                  },
                ),

              ],
            ),

          ],
        ),
      ),

      // Body
      body: Padding(
        padding: EdgeInsets.all(10),
        child: Column(
          children: [

            Container(
              width: double.infinity,
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.indigo.shade50,
                borderRadius: BorderRadius.circular(10),
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    "My Tasks",
                    style: TextStyle(
                      color: Colors.indigo,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 5),

                  Text(
                    "Total Tasks: ${cpro.tasks.length}",
                    style: TextStyle(
                      color: Colors.indigo,
                      fontSize: 16,
                    ),
                  ),

                ],
              ),
            ),

            SizedBox(height: 10),

            // Expanded
            Expanded(
              child: ListView.builder(

                itemCount: cpro.tasks.length,

                itemBuilder: (context, index) {

                  Task task = cpro.tasks[index];

                  return Card(
                    color: Colors.white,
                    child: ListTile(

                      title: Text(
                        task.title,
                        style: TextStyle(
                          decoration: task.completed
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,

                          color: task.completed
                              ? Colors.grey
                              : Colors.black,
                        ),
                      ),

                      leading: Checkbox(
                        activeColor: Colors.indigo,
                        value: task.completed,

                        onChanged: (value) async {

                          String? error = await cpro.updateStatus(
                            task.id,
                            value == true,
                          );

                          if (context.mounted && error != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(error)),
                            );
                          }

                        },
                      ),

                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          IconButton(
                            icon: Icon(
                              Icons.edit,
                              color: Colors.indigo,
                            ),

                            onPressed: () {

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => EditTask(task),
                                ),
                              );

                            },
                          ),

                          IconButton(
                            icon: Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),

                            onPressed: () async {

                              String? error =
                              await cpro.deleteTask(task.id);

                              if (context.mounted && error != null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(error)),
                                );
                              }

                            },
                          ),

                        ],
                      ),

                    ),
                  );
                },
              ),
            ),

          ],
        ),
      ),

      // Add Task Button
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        child: Icon(Icons.add),

        onPressed: () {

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddTask(),
            ),
          );

        },
      ),

    );
  }


  Future<void> logout(BuildContext context) async {

    var cpro = Provider.of<TaskController>(
      context, listen: false,
    );

    bool success = await cpro.logout();

    if (!context.mounted) return;

    if (success) {

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => Login(),
        ),
            (route) => false,
      );

    } else {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Logout failed")),
      );

    }
  }
}


// TaskController
class TaskController extends ChangeNotifier {

  List<Task> tasks = [];
  String token = "";


  Future<void> getTasks() async {

    String currentToken = token;

    var response = await http.get(
      Uri.parse('http://10.0.2.2/todo/getTasks.php'),
      headers: {'X-Session-Token': currentToken},
    );

    var data = jsonDecode(utf8.decode(response.bodyBytes));

    if (response.statusCode == 200 &&
        data['success'] == true &&
        token == currentToken) {

      tasks.clear();

      for (var item in data['tasks']) {

        tasks.add(Task(
          item['id'],
          item['title'],
          item['completed'] == true,
        ));

      }

      notifyListeners();

    } else {

      throw Exception("Unable to load tasks");

    }
  }


  Future<String?> addTask(String title) async {

    try {

      var response = await http.post(
        Uri.parse('http://10.0.2.2/todo/addTask.php'),
        headers: {'X-Session-Token': token},
        body: {'title': title},
      );

      var data = jsonDecode(utf8.decode(response.bodyBytes));

      if (data['success'] == true) {

        await getTasks();
        return null;

      }

      return "Add failed";

    } catch (e) {

      return "Cannot confirm operation";

    }
  }


  Future<String?> editTask(int id, String title) async {

    try {

      var response = await http.post(
        Uri.parse('http://10.0.2.2/todo/editTask.php'),
        headers: {'X-Session-Token': token},
        body: {
          'id': id.toString(),
          'title': title,
        },
      );

      var data = jsonDecode(utf8.decode(response.bodyBytes));

      if (data['success'] == true) {

        await getTasks();
        return null;

      }

      return "Edit failed";

    } catch (e) {

      return "Cannot confirm operation";

    }
  }


  Future<String?> deleteTask(int id) async {

    try {

      var response = await http.post(
        Uri.parse('http://10.0.2.2/todo/deleteTask.php'),
        headers: {'X-Session-Token': token},
        body: {'id': id.toString()},
      );

      var data = jsonDecode(utf8.decode(response.bodyBytes));

      if (data['success'] == true) {

        await getTasks();
        return null;

      }

      return "Delete failed";

    } catch (e) {

      return "Cannot confirm operation";

    }
  }


  Future<String?> updateStatus(int id, bool completed) async {

    try {

      var response = await http.post(
        Uri.parse('http://10.0.2.2/todo/updateStatus.php'),
        headers: {'X-Session-Token': token},
        body: {
          'id': id.toString(),
          'completed': completed ? '1' : '0',
        },
      );

      var data = jsonDecode(utf8.decode(response.bodyBytes));

      if (data['success'] == true) {

        await getTasks();
        return null;

      }

      return "Update failed";

    } catch (e) {

      return "Cannot confirm operation";

    }
  }


  Future<bool> logout() async {

    try {

      var response = await http.post(
        Uri.parse('http://10.0.2.2/todo/logout.php'),
        headers: {'X-Session-Token': token},
      );

      if (response.statusCode == 401 ||
          (response.statusCode == 200 &&
              jsonDecode(utf8.decode(response.bodyBytes))
              ['success'] == true)) {

        tasks.clear();
        token = "";

        notifyListeners();

        return true;

      }

      return false;

    } catch (e) {

      return false;

    }
  }

}
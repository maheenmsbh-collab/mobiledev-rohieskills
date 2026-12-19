
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'models/commentmodel.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: MyHome(),
    );
  }
}

class MyHome extends StatefulWidget {
  const MyHome({super.key});

  @override
  State<MyHome> createState() => _MyHomeState();
}

class _MyHomeState extends State<MyHome> {
  String apiUrl = "https://jsonplaceholder.typicode.com/comments";

  bool isLoading = false;

  List<CommentDataModel> comments = [];

  void getData() async {
    try {
      setState(() {
        isLoading = true;
        comments.clear();
      });

      final apiResponse = await http.get(Uri.parse(apiUrl));

      print("Status code==============> ${apiResponse.statusCode}");
      print("Data=====================> ${apiResponse.body}");

      var commentData = jsonDecode(apiResponse.body);

      List<CommentDataModel> newComments = [];

      for (var item in commentData) {
        CommentDataModel newComment = CommentDataModel(
          postId: item['postId'],
          id: item['id'],
          name: item['name'],
          email: item['email'],
          body: item['body'],
        );

        newComments.add(newComment);
      }

      setState(() {
        comments.addAll(newComments);
      });
    } catch (e) {
      print(e);
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Comments API'),
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : Column(
        children: [
          Center(
            child: ElevatedButton(
              onPressed: getData,
              child: const Text("API Button"),
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                for (var comment in comments)
                  Column(
                    children: [
                      ListTile(
                        title: Text(
                          comment.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(comment.email),
                            Text(comment.body),
                          ],
                        ),
                      ),
                      const Divider(
                        thickness: 1,
                        height: 1,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

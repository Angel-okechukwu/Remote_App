import 'dart:convert';
import 'dart:io';
import '../models/post.dart';

class PostRepository {
  final String baseUrl = 'https://jsonplaceholder.typicode.com';

  Future<List<Post>> fetchPosts() async {
    final client = HttpClient();
    late int statusCode;
    late String body;
    try {
      final request = await client.getUrl(Uri.parse('$baseUrl/posts'));
      final response = await request.close();
      statusCode = response.statusCode;
      body = await response.transform(utf8.decoder).join();
    } finally {
      client.close();
    }

    if (statusCode == 200) {
      final List<dynamic> posts = jsonDecode(body);
      return posts.map((dynamic item) => Post.fromJson(item)).toList();
    } else {
      throw Exception('Failed to load posts (Status: $statusCode)');
    }
  }

  Future<Post> createPost(Post post) async {
    final client = HttpClient();
    late int statusCode;
    late String body;
    try {
      final request = await client.postUrl(Uri.parse('$baseUrl/posts'));
      request.headers.set(
        HttpHeaders.contentTypeHeader,
        'application/json; charset=UTF-8',
      );
      request.write(jsonEncode(post.toJson()));
      final response = await request.close();
      statusCode = response.statusCode;
      body = await response.transform(utf8.decoder).join();
    } finally {
      client.close();
    }

    if (statusCode == 201) {
      return Post.fromJson(jsonDecode(body));
    } else {
      throw Exception('Failed to create post (Status: $statusCode)');
    }
  }
}
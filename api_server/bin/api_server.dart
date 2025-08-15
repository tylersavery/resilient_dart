import 'dart:io';
import 'dart:convert';
import 'dart:math';

void main(List<String> args) async {
  final port = args.isNotEmpty ? int.parse(args[0]) : 8080;
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);

  print('Mock API server running at http://localhost:$port');

  final random = Random();

  await for (HttpRequest request in server) {
    request.response.headers.contentType = ContentType.json;
    final path = request.uri.path;
    final isSuccess = random.nextBool(); // 50/50 chance

    switch (path) {
      case '/':
        isSuccess
            ? _sendJson(request, 200, {
                'status': 'ok',
                'message': 'Welcome to the mock API root!',
                'timestamp': DateTime.now().toIso8601String(),
              })
            : _sendJson(request, 500, {
                'status': 'error',
                'message': 'Random server error at root',
                'timestamp': DateTime.now().toIso8601String(),
              });
        break;

      case '/users':
        isSuccess
            ? _sendJson(request, 200, {
                'status': 'ok',
                'users': List.generate(
                  3,
                  (i) => {
                    'id': i + 1,
                    'name': 'User ${i + 1}',
                    'email': 'user${i + 1}@example.com',
                  },
                ),
                'timestamp': DateTime.now().toIso8601String(),
              })
            : _sendJson(request, 400, {
                'status': 'error',
                'message': 'Unable to fetch users',
                'timestamp': DateTime.now().toIso8601String(),
              });
        break;

      default:
        _sendJson(request, 404, {
          'status': 'error',
          'message': 'Not found',
          'timestamp': DateTime.now().toIso8601String(),
        });
    }
  }
}

void _sendJson(HttpRequest request, int statusCode, Map<String, dynamic> data) {
  request.response.statusCode = statusCode;
  request.response.write(jsonEncode(data));
  request.response.close();
}

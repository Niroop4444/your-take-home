import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8080);
  final visits = <String, Map<String, dynamic>>{};
  stdout.writeln('Visit mock on http://127.0.0.1:8080');
  await for (final request in server) {
    final response = request.response;
    final path = request.uri.pathSegments;
    try {
      if (request.method == 'GET' && request.uri.path == '/visits') {
        response.headers.contentType = ContentType.json;
        response.write(jsonEncode(visits.values.toList()));
      } else if (request.method == 'PUT' &&
          path.length == 2 &&
          path.first == 'visits') {
        final body = jsonDecode(await utf8.decoder.bind(request).join());
        if (body is! Map<String, dynamic> ||
            body['id'] != path.last ||
            path.last.isEmpty) {
          response.statusCode = 400;
        } else {
          visits[path.last] = body;
          response.statusCode = 204;
        }
      } else {
        response.statusCode = 404;
      }
    } catch (_) {
      response.statusCode = 400;
    } finally {
      await response.close();
    }
  }
}

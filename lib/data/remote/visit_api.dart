import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:sqflite/sqflite.dart';
import '../../domain/models/visit.dart';

const endpoint = String.fromEnvironment('API_URL');
VisitApi createApi(Database db) {
  const timeout = Duration(seconds: 10);
  final dio = Dio(
    BaseOptions(
      baseUrl: endpoint.isEmpty ? 'https://mock.invalid' : endpoint,
      connectTimeout: timeout,
      sendTimeout: timeout,
      receiveTimeout: timeout,
      followRedirects: false,
    ),
  );
  if (endpoint.isEmpty) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            await db.insert('mock_receipts', {
              'id': options.path.split('/').last,
              'body': jsonEncode(options.data),
            }, conflictAlgorithm: ConflictAlgorithm.ignore);
            handler.resolve(
              Response<dynamic>(requestOptions: options, statusCode: 204),
            );
          } catch (e) {
            handler.reject(DioException(requestOptions: options, error: e));
          }
        },
      ),
    );
  }
  return VisitApi(dio);
}

class VisitApi {
  VisitApi(this.client);
  final Dio client;
  Future<void> upload(Visit v) async {
    final response = await client.put<dynamic>(
      '/visits/${v.id}',
      data: v.payload,
    );
    if (![200, 201, 204].contains(response.statusCode)) {
      throw const FormatException('Missing acknowledgement');
    }
  }
}

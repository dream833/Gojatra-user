// ignore_for_file: library_prefixes

import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart' as DIO;

import 'app_config.dart';

Future<DIO.Response<dynamic>> dioGet(String endUrl) async {
  var dio = DIO.Dio();
  dio.options.connectTimeout = const Duration(seconds: 30);
  dio.options.receiveTimeout = const Duration(seconds: 30);
  dio.options.sendTimeout = const Duration(seconds: 30);
  final token = getBox.read(USER_TOKEN) ?? '';
  dio.options.headers = {
    'Cache-Control': 'no-cache, no-store, must-revalidate',
    'Pragma': 'no-cache',
    'Expires': '0',
    'authtoken': token,
    'Authorization': 'Bearer $token',
  };

  var finalUrl = "$BASE_URL$endUrl";

  try {
    var response = await dio.get(
      finalUrl,
      options: DIO.Options(
        validateStatus: (status) => true,
      ),
    );
    isDebugMode.value
        ? log(
            "\n\nGET: $finalUrl\nHEADERS:\n${jsonEncode({"Authorization": getBox.read(USER_TOKEN)})}\nSTATUS CODE: ${response.statusCode}\n${jsonEncode(response.data)}\n\n",
          )
        : null;
    return response;
  } catch (e) {
    return DIO.Response(
      requestOptions: DIO.RequestOptions(path: endUrl),
      statusCode: 500,
      statusMessage: "Something went wrong",
      data: {"message": "Something went wrong"},
    );
  }
}

Future<DIO.Response<dynamic>> dioDelete(String endUrl) async {
  var dio = DIO.Dio();
  dio.options.connectTimeout = const Duration(seconds: 30);
  dio.options.receiveTimeout = const Duration(seconds: 30);
  dio.options.sendTimeout = const Duration(seconds: 30);
  dio.options.headers = {
    'Cache-Control': 'no-cache, no-store, must-revalidate',
    'Pragma': 'no-cache',
    'Expires': '0',
  };
  final token = getBox.read(USER_TOKEN) ?? '';
  dio.options.headers["Authorization"] =
      // ignore: prefer_interpolation_to_compose_strings
      "Bearer " '"' + token.toString() + '"';
  var finalUrl = "$BASE_URL$endUrl";

  try {
    var response = await dio.delete(
      finalUrl,
      options: DIO.Options(
        validateStatus: (status) => true,
      ),
    );
    isDebugMode.value
        ? log(
            "\n\nDELETE: $finalUrl\nHEADERS:\n${jsonEncode({"authtoken": getBox.read(USER_TOKEN)})}\nSTATUS CODE: ${response.statusCode}\n${jsonEncode(response.data)}\n\n",
          )
        : null;
    return response;
  } catch (e) {
    return DIO.Response(
      requestOptions: DIO.RequestOptions(path: endUrl),
      statusCode: 500,
      statusMessage: "Something went wrong",
      data: {"message": "Something went wrong"},
    );
  }
}

Future<DIO.Response<dynamic>> dioPost({
  Map<String, dynamic>? data,
  String? endUrl,
  bool? isFile,
  bool isJson = false,
}) async {
  var finalUrl = "$BASE_URL$endUrl";
  var dio = DIO.Dio();
  dio.options.connectTimeout = const Duration(seconds: 30);
  dio.options.receiveTimeout = const Duration(seconds: 30);
  dio.options.sendTimeout = const Duration(seconds: 30);
  final token = getBox.read(USER_TOKEN) ?? '';
  dio.options.headers = {
    'Cache-Control': 'no-cache, no-store, must-revalidate',
    'Pragma': 'no-cache',
    'Expires': '0',
    'authtoken': token,
    'Authorization': 'Bearer $token',
  };
  try {
    var response = await dio.post(
      finalUrl,
      data: isJson ? (data ?? {}) : DIO.FormData.fromMap(data!),
      options: DIO.Options(
        validateStatus: (status) => true,
        contentType: isJson ? DIO.Headers.jsonContentType : null,
      ),
    );
    isDebugMode.value
        ? log(
            "\n\nPOST: $finalUrl\nHEADERS:\n${jsonEncode({"authtoken": getBox.read(USER_TOKEN)})}\n${(isFile ?? false) ? '' : 'BODY:${jsonEncode(data)}'}\nSTATUS CODE: ${response.statusCode}\n${jsonEncode(response.data)}\n\n",
          )
        : null;
    return response;
  } catch (e) {
    log(e.toString());
    return DIO.Response(
      requestOptions: DIO.RequestOptions(path: endUrl ?? ""),
      statusCode: 500,
      statusMessage: "Something went wrong",
      data: {"message": "Something went wrong"},
    );
  }
}

import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';

Dio mockDio(FutureOr<ResponseBody> Function(RequestOptions) respond) =>
    Dio()..httpClientAdapter = _FixtureAdapter(respond);

class _FixtureAdapter implements HttpClientAdapter {
  _FixtureAdapter(this._respond);

  final FutureOr<ResponseBody> Function(RequestOptions) _respond;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => _respond(options);

  @override
  void close({bool force = false}) {}
}

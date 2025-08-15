import 'package:dio/dio.dart';
import 'package:polly_dart/polly_dart.dart';
import 'package:resilient_dart/exceptions.dart';

class ApiService {
  late final Dio _client;
  late final ResiliencePipeline _pipeline;

  ApiService() {
    _client = Dio(
      BaseOptions(
        baseUrl: "http://localhost:8080",
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    _pipeline = ResiliencePipelineBuilder()
        .addRetry(
          RetryStrategyOptions(
            maxRetryAttempts: 3,
            delay: Duration(seconds: 1),
            backoffType: DelayBackoffType.exponential,
            shouldHandle: (outcome) {
              return outcome.hasException && outcome.exception is ApiException;
            },
            onRetry: (args) async {
              print("Retrying request... Attempt ${args.attemptNumber + 1}");
            },
          ),
        )
        .addTimeout(Duration(seconds: 30))
        .build();
  }

  Future<dynamic> get(String url) async {
    return await _pipeline.execute((context) async {
      try {
        final response = await _client.get(url);
        return response.data;
      } on DioException catch (e) {
        throw ApiException.fromDioError(e);
      }
    });
  }
}

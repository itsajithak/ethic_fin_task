import 'package:dio/dio.dart';
import 'package:ethic_fin_task/core/errors/exceptions.dart';
import 'package:ethic_fin_task/data/models/github_repo.dart';
import 'package:ethic_fin_task/data/models/github_user.dart';

class GithubApiService {
  final Dio _dio;

  GithubApiService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://api.github.com',
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
              headers: {'Accept': 'application/vnd.github.v3+json'},
            ),
          );

  Future<GithubUser> getUserProfile(String username) async {
    try {
      final response = await _dio.get('/users/$username');
      if (response.data == null) {
        throw ServerException('Empty response from server');
      }
      return GithubUser.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      if (e is Exception) rethrow;
      throw ServerException(e.toString());
    }
  }

  Future<List<GithubRepo>> getUserRepos(String username) async {
    try {
      final response = await _dio.get('/users/$username/repos');
      if (response.data == null) {
        return [];
      }
      final List<dynamic> dataList = response.data as List<dynamic>;
      return dataList
          .map((json) => GithubRepo.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      if (e is Exception) rethrow;
      throw ServerException(e.toString());
    }
  }

  Exception _handleDioException(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return NetworkException();
    }

    final response = error.response;
    if (response != null) {
      final statusCode = response.statusCode;
      if (statusCode == 404) {
        return UserNotFoundException();
      } else if (statusCode == 403) {
        // Check rate limits if header is available
        final rateRemaining = response.headers.value('x-ratelimit-remaining');
        if (rateRemaining == '0') {
          return RateLimitException();
        }
        return ServerException('Access forbidden: ${response.statusMessage}');
      } else if (statusCode != null && statusCode >= 500) {
        return ServerException(
          'Internal Server Error. Please try again later.',
        );
      }
    }

    return ServerException(error.message ?? 'An unexpected error occurred.');
  }
}

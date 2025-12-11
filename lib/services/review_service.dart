import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import '../models/review.dart';
import 'api_client.dart';

class ReviewService {
  final ApiClient _apiClient = ApiClient();

  /// Submit review for an order
  Future<Review> submitReview({
    required String orderId,
    required int rating,
    String? comment,
    List<String>? tags,
    List<XFile>? images,
  }) async {
    try {
      final Map<String, dynamic> mapData = {
        'rating': rating,
      };

      if (comment != null && comment.isNotEmpty) {
        mapData['comment'] = comment;
      }

      if (tags != null && tags.isNotEmpty) {
        mapData['tags'] = jsonEncode(tags); 
      }

      final formData = FormData.fromMap(mapData);

      // Add images
      if (images != null && images.isNotEmpty) {
        if (images.length > 5) {
          throw Exception('Maksimal 5 foto per review');
        }

        for (var image in images) {
          final bytes = await image.readAsBytes();
          final fileSize = bytes.length;
          
          if (fileSize > 5 * 1024 * 1024) {
             throw Exception('Ukuran file terlalu besar. Maksimal 5MB');
          }
           
          final extension = image.path.split('.').last.toLowerCase();
          MediaType? contentType;
          
          if (extension == 'jpg' || extension == 'jpeg') {
            contentType = MediaType('image', 'jpeg');
          } else if (extension == 'png') {
            contentType = MediaType('image', 'png');
          } else if (extension == 'webp') {
             contentType = MediaType('image', 'webp');
          }

          formData.files.add(MapEntry(
            'images',
            MultipartFile.fromBytes(
              bytes,
              filename: image.name,
              contentType: contentType,
            ),
          ));
        }
      }

      final response = await _apiClient.dio.post(
        '/orders/$orderId/review',
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
        ),
      );

      if (response.statusCode == 201) {
        final data = response.data;
        // Expecting { statusCode: 201, message: "...", data: {...} }
        if (data is Map<String, dynamic> && data['data'] != null) {
          return Review.fromJson(data['data']);
        } else {
           // Maybe direct data?
           return Review.fromJson(data);
        }
      } else {
        throw Exception(response.data['message'] ?? 'Gagal mengirim review');
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Error submitting review: $e');
    }
  }

  Exception _handleDioError(DioException error) {
    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final data = error.response!.data;

      if (statusCode == 401) {
        return Exception('Sesi Anda telah berakhir. Silakan login kembali');
      }

      final message = data is Map<String, dynamic>
          ? data['message'] ?? 'Terjadi kesalahan'
          : 'Terjadi kesalahan';
      return Exception(message);
    }
    return Exception('Terjadi kesalahan jaringan');
  }
}

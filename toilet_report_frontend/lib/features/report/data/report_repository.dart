import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/utils/file_helpers.dart';
import '../domain/report_model.dart';

class ReportRepository {
  final DioClient _client;

  ReportRepository(this._client);

  Future<List<Report>> getReports({
    String? status,
    String? priority,
    int? toiletId,
    int? categoryId,
    String? search,
  }) async {
    final queryParams = <String, dynamic>{};
    if (status != null && status.isNotEmpty) queryParams['status'] = status;
    if (priority != null && priority.isNotEmpty) queryParams['priority'] = priority;
    if (toiletId != null) queryParams['toilet_id'] = toiletId;
    if (categoryId != null) queryParams['category_id'] = categoryId;
    if (search != null && search.isNotEmpty) queryParams['search'] = search;

    final response = await _client.get(ApiConstants.reports, queryParameters: queryParams);
    final rawList = response.data['data'] as List;
    return rawList.map((r) => Report.fromJson(r)).toList();
  }

  Future<List<Report>> getMyReports() async {
    final response = await _client.get(ApiConstants.myReports);
    final rawList = response.data['data'] as List;
    return rawList.map((r) => Report.fromJson(r)).toList();
  }

  Future<List<Report>> getReportHistory() async {
    final response = await _client.get(ApiConstants.reportHistory);
    final rawList = response.data['data'] as List;
    return rawList.map((r) => Report.fromJson(r)).toList();
  }

  Future<Report> getReportDetail(int id) async {
    final response = await _client.get(ApiConstants.reportDetail(id));
    return Report.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<Report> createReport({
    required int toiletId,
    required int categoryId,
    required String title,
    required String description,
    required String priority,
    required List<XFile> photos,
  }) async {
    final Map<String, dynamic> dataMap = {
      'toilet_id': toiletId,
      'category_id': categoryId,
      'title': title,
      'description': description,
      'priority': priority,
    };

    if (photos.isNotEmpty) {
      final List<MultipartFile> multipartPhotos = [];
      for (var file in photos) {
        multipartPhotos.add(await multipartFileFromXFile(file));
      }
      dataMap['photos[]'] = multipartPhotos;
    }

    final formData = FormData.fromMap(dataMap);
    final response = await _client.post(ApiConstants.reports, data: formData);
    return Report.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<Report> updateReportStatus(int id, {
    required String status,
    String? handlerNotes,
    String? rejectionReason,
    XFile? photo,
  }) async {
    final Map<String, dynamic> dataMap = {
      'status': status,
    };
    if (handlerNotes != null) dataMap['handler_notes'] = handlerNotes;
    if (rejectionReason != null) dataMap['rejection_reason'] = rejectionReason;

    if (photo != null) {
      dataMap['photo'] = await multipartFileFromXFile(photo);
    }

    final formData = FormData.fromMap(dataMap);
    // Because we are updating status via a PATCH route in laravel, 
    // multipart files sometimes don't parse correctly in PHP PATCH/PUT methods.
    // Instead of raw patch, we will send POST with _method=PATCH to allow file attachments.
    formData.fields.add(MapEntry('_method', 'PATCH'));

    final response = await _client.post(ApiConstants.updateReportStatus(id), data: formData);
    return Report.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<void> deleteReport(int id) async {
    await _client.delete(ApiConstants.reportDetail(id));
  }

  Future<List<DamageCategory>> getCategories() async {
    final response = await _client.get(ApiConstants.categories);
    final rawList = response.data['data'] as List;
    return rawList.map((c) => DamageCategory.fromJson(c)).toList();
  }

  // Admin Category CRUD
  Future<DamageCategory> createCategory({required String name, String? description, String? icon}) async {
    final response = await _client.post(ApiConstants.categories, data: {
      'name': name,
      'description': ?description,
      'icon': ?icon,
    });
    return DamageCategory.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<DamageCategory> updateCategory(int id, {required String name, String? description, String? icon}) async {
    final response = await _client.put(ApiConstants.categoryDetail(id), data: {
      'name': name,
      'description': ?description,
      'icon': ?icon,
    });
    return DamageCategory.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<void> deleteCategory(int id) async {
    await _client.delete(ApiConstants.categoryDetail(id));
  }
}

import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/local_storage.dart';
import '../../../core/utils/file_helpers.dart';
import '../../report/domain/report_model.dart';
import '../domain/toilet_model.dart';

class ToiletRepository {
  final DioClient _client;
  final LocalStorage _localStorage = LocalStorage.instance;

  ToiletRepository(this._client);

  Future<List<Toilet>> getToilets({
    String? search,
    String? building,
    String? condition,
    String? status,
    String? type,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (building != null && building.isNotEmpty) queryParams['building'] = building;
      if (condition != null && condition.isNotEmpty) queryParams['condition'] = condition;
      if (status != null && status.isNotEmpty) queryParams['status'] = status;
      if (type != null && type.isNotEmpty) queryParams['type'] = type;

      final response = await _client.get(ApiConstants.toilets, queryParameters: queryParams);
      final rawList = response.data['data'] as List;
      
      // Save cache offline
      if (search == null && building == null && condition == null && status == null && type == null) {
        await _localStorage.cacheToilets(rawList);
      }

      return rawList.map((t) => Toilet.fromJson(t)).toList();
    } catch (e) {
      // Fallback offline cache
      final cachedList = _localStorage.getCachedToilets();
      if (cachedList != null) {
        return cachedList.map((t) => Toilet.fromJson(t)).toList();
      }
      rethrow;
    }
  }

  Future<Toilet> getToiletDetail(int id) async {
    final response = await _client.get(ApiConstants.toiletDetail(id));
    return Toilet.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<List<Report>> getToiletReports(int id) async {
    final response = await _client.get(ApiConstants.toiletReports(id));
    final rawList = response.data['data'] as List;
    return rawList.map((r) => Report.fromJson(r)).toList();
  }

  Future<Toilet> updateCondition(int id, {required String condition, String? status}) async {
    final payload = {
      'condition': condition,
      'status': ?status,
    };
    final response = await _client.patch(ApiConstants.updateToiletCondition(id), data: payload);
    return Toilet.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<Toilet> createToilet({
    required String name,
    required String building,
    required String floor,
    String? toiletNumber,
    required String type,
    required String condition,
    required String status,
    String? description,
    double? latitude,
    double? longitude,
    XFile? photoFile,
  }) async {
    final Map<String, dynamic> dataMap = {
      'name': name,
      'building': building,
      'floor': floor,
      'type': type,
      'condition': condition,
      'status': status,
    };
    if (toiletNumber != null) dataMap['toilet_number'] = toiletNumber;
    if (description != null) dataMap['description'] = description;
    if (latitude != null) dataMap['latitude'] = latitude;
    if (longitude != null) dataMap['longitude'] = longitude;

    if (photoFile != null) {
      dataMap['photo'] = await multipartFileFromXFile(photoFile);
    }

    final formData = FormData.fromMap(dataMap);
    final response = await _client.post(ApiConstants.toilets, data: formData);
    return Toilet.fromJson(response.data['data'] as Map<String, dynamic>);
  }

  Future<Toilet> updateToilet(int id, {
    String? name,
    String? building,
    String? floor,
    String? toiletNumber,
    String? type,
    String? condition,
    String? status,
    String? description,
    double? latitude,
    double? longitude,
    XFile? photoFile,
  }) async {
    final Map<String, dynamic> dataMap = {};
    if (name != null) dataMap['name'] = name;
    if (building != null) dataMap['building'] = building;
    if (floor != null) dataMap['floor'] = floor;
    if (type != null) dataMap['type'] = type;
    if (condition != null) dataMap['condition'] = condition;
    if (status != null) dataMap['status'] = status;
    if (toiletNumber != null) dataMap['toilet_number'] = toiletNumber;
    if (description != null) dataMap['description'] = description;
    if (latitude != null) dataMap['latitude'] = latitude;
    if (longitude != null) dataMap['longitude'] = longitude;

    if (photoFile != null) {
      dataMap['photo'] = await multipartFileFromXFile(photoFile);
    }

    final formData = FormData.fromMap(dataMap);
    // Note: Laravel sometimes requires POST with _method=PUT for multipart uploads, 
    // but the backend uses Route::put for update, which might not parse multipart files correctly in PHP.
    // If photoFile is present, we will send a POST with _method=PUT to avoid Laravel's PUT request limitations with files.
    if (photoFile != null) {
      formData.fields.add(MapEntry('_method', 'PUT'));
      final response = await _client.post(ApiConstants.toiletDetail(id), data: formData);
      return Toilet.fromJson(response.data['data'] as Map<String, dynamic>);
    } else {
      final response = await _client.put(ApiConstants.toiletDetail(id), data: dataMap);
      return Toilet.fromJson(response.data['data'] as Map<String, dynamic>);
    }
  }

  Future<void> deleteToilet(int id) async {
    await _client.delete(ApiConstants.toiletDetail(id));
  }
}

import '../core/api_client.dart';
import '../models/category_detail.dart';
import '../models/event_detail.dart';
import '../models/event_list_item.dart';

class CatalogueService {
  final ApiClient _client;

  CatalogueService(this._client);

  Future<CategoryListEnvelope> getCategories() async {
    final response = await _client.get('/api/v1/categories');
    return CategoryListEnvelope.fromJson(response.data as Map<String, dynamic>);
  }

  Future<EventListEnvelope> getEvents({
    int page = 1,
    int perPage = 10,
    String? search,
    int? categoryId,
    String? city,
    String? sort,
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'per_page': perPage,
    };
    if (search != null) params['search'] = search;
    if (categoryId != null) params['category_id'] = categoryId;
    if (city != null) params['city'] = city;
    if (sort != null) params['sort'] = sort;

    final response = await _client.get(
      '/api/v1/events',
      queryParameters: params,
    );
    return EventListEnvelope.fromJson(response.data as Map<String, dynamic>);
  }

  Future<EventDetailEnvelope> getEventDetail(int id) async {
    final response = await _client.get('/api/v1/events/$id');
    return EventDetailEnvelope.fromJson(response.data as Map<String, dynamic>);
  }
}

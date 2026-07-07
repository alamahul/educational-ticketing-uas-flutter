import 'package:mocktail/mocktail.dart';
import 'package:tiketing_app/models/auth_result.dart';
import 'package:tiketing_app/models/category_detail.dart';
import 'package:tiketing_app/models/category_ref.dart';
import 'package:tiketing_app/models/create_order_request.dart';
import 'package:tiketing_app/models/event_detail.dart';
import 'package:tiketing_app/models/event_list_item.dart';
import 'package:tiketing_app/models/health_response.dart';
import 'package:tiketing_app/models/login_request.dart';
import 'package:tiketing_app/models/null_envelope.dart';
import 'package:tiketing_app/models/order.dart';
import 'package:tiketing_app/models/pagination_meta.dart';
import 'package:tiketing_app/models/pay_order_request.dart';
import 'package:tiketing_app/models/pay_order_result.dart';
import 'package:tiketing_app/models/register_request.dart';
import 'package:tiketing_app/models/ticket_detail.dart';
import 'package:tiketing_app/models/ticket_list_item.dart';
import 'package:tiketing_app/models/update_profile_request.dart';
import 'package:tiketing_app/models/user.dart';
import 'package:tiketing_app/services/auth_service.dart';
import 'package:tiketing_app/services/catalogue_service.dart';
import 'package:tiketing_app/services/health_service.dart';
import 'package:tiketing_app/services/order_service.dart';
import 'package:tiketing_app/services/payment_service.dart';
import 'package:tiketing_app/services/profile_service.dart';
import 'package:tiketing_app/services/ticket_service.dart';

class MockCatalogueService extends Mock implements CatalogueService {}

class MockTicketService extends Mock implements TicketService {}

class MockOrderService extends Mock implements OrderService {}

class MockAuthService extends Mock implements AuthService {}

class MockProfileService extends Mock implements ProfileService {}

class MockHealthService extends Mock implements HealthService {}

class MockPaymentService extends Mock implements PaymentService {}

// ---------- Envelope / Model factories for tests ----------

CategoryListEnvelope makeCategoryListEnvelope({List<CategoryDetail>? categories}) {
  return CategoryListEnvelope(data: categories ?? [], message: 'ok');
}

EventListEnvelope makeEventListEnvelope({List<EventListItem>? events}) {
  return EventListEnvelope(data: events ?? [], meta: null, message: 'ok');
}

EventDetailEnvelope makeEventDetailEnvelope(EventDetail event) {
  return EventDetailEnvelope(data: event, message: 'ok');
}

TicketListEnvelope makeTicketListEnvelope({List<TicketListItem>? tickets}) {
  return TicketListEnvelope(data: tickets ?? [], message: 'ok');
}

TicketDetailEnvelope makeTicketDetailEnvelope(TicketDetail ticket) {
  return TicketDetailEnvelope(data: ticket, message: 'ok');
}

OrderListEnvelope makeOrderListEnvelope({List<Order>? orders}) {
  return OrderListEnvelope(data: orders ?? [], meta: null, message: 'ok');
}

OrderEnvelope makeOrderEnvelope(Order order) {
  return OrderEnvelope(data: order, message: 'ok');
}

PayOrderEnvelope makePayOrderEnvelope(PayOrderResult result) {
  return PayOrderEnvelope(data: result, message: 'ok');
}

AuthEnvelope makeAuthEnvelope({
  required String accessToken,
  required User user,
}) {
  return AuthEnvelope(data: AuthResult(accessToken: accessToken, tokenType: 'Bearer', expiresIn: 3600, user: user), message: 'ok');
}

NullEnvelope makeNullEnvelope() {
  return NullEnvelope(data: null, message: 'ok');
}

HealthResponse makeHealthResponse({bool ok = true}) {
  return HealthResponse(data: HealthData(status: ok ? 'ok' : 'error'), message: 'ok');
}

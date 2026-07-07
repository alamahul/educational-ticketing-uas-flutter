import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:tiketing_app/models/category_ref.dart';
import 'package:tiketing_app/models/event_list_item.dart';
import 'package:tiketing_app/models/venue_list_ref.dart';
import 'package:tiketing_app/screens/event_list_screen.dart';
import 'package:tiketing_app/widgets/event_card.dart';
import '../utils/mock_services.dart';

void main() {
  testWidgets('EventListScreen loads and displays events', (WidgetTester tester) async {
    final mockService = MockCatalogueService();

    final now = DateTime.now();
    final events = [
      EventListItem(
        id: 1,
        title: 'Test Event',
        slug: 'test-event',
        posterUrl: null,
        category: CategoryRef(id: 1, name: 'Music'),
        venue: VenueListRef(id: 1, name: 'Venue', city: 'Jakarta'),
        eventAt: now,
        minPrice: 100000,
        isAvailable: true,
      ),
    ];

    when(() => mockService.getEvents(
          search: any<String?>(named: 'search'),
          page: any<int>(named: 'page'),
          perPage: any<int>(named: 'perPage'),
          categoryId: any<int?>(named: 'categoryId'),
          city: any<String?>(named: 'city'),
          sort: any<String?>(named: 'sort'),
        )).thenAnswer((_) async => makeEventListEnvelope(events: events));

    when(() => mockService.getCategories())
        .thenAnswer((_) async => makeCategoryListEnvelope());

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EventListScreen(catalogueService: mockService),
        ),
      ),
    );

    // Loading -> data
    await tester.pump();
    await tester.pumpAndSettle();

    // Verify mock was called and event card exists
    verify(() => mockService.getEvents(
          search: any<String?>(named: 'search'),
          page: any<int>(named: 'page'),
          perPage: any<int>(named: 'perPage'),
          categoryId: any<int?>(named: 'categoryId'),
          city: any<String?>(named: 'city'),
          sort: any<String?>(named: 'sort'),
        )).called(1);

    expect(find.byType(EventCard), findsOneWidget);
    expect(find.text('Test Event'), findsOneWidget);
  });
}
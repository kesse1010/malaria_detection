import 'package:flutter_test/flutter_test.dart';
import 'package:malaria_app/services/history_service.dart';

void main() {
  test('HistoryItem survives a JSON round trip', () {
    final item = HistoryItem(label: 'Parasite', confidence: 0.9, dateTime: '2026-01-01', preprocessTime: 12);
    final copy = HistoryItem.fromJson(item.toJson());
    expect(copy.label, 'Parasite');
    expect(copy.confidence, 0.9);
    expect(copy.preprocessTime, 12);
  });
}

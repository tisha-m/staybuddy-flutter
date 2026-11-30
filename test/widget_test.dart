import 'package:flutter_test/flutter_test.dart';
import 'package:staybuddy/resources/stay.dart';
import 'package:staybuddy/resources/user_model.dart';

void main() {
  test('Stay model serializes and deserializes cleanly', () {
    final original = StayStore.stays.first;
    final map = original.toMap();
    final restored = Stay.fromMap(map);

    expect(restored.id, original.id);
    expect(restored.name, original.name);
    expect(restored.category, original.category);
    expect(restored.isFavorite, original.isFavorite);
    expect(restored.image.isNotEmpty, true);
  });

  test('AppUser model serializes and deserializes cleanly', () {
    final original = UserStore.users.first;
    final map = original.toMap();
    final restored = AppUser.fromMap(map);

    expect(restored.id, original.id);
    expect(restored.name, original.name);
    expect(restored.email, original.email);
    expect(restored.phone, original.phone);
    expect(restored.gender, original.gender);
  });
}

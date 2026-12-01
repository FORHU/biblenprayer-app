import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/features/prayers/stores/prayer_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late PrayerStore store;

  setUp(() async {
    store = PrayerStore(MockPrayerRepository(latency: Duration.zero));
    await store.load();
  });

  test('5 requests are open and you have prayed for none yet', () {
    expect(store.openCount, 5);
    expect(store.unprayedCount, 5);
  });

  test('praying for a request marks it and adds you to the count', () async {
    await store.pray('r1', const Duration(seconds: 12));
    expect(store.hasPrayed('r1'), isTrue);
    expect(store.prayedCount(store.requestById('r1')), 24);
    expect(store.unprayedCount, 4);
  });

  test('praying twice for the same request counts once', () async {
    await store.pray('r1', const Duration(seconds: 12));
    await store.pray('r1', const Duration(seconds: 12));
    expect(store.prayedCount(store.requestById('r1')), 24);
  });

  test('a new anonymous request goes to the top, open 24 hours, nobody prayed yet', () async {
    store.showTab(PrayerTab.mine);
    await store.postRequest(
      title: 'Healing for my mother',
      anonymous: true,
      length: const Duration(seconds: 20),
      authorName: 'Joel D.',
      place: 'Davao, Philippines',
    );
    final request = store.requests.first;
    expect(request.title, 'Healing for my mother');
    expect(request.author, 'Anonymous');
    expect(request.place, 'Davao, Philippines');
    expect(request.hoursLeft, 24);
    expect(request.prayedCount, 0);
    expect(store.openCount, 6);
    expect(store.tab, PrayerTab.wall);
  });

  test('a request that is not anonymous shows your name', () async {
    await store.postRequest(
      title: 'New job',
      anonymous: false,
      length: const Duration(seconds: 20),
      authorName: 'Joel D.',
      place: 'Davao, Philippines',
    );
    expect(store.requests.first.author, 'Joel D.');
  });

  test('your request has 3 new voices until you listen', () {
    expect(store.myRequest.voices, hasLength(8));
    expect(store.newVoiceCount, 3);
    store.markHeard();
    expect(store.newVoiceCount, 0);
  });

  test('sending the love gift marks your request as thanked', () {
    expect(store.myRequest.gifted, isFalse);
    store.markGifted();
    expect(store.myRequest.gifted, isTrue);
  });
}

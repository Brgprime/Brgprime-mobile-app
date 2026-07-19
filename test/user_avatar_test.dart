import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:brg_prime/shared/widgets/user_avatar.dart';

Future<void> _pump(WidgetTester tester, Widget child) =>
    tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: child))));

void main() {
  group('initialsOf', () {
    test('derives initials from names', () {
      expect(UserAvatar.initialsOf('Chidi Okafor'), 'CO');
      expect(UserAvatar.initialsOf('Ngozi Chiamaka Eze'), 'NE');
      expect(UserAvatar.initialsOf('adaeze'), 'AD');
      expect(UserAvatar.initialsOf('X'), 'X');
      expect(UserAvatar.initialsOf('  Emeka   Nwosu  '), 'EN');
    });

    test('falls back to ? when there is no name', () {
      expect(UserAvatar.initialsOf(''), '?');
      expect(UserAvatar.initialsOf('   '), '?');
    });
  });

  group('rendering', () {
    testWidgets('shows initials when the user has no picture', (tester) async {
      await _pump(tester, const UserAvatar(name: 'Chidi Okafor'));
      expect(find.text('CO'), findsOneWidget);
    });

    testWidgets('shows initials for a stale stock-photo URL', (tester) async {
      for (final url in const [
        'https://i.pravatar.cc/150?u=brgprime',
        'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200',
        'https://api.dicebear.com/7.x/avataaars/png?seed=funmi',
        'https://randomuser.me/api/portraits/women/44.jpg',
        'https://picsum.photos/200',
        'https://ui-avatars.com/api/?name=John',
      ]) {
        await _pump(tester, UserAvatar(url: url, name: 'Emeka Nwosu'));
        expect(find.text('EN'), findsOneWidget, reason: 'should reject $url');
      }
    });

    testWidgets('shows initials for empty/whitespace/null urls', (tester) async {
      for (final url in [null, '', '   ']) {
        await _pump(tester, UserAvatar(url: url, name: 'Ada Obi'));
        expect(find.text('AO'), findsOneWidget);
      }
    });

    testWidgets('fetches the image for a real upload', (tester) async {
      const url = 'https://pub-abc123.r2.dev/avatars/user_42.jpg';
      await _pump(tester, const UserAvatar(url: url, name: 'Ada Obi'));

      // The upload takes the network path. (Tests can't actually load it —
      // flutter_test forces HTTP 400 — so the widget then falls back to
      // initials, which is the intended behaviour for a broken upload.)
      final image = tester.widget<CachedNetworkImage>(
        find.byType(CachedNetworkImage),
      );
      expect(image.imageUrl, url);
    });

    testWidgets('falls back to initials when an upload fails to load',
        (tester) async {
      await _pump(
        tester,
        const UserAvatar(
          url: 'https://pub-abc123.r2.dev/avatars/deleted.jpg',
          name: 'Ada Obi',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('AO'), findsOneWidget);
    });

    testWidgets('is square at the requested diameter', (tester) async {
      await _pump(tester, const UserAvatar(name: 'Ada Obi', radius: 24));
      expect(tester.getSize(find.byType(UserAvatar)), const Size(48, 48));
    });

    testWidgets('honours borderRadius for the rounded-square variant',
        (tester) async {
      await _pump(
        tester,
        const UserAvatar(name: 'Ada Obi', radius: 32, borderRadius: 14),
      );
      expect(find.text('AO'), findsOneWidget);
      expect(tester.getSize(find.byType(UserAvatar)), const Size(64, 64));
    });
  });

  group('colour', () {
    /// Pulls the gradient colours off the rendered initials container.
    Future<List<Color>> gradientFor(WidgetTester tester, String name) async {
      await _pump(tester, UserAvatar(name: name));
      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(UserAvatar),
              matching: find.byType(Container),
            )
            .last,
      );
      return ((container.decoration as BoxDecoration).gradient as LinearGradient)
          .colors;
    }

    testWidgets('is stable for the same person', (tester) async {
      expect(await gradientFor(tester, 'Ada Obi'),
          await gradientFor(tester, 'Ada Obi'));
    });

    testWidgets('varies across people', (tester) async {
      final seen = <String>{};
      for (final name in const [
        'Ada Obi',
        'Chidi Okafor',
        'Funmi Adeyemi',
        'Emeka Nwosu',
        'Ngozi Eze',
        'Tunde Bello',
        'Zainab Musa',
        'Kelechi Nwankwo',
      ]) {
        seen.add((await gradientFor(tester, name)).first.toString());
      }
      expect(seen.length, greaterThan(1));
    });
  });
}

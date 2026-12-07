/// `Paginated.fromJson` reads `next` / `previous` for what they say.
///
/// The API contract has an absolute URL or null in both. A device log showed
/// the grouped inbox answering page 1 with `next: true, previous: false`
/// instead — and the old parse turned each boolean into the *string*
/// "true"/"false", a non-empty "link", so `previous: false` read as "there is
/// a previous page" and `next: false` on the last page as "there is more".
/// These pin every shape both fields can arrive in.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:scenario_mobile/core/models/conversation.dart';

typedef Json = Map<String, dynamic>;

const _base = 'https://x.test/api/conversations/grouped/';

Paginated<int> _parse(Json json) =>
    Paginated<int>.fromJson(json, (row) => row['id'] as int);

Json _page({
  required int page,
  required int totalPages,
  int pageSize = 2,
  int? count,
  Object? next = _derive,
  Object? previous = _derive,
  int? rows,
}) {
  final total = count ?? totalPages * pageSize;
  final n = rows ?? (total == 0 ? 0 : pageSize);
  return {
    'count': total,
    'page': page,
    'page_size': pageSize,
    'total_pages': totalPages,
    'next': identical(next, _derive)
        ? (page < totalPages ? '$_base?page=${page + 1}' : null)
        : next,
    'previous': identical(previous, _derive)
        ? (page > 1 ? '$_base?page=${page - 1}' : null)
        : previous,
    'results': [
      for (var i = 0; i < n; i++) {'id': (page - 1) * pageSize + i + 1},
    ],
  };
}

const _derive = Object();

void main() {
  group('documented links (URL or null)', () {
    test('first page: a next, no previous', () {
      final p = _parse(_page(page: 1, totalPages: 3));
      expect(p.hasMore, isTrue);
      expect(p.hasPrevious, isFalse);
      expect(p.next, '$_base?page=2');
      expect(p.previous, isNull);
      expect(p.nextShape, PageLinkShape.url);
      expect(p.previousShape, PageLinkShape.none);
      expect(p.page, 1);
      expect(p.totalPages, 3);
    });

    test('middle page: both', () {
      final p = _parse(_page(page: 2, totalPages: 3));
      expect(p.hasMore, isTrue);
      expect(p.hasPrevious, isTrue);
      expect(p.next, '$_base?page=3');
      expect(p.previous, '$_base?page=1');
      expect(p.nextShape, PageLinkShape.url);
      expect(p.previousShape, PageLinkShape.url);
    });

    test('last page: a previous, no next', () {
      final p = _parse(_page(page: 3, totalPages: 3));
      expect(p.hasMore, isFalse);
      expect(p.hasPrevious, isTrue);
      expect(p.next, isNull);
      expect(p.nextShape, PageLinkShape.none);
    });

    test('single page: neither', () {
      final p = _parse(_page(page: 1, totalPages: 1, count: 2));
      expect(p.hasMore, isFalse);
      expect(p.hasPrevious, isFalse);
      expect(p.results, [1, 2]);
    });

    test('empty list: neither, no rows', () {
      final p = _parse(_page(page: 1, totalPages: 1, count: 0));
      expect(p.hasMore, isFalse);
      expect(p.hasPrevious, isFalse);
      expect(p.results, isEmpty);
      expect(p.count, 0);
    });
  });

  group('booleans in place of URLs', () {
    test('the logged case — page 1 with next=true, previous=false', () {
      final p = _parse(_page(page: 1, totalPages: 3, next: true, previous: false));
      expect(p.hasMore, isTrue);
      // Was true: "false" is a non-empty string.
      expect(p.hasPrevious, isFalse);
      // Never mistaken for a link.
      expect(p.next, isNull);
      expect(p.previous, isNull);
      expect(p.nextShape, PageLinkShape.flag);
      expect(p.previousShape, PageLinkShape.flag);
    });

    test('last page with next=false is the end', () {
      final p = _parse(_page(page: 3, totalPages: 3, next: false, previous: true));
      // Was true, which asked for a page 4 that can only answer 404.
      expect(p.hasMore, isFalse);
      expect(p.hasPrevious, isTrue);
    });

    test('the strings "true" / "false" read the same as the booleans', () {
      final p = _parse(
        _page(page: 2, totalPages: 3, next: 'True', previous: 'false'),
      );
      expect(p.hasMore, isTrue);
      expect(p.hasPrevious, isFalse);
      expect(p.next, isNull);
      expect(p.nextShape, PageLinkShape.flag);
      expect(p.previousShape, PageLinkShape.flag);
    });
  });

  group('missing or odd values', () {
    test('no next / previous key at all: no page that way', () {
      final json = _page(page: 1, totalPages: 3)
        ..remove('next')
        ..remove('previous');
      final p = _parse(json);
      expect(p.hasMore, isFalse);
      expect(p.hasPrevious, isFalse);
      expect(p.nextShape, PageLinkShape.absent);
      expect(p.previousShape, PageLinkShape.absent);
    });

    test('an empty or blank string is null', () {
      final p = _parse(_page(page: 1, totalPages: 3, next: '', previous: '  '));
      expect(p.hasMore, isFalse);
      expect(p.hasPrevious, isFalse);
      expect(p.nextShape, PageLinkShape.none);
      expect(p.previousShape, PageLinkShape.none);
    });

    test('a number or an object is not a link', () {
      final p = _parse(
        _page(page: 1, totalPages: 3, next: 2, previous: {'page': 0}),
      );
      expect(p.hasMore, isFalse);
      expect(p.hasPrevious, isFalse);
      expect(p.next, isNull);
      expect(p.nextShape, PageLinkShape.other);
      expect(p.previousShape, PageLinkShape.other);
    });

    test('missing page metadata reads as 0, rows still parse', () {
      final p = _parse({
        'count': 3,
        'next': null,
        'previous': null,
        'results': [
          {'id': 1},
          {'id': 2},
          {'id': 3},
        ],
      });
      expect(p.page, 0);
      expect(p.pageSize, 0);
      expect(p.totalPages, 0);
      expect(p.results, [1, 2, 3]);
      expect(p.hasMore, isFalse);
    });
  });

  test('a hand-built page still answers from its next / previous', () {
    const withNext = Paginated<int>(results: [1], count: 3, next: 'n');
    expect(withNext.hasMore, isTrue);
    expect(withNext.hasPrevious, isFalse);
    expect(withNext.nextShape, PageLinkShape.url);
    expect(withNext.previousShape, PageLinkShape.none);

    const last = Paginated<int>(results: [3], count: 3, previous: 'p');
    expect(last.hasMore, isFalse);
    expect(last.hasPrevious, isTrue);
  });
}

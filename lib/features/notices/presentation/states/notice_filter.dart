/// Single-select notice filter. Sealed so category filters (BF01) can be
/// added later without changing call sites.
sealed class NoticeFilter {
  const NoticeFilter();
}

final class FilterAll extends NoticeFilter {
  const FilterAll();
}

final class FilterUnread extends NoticeFilter {
  const FilterUnread();
}

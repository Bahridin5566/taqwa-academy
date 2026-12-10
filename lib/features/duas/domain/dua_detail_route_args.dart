class DuaDetailRouteArgs {
  const DuaDetailRouteArgs({
    required this.itemId,
    this.catalogTitle,
    this.sectionId,
  });

  final String itemId;
  final String? catalogTitle;
  final String? sectionId;

  static DuaDetailRouteArgs? parse(Object? arguments) {
    if (arguments == null) return null;
    if (arguments is DuaDetailRouteArgs) return arguments;
    if (arguments is String) {
      return DuaDetailRouteArgs(itemId: arguments);
    }
    return null;
  }
}

import 'package:bhoomiiq/shared/widgets/app_icon.dart';
import 'package:flutter_test/flutter_test.dart';

/// Finds an [AppIcon] drawing [icon], the way `find.byIcon` finds an `Icon`.
Finder findAppIcon(AppIcons icon) =>
    find.byWidgetPredicate((w) => w is AppIcon && w.icon == icon);

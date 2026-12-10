import 'package:auto_route/auto_route.dart';
import 'package:myapp/screens/map_page.dart';
import 'package:myapp/widgets/home_page.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Page,Route')
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => <AutoRoute>[
    AutoRoute(page: HomeRoute.page, path: '/', initial: true),
    AutoRoute(page: MapRoute.page, path: '/map'),
  ];
}

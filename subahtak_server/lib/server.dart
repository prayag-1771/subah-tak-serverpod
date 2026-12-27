import 'dart:io';

import 'src/generated/serverpod.dart';
import 'src/web/api_route.dart';

/// Starts Subah Tak: the rooms and their alerts, the JSON the website reads, and the website itself.
void run(List<String> args) async {
  final pod = Serverpod(args);

  pod.webServer.addRoute(ApiRoute(), '/');

  // The website is built into web/app. Its pages are drawn in the browser, so a path that is not a file gets the
  // same page. The API's own "not found" stays what it is.
  final page = File('web/app/index.html');
  if (page.existsSync()) {
    pod.webServer.addMiddleware(
      FallbackMiddleware(
        fallback: StaticRoute.file(page, cacheControlFactory: (_, _) => null),
        on: (r) => r.statusCode == 404 && r.body.bodyType?.mimeType != MimeType.json,
      ).call,
      '/',
    );
    pod.webServer.addRoute(StaticRoute.directory(page.parent, cacheControlFactory: (_, _) => null), '/');
  }

  await pod.start();
}

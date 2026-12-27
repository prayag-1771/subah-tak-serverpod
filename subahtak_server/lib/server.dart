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
    // Files under /assets carry their content in their name, so a browser may keep them for good.
    CacheControlHeader? keep(Request r, FileInfo _) => r.url.path.startsWith('/assets/')
        ? CacheControlHeader(publicCache: true, immutable: true, maxAge: const Duration(days: 365).inSeconds)
        : null;
    pod.webServer.addRoute(StaticRoute.directory(page.parent, cacheControlFactory: keep), '/');
  }

  await pod.start();
}

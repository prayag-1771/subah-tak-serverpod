import 'dart:io';

import 'src/generated/serverpod.dart';
import 'src/web/api_route.dart';

/// Starts Subah Tak: the rooms and their alerts, the JSON the website reads, and the website itself.
void run(List<String> args) async {
  final pod = Serverpod(args);

  pod.webServer.addRoute(ApiRoute(), '/');

  // The website is built into web/app. Its pages are drawn in the browser, so any other path gets the same file.
  final page = File('web/app/index.html');
  if (page.existsSync()) {
    pod.webServer.addRoute(SpaRoute(page.parent, fallback: page), '/');
  }

  await pod.start();
}

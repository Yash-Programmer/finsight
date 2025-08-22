// Web implementation using dart:html. Only compiled on web.
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

class WebStorage {
  static void localSet(String key, String value) {
    html.window.localStorage[key] = value;
  }

  static String? localGet(String key) => html.window.localStorage[key];

  static void localRemove(String key) {
    html.window.localStorage.remove(key);
  }

  static Iterable<String> localKeys() => html.window.localStorage.keys;

  static int localLength() => html.window.localStorage.length;

  static void sessionSet(String key, String value) {
    html.window.sessionStorage[key] = value;
  }

  static String? sessionGet(String key) => html.window.sessionStorage[key];

  static void sessionRemove(String key) {
    html.window.sessionStorage.remove(key);
  }

  static Iterable<String> sessionKeys() => html.window.sessionStorage.keys;

  static int sessionLength() => html.window.sessionStorage.length;
}

// Platform-neutral web storage stub. Used on non-web platforms.

class WebStorage {
  static void localSet(String key, String value) {}
  static String? localGet(String key) => null;
  static void localRemove(String key) {}
  static Iterable<String> localKeys() => const Iterable.empty();
  static int localLength() => 0;

  static void sessionSet(String key, String value) {}
  static String? sessionGet(String key) => null;
  static void sessionRemove(String key) {}
  static Iterable<String> sessionKeys() => const Iterable.empty();
  static int sessionLength() => 0;
}

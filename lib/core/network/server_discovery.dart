import 'package:multicast_dns/multicast_dns.dart';

import 'multicast_helper.dart';

class ServerDiscovery {
  static Future testDiscovery() async {
    final client = MDnsClient();
    var lockAcquired = false;

    try {
      await MulticastHelper.acquire();
      lockAcquired = true;

      await client.start();
    } finally {
      client.stop();

      if (lockAcquired) {
        await MulticastHelper.release();
      }
    }
  }
}

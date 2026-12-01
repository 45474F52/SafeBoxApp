import 'dart:math';

class RandomService {
  int nextInt(int length) => Random.secure().nextInt(length);
}

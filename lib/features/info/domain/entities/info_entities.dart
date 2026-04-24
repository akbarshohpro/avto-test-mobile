class TrafficSign {
  final String name;
  final String imagePath;

  const TrafficSign({
    required this.name,
    required this.imagePath,
  });
}

class Fine {
  final String violation;
  final String amountKey;
  final List<String> amountArgs;

  const Fine({
    required this.violation,
    required this.amountKey,
    required this.amountArgs,
  });
}

import 'dart:math';

typedef DelayStop = ({String code, String name, int arrival, int departure});
typedef DelayReport = ({num punctuality, int averageArrival, String worst, List<DelayStop> stops});

typedef Berth = ({String number, String type});
typedef Coach = ({String code, String classCode, String className, int berths});
typedef CoachLayout = ({
  List<Coach> rake,
  Map<String, List<List<Berth>>> cabins,
  String platform,
  bool reversal,
});

typedef RouteStop = ({String code, String name, Point<double> at});
typedef RouteMap = ({List<Point<double>> line, List<RouteStop> stops});

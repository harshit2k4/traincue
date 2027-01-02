typedef Leg = ({
  String number,
  String name,
  String classes,
  String from,
  String to,
  String departure,
  String arrival,
  String date,
  int expectedDelay,
  bool delayKnown,
  String reliability,
});

typedef Transfer = ({String station, int wait, String risk});

typedef Itinerary = ({List<Leg> legs, List<Transfer> transfers, int minutes, bool recommended});

typedef Segment = ({String from, String to, List<Itinerary> options});

typedef History = ({String train, String station, int averageDelay, int onTime, int samples});

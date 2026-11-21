/// Picture cards for "My day" (DAY-1). The adult picks and orders them.
enum Activity {
  arrive,
  circleTime,
  learning,
  snack,
  play,
  outside,
  washHands,
  toilet,
  lunch,
  rest,
  story,
  art,
  music,
  speech,
  exercise,
  breakfast,
  getDressed,
  bath,
  bedtime,
  goHome,
}

/// A typical school day, used until the adult changes it.
const defaultSchedule = [
  Activity.arrive,
  Activity.circleTime,
  Activity.learning,
  Activity.snack,
  Activity.play,
  Activity.washHands,
  Activity.lunch,
  Activity.rest,
  Activity.story,
  Activity.goHome,
];

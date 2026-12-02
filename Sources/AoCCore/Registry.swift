/// Every registered day, in day order.
///
/// `Scripts/new_day.sh` inserts new entries just above the marker below.
/// The array is a plain existential collection because answers are `String`
/// and no day-specific type is needed at this level.
public let allDays: [any Day] = [
    Day01(),
    Day02(),
    Day03(),
    // new days are added here by Scripts/new_day.sh
]

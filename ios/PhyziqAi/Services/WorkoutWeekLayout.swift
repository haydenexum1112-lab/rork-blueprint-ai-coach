import Foundation

/// Maps the 7 weekday slots of a training week to either a workout or a rest
/// day, using fixed rest-day patterns so recovery is spread through the week
/// instead of being grouped at the end.
///
/// Slot 0 is the first day of the training week. Training days keep their
/// original relative order — the pattern only decides which slots are rest.
/// Patterns (T = training, R = rest), by workouts per week:
///   2 days: T R R T R R R
///   3 days: T R T R T R R
///   4 days: T T R T T R R
///   5 days: T T T R T T R
///   6 days: T T T T T T R
enum WorkoutWeekLayout {

    /// True when `slot` (0-based, 0..<7) is a training day for a plan with
    /// `trainingDayCount` workouts per week.
    static func isTrainingDay(_ slot: Int, trainingDayCount: Int) -> Bool {
        trainingDayIndex(forSlot: slot, trainingDayCount: trainingDayCount) != nil
    }

    /// The training-day index (0-based) for a week slot, or nil for a rest slot.
    static func trainingDayIndex(forSlot slot: Int, trainingDayCount: Int) -> Int? {
        guard slot >= 0, slot < 7 else { return nil }
        var seen = 0
        for candidate in 0..<7 where isTrainingSlot(candidate, trainingDayCount: trainingDayCount) {
            if candidate == slot { return seen }
            seen += 1
        }
        return nil
    }

    /// The week slot (0-based) for a training-day index, or nil when out of range.
    static func slot(forTrainingDay day: Int, trainingDayCount: Int) -> Int? {
        guard day >= 0, day < trainingDayCount else { return nil }
        var seen = 0
        for candidate in 0..<7 where isTrainingSlot(candidate, trainingDayCount: trainingDayCount) {
            if seen == day { return candidate }
            seen += 1
        }
        return nil
    }

    private static func isTrainingSlot(_ slot: Int, trainingDayCount: Int) -> Bool {
        pattern(for: trainingDayCount)[slot]
    }

    /// 7-slot T/R pattern per training-day count (slot order = week order).
    private static func pattern(for trainingDayCount: Int) -> [Bool] {
        switch max(1, min(trainingDayCount, 7)) {
        case 2: [true, false, false, true, false, false, false]   // T R R T R R R
        case 3: [true, false, true, false, true, false, false]    // T R T R T R R
        case 4: [true, true, false, true, true, false, false]     // T T R T T R R
        case 5: [true, true, true, false, true, true, false]      // T T T R T T R
        case 6: [true, true, true, true, true, true, false]       // T T T T T T R
        case 7: [true, true, true, true, true, true, true]        // T T T T T T T
        default: [true, false, false, false, false, false, false] // 1 day: T R R R R R R
        }
    }
}

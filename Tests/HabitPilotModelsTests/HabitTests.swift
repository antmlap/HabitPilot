import XCTest
@testable import HabitPilotModels

final class HabitTests: XCTestCase {
    private func incrementalHabit() -> Habit {
        Habit(name: "Stretch", description: "", notificationTime: Date(), type: .incremental, dailyTarget: 2)
    }

    func testOnlyReachingTargetIncrementsStreak() throws {
        var habit = incrementalHabit()
        habit.incrementProgress()
        XCTAssertFalse(habit.isCompletedToday())
        XCTAssertEqual(habit.streak, 0)

        habit.incrementProgress()
        XCTAssertTrue(habit.isCompletedToday())
        XCTAssertEqual(habit.streak, 1)
        let completed = try XCTUnwrap(habit.lastCompletedDate)

        habit.incrementProgress()
        XCTAssertEqual(habit.streak, 1)
        XCTAssertEqual(habit.lastCompletedDate, completed)
        XCTAssertEqual(habit.todayProgress, 2)

        habit.undoCompletedToday()
        XCTAssertEqual(habit.streak, 0)
        XCTAssertEqual(habit.todayProgress, 0)
        habit.incrementProgress()
        habit.incrementProgress()
        XCTAssertEqual(habit.streak, 1)
    }

    func testFirstTapAfterCompletedDayStartsFresh() throws {
        let now = Date()
        let yesterday = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: -1, to: now))
        var habit = Habit(
            id: UUID(), name: "Stretch", description: "", notificationTime: now, isEnabled: true,
            streak: 3, lastCompletedDate: yesterday, createdAt: yesterday, colorHex: "#007AFF",
            type: .incremental, dailyTarget: 2, todayProgress: 2
        )

        XCTAssertTrue(habit.canIncrement)
        XCTAssertFalse(habit.isAtTarget)
        XCTAssertEqual(habit.progressFraction, 0)
        habit.incrementProgress()
        XCTAssertEqual(habit.todayProgress, 1)
        XCTAssertEqual(habit.streak, 3)
        habit.incrementProgress()
        XCTAssertEqual(habit.streak, 4)
    }

    func testPartialProgressSurvivesSameDayReloadOnly() throws {
        var habit = incrementalHabit()
        habit.incrementProgress()
        let data = try JSONEncoder().encode(habit)
        let restored = try JSONDecoder().decode(Habit.self, from: data)
        XCTAssertEqual(restored.todayProgress, 1)
        var fields = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertEqual(fields["todayProgress"] as? Int, 1)
        let yesterday = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: -1, to: Date()))
        fields["progressDate"] = yesterday.timeIntervalSinceReferenceDate
        let oldData = try JSONSerialization.data(withJSONObject: fields)
        var oldHabit = try JSONDecoder().decode(Habit.self, from: oldData)
        XCTAssertEqual(oldHabit.todayProgress, 0)
        oldHabit.incrementProgress()
        XCTAssertEqual(oldHabit.todayProgress, 1)
    }

    func testLegacyRecordKeepsUndatedPartialProgress() throws {
        var fields = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(incrementalHabit())) as? [String: Any])
        fields.removeValue(forKey: "progressDate")
        fields["todayProgress"] = 1
        let restored = try JSONDecoder().decode(Habit.self, from: JSONSerialization.data(withJSONObject: fields))
        XCTAssertEqual(restored.todayProgress, 1)
    }

    func testStreakUsesCalendarDaysInsteadOfElapsedHours() throws {
        let calendar = Calendar.current
        let morning = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 6, day: 10, hour: 8)))
        var habit = incrementalHabit()
        habit.lastCompletedDate = try XCTUnwrap(calendar.date(byAdding: .hour, value: -36, to: morning))
        XCTAssertFalse(habit.isCompletionValid(on: morning))
        habit.frequency = .everyOtherDay
        XCTAssertTrue(habit.isCompletionValid(on: morning))
    }

    func testSimpleHabitCountsOnlyOneCompletion() {
        var habit = Habit(name: "Walk", description: "", notificationTime: Date())
        habit.incrementProgress()
        habit.incrementProgress()
        XCTAssertTrue(habit.isCompletedToday())
        XCTAssertEqual(habit.streak, 1)
    }
}

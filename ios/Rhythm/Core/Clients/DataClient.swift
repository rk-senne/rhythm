import Foundation
import SwiftData
import ComposableArchitecture

@DependencyClient
struct DataClient {
    var saveFocusRecord: @Sendable (FocusSessionSnapshot, Bool, String, Mood?, Bool) async throws -> Void = { _, _, _, _, _ in }
    var saveCycle: @Sendable (UUID, Int, Bool) async throws -> Void = { _, _, _ in }
    var saveJournal: @Sendable (UUID, UUID, String, Mood?) async throws -> Void = { _, _, _, _ in }
    var saveHydration: @Sendable (UUID, UUID, Int) async throws -> Void = { _, _, _ in }
    var fetchAllFocusDates: @Sendable () async throws -> [Date] = { [] }
    var fetchTodayCycles: @Sendable () async throws -> [Cycle] = { [] }
    var fetchRecentCycles: @Sendable (Int) async throws -> [Cycle] = { _ in [] }
}

extension DataClient: DependencyKey {
    static let liveValue = DataClient(
        saveFocusRecord: { snapshot, recovery, journal, mood, hydrated in
            try await DataStore.shared.saveFocusRecord(snapshot, recovery: recovery, journal: journal, mood: mood, hydrated: hydrated)
        },
        saveCycle: { id, duration, ritualCompleted in
            let cycle = Cycle(focusDuration: duration)
            cycle.id = id
            cycle.endedAt = .now
            cycle.ritualCompleted = ritualCompleted
            try await DataStore.shared.save(cycle)
        },
        saveJournal: { id, cycleId, text, mood in
            let entry = JournalEntry(cycleId: cycleId, text: text, mood: mood)
            entry.id = id
            try await DataStore.shared.save(entry)
        },
        saveHydration: { id, cycleId, amountMl in
            let log = HydrationLog(amountMl: amountMl, cycleId: cycleId)
            log.id = id
            try await DataStore.shared.save(log)
        },
        fetchAllFocusDates: { try await DataStore.shared.fetchAllFocusDates() },
        fetchTodayCycles: {
            try await DataStore.shared.fetchTodayCycles()
        },
        fetchRecentCycles: { days in
            try await DataStore.shared.fetchRecentCycles(days: days)
        }
    )
}

extension DependencyValues {
    var dataClient: DataClient {
        get { self[DataClient.self] }
        set { self[DataClient.self] = newValue }
    }
}

@ModelActor
actor DataStore {
    static let shared = DataStore(modelContainer: try! ModelContainer(for: Cycle.self, JournalEntry.self, HydrationLog.self, UserSettings.self))

    /// One transaction with stable IDs; retries cannot duplicate this session.
    func saveFocusRecord(_ snapshot: FocusSessionSnapshot, recovery: Bool, journal: String, mood: Mood?, hydrated: Bool) throws {
        let id = snapshot.id
        let descriptor = FetchDescriptor<Cycle>(predicate: #Predicate<Cycle> { $0.id == id })
        do {
            if try modelContext.fetch(descriptor).isEmpty {
                let cycle = Cycle(focusDuration: snapshot.elapsedSeconds)
                cycle.id = id
                cycle.startedAt = snapshot.startedAt
                cycle.endedAt = snapshot.endedAt
                cycle.ritualCompleted = recovery
                modelContext.insert(cycle)
                if !journal.isEmpty || mood != nil {
                    let entry = JournalEntry(cycleId: id, text: journal, mood: mood)
                    entry.id = id
                    modelContext.insert(entry)
                }
                if hydrated {
                    let log = HydrationLog(amountMl: 250, cycleId: id)
                    log.id = id
                    modelContext.insert(log)
                }
                try modelContext.save()
            }
        } catch {
            modelContext.rollback()
            throw error
        }
    }

    func save(_ model: some PersistentModel) throws {
        modelContext.insert(model)
        try modelContext.save()
    }

    func fetchAllFocusDates() throws -> [Date] {
        let predicate = #Predicate<Cycle> { $0.focusDuration > 0 }
        return try modelContext.fetch(FetchDescriptor(predicate: predicate)).map(\.startedAt)
    }

    func fetchTodayCycles() throws -> [Cycle] {
        let startOfDay = Calendar.current.startOfDay(for: .now)
        let predicate = #Predicate<Cycle> { $0.startedAt >= startOfDay }
        let descriptor = FetchDescriptor(predicate: predicate, sortBy: [SortDescriptor(\.startedAt)])
        return try modelContext.fetch(descriptor)
    }

    func fetchRecentCycles(days: Int) throws -> [Cycle] {
        let cal = Calendar.current
        let cutoff = cal.date(byAdding: .day, value: -days, to: cal.startOfDay(for: .now)) ?? .now
        let predicate = #Predicate<Cycle> { $0.startedAt >= cutoff }
        let descriptor = FetchDescriptor(predicate: predicate, sortBy: [SortDescriptor(\.startedAt)])
        return try modelContext.fetch(descriptor)
    }

    /// Applies a /sync/pull response body into the local store (upsert + delete).
    @discardableResult
    func applyPulledChanges(_ responseData: Data) throws -> Int {
        try SyncApplier.apply(pullResponseData: responseData, into: modelContext)
    }

    func loadSettings() throws -> UserSettings? {
        let descriptor = FetchDescriptor<UserSettings>()
        return try modelContext.fetch(descriptor).first
    }

    func saveSettings(_ settings: UserSettings) throws {
        // Delete existing, insert new
        let existing = try modelContext.fetch(FetchDescriptor<UserSettings>())
        existing.forEach { modelContext.delete($0) }
        modelContext.insert(settings)
        try modelContext.save()
    }
}

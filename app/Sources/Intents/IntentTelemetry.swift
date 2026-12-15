import AppIntents

extension AppIntent {
    /// Runs `operation` in a span named after the intent, logs its outcome, and flushes telemetry before returning,
    /// since the system may suspend the process as soon as the intent finishes.
    func traced<T>(_ operation: () async throws -> T) async throws -> T {
        let name = String(describing: Self.self)
        let attributes: Log.Attributes = ["app_intent.name": .string(name)]
        let log = Log(category: "intents")
        let result: Result<T, any Error>
        do {
            result = try await .success(Telemetry.withSpan("intent \(name)", attributes: attributes) { _ in
                do {
                    let value = try await operation()
                    log.info("Intent succeeded", attributes: attributes)
                    return value
                } catch {
                    log.error("Intent failed", error: error, attributes: attributes)
                    throw error
                }
            })
        } catch {
            result = .failure(error)
        }
        await Task.detached(priority: .utility) { Telemetry.flush() }.value
        return try result.get()
    }
}

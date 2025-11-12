import Foundation

#if canImport(UIKit)
import UIKit

@available(iOS 13.0, *)
public final class RealtimeClientIOS: Realtime {
    private let url: URL
    private let session: URLSession
    private var task: URLSessionWebSocketTask?
    private var seq: Int = 0
    private var heartbeatTimer: Timer?
    public weak var delegate: RealtimeDelegate?

    public init(url: URL, session: URLSession = .shared) {
        self.url = url
        self.session = session
    }

    public func connect() {
        delegate?.didChange(state: .connecting)
        task = session.webSocketTask(with: url)
        task?.resume()
        delegate?.didChange(state: .connected)
        receiveLoop()
        startHeartbeat()
    }

    public func disconnect() {
        heartbeatTimer?.invalidate()
        heartbeatTimer = nil
        task?.cancel(with: .goingAway, reason: nil)
        task = nil
        delegate?.didChange(state: .disconnected)
    }

    public func send(intent: ClientIntent) {
        do {
            let data = try JSONEncoder().encode(intent)
            task?.send(.data(data)) { _ in }
        } catch { }
    }

    private func receiveLoop() {
        task?.receive { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .failure:
                self.delegate?.didChange(state: .disconnected)
            case .success(let message):
                switch message {
                case .data(let data):
                    if let event = try? JSONDecoder().decode(ServerEvent.self, from: data) {
                        self.delegate?.didReceive(event: event)
                    }
                case .string(let str):
                    if let data = str.data(using: .utf8), let event = try? JSONDecoder().decode(ServerEvent.self, from: data) {
                        self.delegate?.didReceive(event: event)
                    }
                @unknown default: break
                }
                self.receiveLoop()
            }
        }
    }

    private func startHeartbeat() {
        heartbeatTimer?.invalidate()
        heartbeatTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.seq += 1
            self.send(intent: .heartbeat(ClientIntent.Heartbeat(seq: self.seq)))
        }
    }
}
#endif


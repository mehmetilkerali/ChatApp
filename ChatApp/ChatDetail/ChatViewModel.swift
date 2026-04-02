import FirebaseFirestore
import Combine

@MainActor
class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    private var db = Firestore.firestore()
    private var listener: ListenerRegistration?

    /*func listenToMessages() {
        listener = db.collection("messages")
            .order(by: "timeStamp")
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                if let error = error {
                    print("Firestore listen error: \(error)")
                    return
                }
                self.messages = snapshot?.documents.compactMap { doc -> ChatMessage? in
                    try? doc.data(as: ChatMessage.self)
                } ?? []
            }
    }*/

    func sendMessage(_ message: ChatMessage) {
        do {
            try db.collection("messages").addDocument(from: message)
        } catch {
            print("Firestore send error: \(error)")
        }
    }

    func stopListening() {
        listener?.remove()
    }
}

struct ChatMessage: Codable {  // Codable = Encodable + Decodable
    let senderName: String
    let text: String
    let isMyMessage: Bool
    var isRead: Bool
    let isDelivered: Bool
    let timeStamp: Date

    // Eğer Firestore tarih formatı ile uyum sorunu olursa:
    enum CodingKeys: String, CodingKey {
        case senderName
        case text
        case isMyMessage
        case isRead
        case isDelivered
        case timeStamp
    }
}

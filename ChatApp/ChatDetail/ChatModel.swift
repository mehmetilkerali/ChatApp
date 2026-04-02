import FirebaseFirestore
import Combine

struct ChatModel: Codable {
    let senderName: String
    var text: String
    let isMyMessage: Bool
    var isRead: Bool
    let isDelivered: Bool
    let timeStamp: Date
    let uid: String

    enum CodingKeys: String, CodingKey {
        case senderName
        case text
        case isMyMessage
        case isRead
        case isDelivered
        case timeStamp
        case uid
    }
}

struct ChatRoom: Identifiable, Codable {
    @DocumentID var id: String?                // chatID
    var participants: [String]
    var lastMessage: String
    var lastTimestamp: Date
}

struct Message: Identifiable, Codable {
    @DocumentID var id: String?               // messageID
    var senderID: String
    var text: String
    var isRead: [String: Bool] = [:]          // userID: Bool
    var timestamp: Date
    var createdAt: Timestamp
}

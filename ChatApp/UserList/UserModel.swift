import FirebaseFirestore
import Combine

struct User: Identifiable, Codable {
    @DocumentID var id: String?
    
    let email: String
    let profileImageUrl: String?
    let uid: String
    
    let createdAt: Date
    var lastSeen: Date
    var isOnline: Bool
    
    var pushToken: String?
    var bio: String?
    var lastMessage : ChatModel?
}

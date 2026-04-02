import FirebaseFirestore
import Combine

@MainActor
class ChatViewModel: ObservableObject {
    @Published var messages: [ChatModel] = []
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

    func sendMessage(_ message: ChatModel) {
        do {
            try db.collection("messages").addDocument(from: message)
            sendMessage(chatID: "123", text: message.text, senderID: message.senderName)
        } catch {
            print("Firestore send error: \(error)")
        }
    }
    
    func sendMessage(chatID: String, text: String, senderID: String) {
        let db = Firestore.firestore()
        let message = Message(senderID: senderID, text: text, timestamp: Date())
        
        do {
            _ = try db.collection("chats")
                .document(chatID)
                .collection("messages")
                .addDocument(from: message) { error in
                    if let error = error {
                        print("Mesaj gönderilemedi: \(error)")
                    } else {
                        print("Mesaj gönderildi")
                        // chat odasının lastMessage ve lastTimestamp güncelle
                        db.collection("chats").document(chatID).updateData([
                            "lastMessage": text,
                            "lastTimestamp": Timestamp(date: Date())
                        ])
                    }
                }
        } catch {
            print("Encode hatası: \(error)")
        }
    }

    func stopListening() {
        listener?.remove()
    }
}

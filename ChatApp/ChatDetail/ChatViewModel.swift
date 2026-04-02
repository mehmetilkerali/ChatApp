import FirebaseFirestore
import Combine
import SwiftUI

@MainActor
class ChatViewModel: ObservableObject {
    @Published var messages: [Message] = []
    @Published var isOnline : Bool = false
    @Published var draftText: String = ""
    @Published var isTyping: Bool = false
    
    private var db = Firestore.firestore()
    private var listener: ListenerRegistration?
    
    private var cancellables = Set<AnyCancellable>()
    
    init(){
        setupTypingObserver()
    }
    
    private func setupTypingObserver() {
        $draftText
            .dropFirst()
            .sink { [weak self] _ in
                guard let self = self else { return }
                
                withAnimation {
                    self.isTyping = true
                }
            }
            .store(in: &cancellables)
        
        // Debounce ile 2 saniye değişim yoksa typing false
        $draftText
            .debounce(for: .seconds(2), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self else { return }
                withAnimation {
                    self.isTyping = false
                }
            }
            .store(in: &cancellables)
    }
    
    
    func listenMessages(chatID: String){
        db.collection("chats")
            .document(chatID)
            .collection("messages")
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    print("Mesaj dinleme hatası: \(error)")
                    return
                }
                
                guard let snapshot = snapshot else { return }
                
                for change in snapshot.documentChanges {
                    if change.type == .added {
                        if let newMessage = try? change.document.data(as: Message.self) {
                            DispatchQueue.main.async {
                                self.messages.append(newMessage)
                            }
                        }
                    }
                    
                    if change.type == .modified {
                        if let updatedMessage = try? change.document.data(as: Message.self) {
                            DispatchQueue.main.async {
                                if let index = self.messages.firstIndex(where: { $0.id == updatedMessage.id }) {
                                    self.messages[index] = updatedMessage
                                }
                            }
                        }
                    }
                    
                    if change.type == .removed {
                        if let removedMessage = try? change.document.data(as: Message.self) {
                            DispatchQueue.main.async {
                                if let index = self.messages.firstIndex(where: { $0.id == removedMessage.id }) {
                                    self.messages.remove(at: index)
                                }
                            }
                        }
                    }
                }
            }
    }
    
    func fetchChatHistory(chatID: String) {
        db.collection("chats")
            .document(chatID)
            .collection("messages")
            .order(by: FirebaseKeys.ChatFields.createdAt, descending: false)
            .getDocuments { snapshot, error in
                if let error = error {
                    print("Error fetching history: \(error)")
                    return
                }
                
                guard let documents = snapshot?.documents else { return }
                
                let history = documents.compactMap { doc -> Message? in
                    try? doc.data(as: Message.self)
                }
                
                DispatchQueue.main.async {
                    self.messages = history
                }
            }
    }
    
    func listenToUserStatus(listenUserId: String) {
        db.collection("users")
            .document(listenUserId)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    print("Kullanıcı durumu dinlenirken hata oluştu: \(error.localizedDescription)")
                    return
                }
                
                guard let snapshot = snapshot, snapshot.exists else {
                    print("Belge bulunamadı")
                    return
                }
                
                do {
                    let user = try snapshot.data(as: User.self)
                    self.isOnline = user.isOnline
                } catch {
                    print("User decode hatası: \(error)")
                }
            }
    }
    
    func sendMessage(_ message: ChatModel,chatId : String) {
        do {
            try db.collection(FirebaseKeys.Collections.messages)
                .document(chatId)
                .setData(from :message)
            sendMessage(chatID: chatId, text: message.text, senderID: message.uid)
        } catch {
            print("Firestore send error: \(error)")
        }
    }
    
    func sendMessage(chatID: String, text: String, senderID: String) {
        let message = Message(senderID: senderID, text: text, timestamp: Date(),createdAt: Timestamp(date: Date()))
        
        do {
            _ = try db.collection(FirebaseKeys.Collections.chats)
                .document(chatID)
                .collection(FirebaseKeys.Collections.messages)
                .addDocument(from: message) { error in
                    if let error = error {
                        print("Mesaj gönderilemedi: \(error)")
                    } else {
                        print("Mesaj gönderildi")
                        
                        self.db.collection(FirebaseKeys.Collections.chats).document(chatID).updateData([
                            "lastMessage": text,
                            "lastTimestamp": Timestamp(date: Date())
                        ])
                    }
                }
        } catch {
            print("Encode hatası: \(error)")
        }
    }
    
    func generateChatID(user1ID: String, user2ID: String) -> String {
        let sortedIDs = [user1ID, user2ID].sorted()
        return "\(sortedIDs[0])_\(sortedIDs[1])"
    }
    
    func stopListening() {
        listener?.remove()
    }
}

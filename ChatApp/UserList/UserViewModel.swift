import FirebaseFirestore
import FirebaseDatabase
import Combine
import FirebaseAuth

@MainActor
class UserViewModel: ObservableObject {
    
    @Published var users: [User] = []
    @Published var lastMessages: [ChatModel] = []
    @Published var isLogged: Bool = false
    
    init(){
        updateMyOnlineStatus()
    }

    func updateMyOnlineStatus() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        
        let firestoreRef = Firestore.firestore().collection("users").document(uid)
        let realtimeRef = Database.database().reference().child("users/\(uid)/status")
        
        let firestoreData: [String: Any] = [
            "isOnline": true,
            "lastSeen": FieldValue.serverTimestamp()
        ]
        
        firestoreRef.setData(firestoreData, merge: true)
        
        let statusData: [String: Any] = [
            "isOnline": true,
            "lastSeen": ServerValue.timestamp()
        ]
        
        realtimeRef.setValue(statusData)
        
        realtimeRef.child("isOnline").onDisconnectSetValue(false)
        realtimeRef.child("lastSeen").onDisconnectSetValue(ServerValue.timestamp())
    }
    
    func fetchUsers() {
        let db = Firestore.firestore()
        db.collection("users")
            .order(by: "createdAt", descending: false)
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    print("Error fetching users: \(error)")
                    return
                }
                
                guard let documents = snapshot?.documents else { return }
                
                self.users = documents.compactMap { doc -> User? in
                    try? doc.data(as: User.self)
                }
                self.fetchLastMessages()
            }
    }
    
    func fetchLastMessages() {
        let db = Firestore.firestore()
        db.collection("messages")
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    print("Error fetching users: \(error)")
                    return
                }
                
                guard let documents = snapshot?.documents else { return }
                guard let currentUid = Auth.auth().currentUser?.uid else { return }

                self.lastMessages = documents
                    .filter { $0.documentID.contains(currentUid) }
                    .compactMap { doc in
                        try? doc.data(as: ChatModel.self)
                    }
            }
    }
}

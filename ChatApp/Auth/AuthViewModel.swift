import FirebaseFirestore
import Combine
import FirebaseAuth

@MainActor
class UserViewModel: ObservableObject {
    
    @Published var users: [User] = []
    @Published var isLogged: Bool = false
    
    func createUser(user : User) {
        let db = Firestore.firestore()
        
        do {
            try db.collection("users").document(user.uid).setData(from: user)
            isLogged = true
        } catch {
            print("User create error: \(error)")
        }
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
                    try? doc.data(as: User.self) // Codable kullanıyoruz
                }
            }
    }
    
    private func handleAuthError(_ error: NSError) -> String {
        if error.code == 17999 {
            // App Check kaynaklı hata mı?
            if let underlying = error.userInfo[NSUnderlyingErrorKey] as? NSError,
               (underlying.localizedDescription.contains("App Check") ||
                underlying.localizedDescription.contains("token is invalid") ||
                underlying.localizedDescription.contains("attestation")) {
                return "App Check hatası oluştu. Firebase konsolundan App Check ayarlarını kontrol edin."
            }
            return "Bilinmeyen bir hata oluştu (Code: 17999)"
        }
        
        return error.localizedDescription
    }
    
    func signIn(email: String, password: String, completion: @escaping (Bool, String?) -> Void) {
        
        guard !email.isEmpty, !password.isEmpty else {
            completion(false, "Email ve şifre boş olamaz")
            return
        }
        
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            guard let self = self else { return }
            
            if let error = error as? NSError {
                print("🔥 SignIn Error Code: \(error.code)")
                print("🔥 UserInfo: \(error.userInfo)")
                
                let errorMsg = self.handleAuthError(error)
                completion(false, errorMsg)
                return
            }
            
            guard let user = result?.user else {
                completion(false, "Giriş yapılamadı")
                return
            }
            
            print("✅ Giriş başarılı - UID: \(user.uid)")
            self.isLogged = true
            completion(true, nil)
        }
    }
    
    func signUp(email: String, password: String, completion: @escaping (Bool, String?) -> Void) {
        
        // Basit validation
        guard !email.isEmpty, !password.isEmpty else {
            completion(false, "Email ve şifre boş olamaz")
            return
        }
        
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            guard let self = self else { return }
            
            if let error = error as? NSError {
                print("🔥 SignUp Error Code: \(error.code)")
                print("🔥 UserInfo: \(error.userInfo)")   
                
                let errorMsg = self.handleAuthError(error)
                completion(false, errorMsg)
                return
            }
            
            guard let firebaseUser = result?.user else {
                completion(false, "Kullanıcı oluşturulamadı")
                return
            }
            
            print("✅ Kullanıcı başarıyla oluşturuldu - UID: \(firebaseUser.uid)")
            
            let newUser = User(
                email: email,
                profileImageUrl: "",
                uid: firebaseUser.uid,
                createdAt: Date(),
                lastSeen: Date(),
                isOnline: true
            )
            
            self.createUser(user: newUser)
            self.isLogged = true
            completion(true, nil)
        }
    }
}

import FirebaseFirestore
import Combine
import FirebaseAuth

@MainActor
class AuthViewModel: ObservableObject {
    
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
    
    private func handleAuthError(_ error: NSError) -> String {
        if error.code == 17999 {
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
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            guard let self = self else { return }
            
            if let error = error as? NSError {
                let errorMsg = self.handleAuthError(error)
                completion(false, errorMsg)
                return
            }
            
            guard let user = result?.user else {
                completion(false, "Giriş yapılamadı")
                return
            }
            
            self.isLogged = true
            completion(true, nil)
        }
    }
    
    func signUp(email: String, password: String, completion: @escaping (Bool, String?) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            guard let self = self else { return }
            
            if let error = error as? NSError {
                let errorMsg = self.handleAuthError(error)
                completion(false, errorMsg)
                return
            }
            
            guard let firebaseUser = result?.user else {
                completion(false, "Kullanıcı oluşturulamadı")
                return
            }
                        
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

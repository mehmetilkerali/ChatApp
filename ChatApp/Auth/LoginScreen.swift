import SwiftUI
import FirebaseAuth

struct LoginScreen: View {
    
    @State var mEmail = ""
    @State var mPassword = ""
    @State private var goToHome = false
    @StateObject private var userViewModel = AuthViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack{
            ZStack{
                VStack{
                    TextField("Email", text: $mEmail)
                        .padding()
                        .foregroundColor(Color.white)
                        .glassEffect(.regular)
                    
                    TextField("Password", text: $mPassword)
                        .padding()
                        .foregroundColor(Color.white)
                        .glassEffect(.regular)
                    
                    NavigationLink(destination: UserListScreen(),isActive: $goToHome) {
                        Button("Giriş Yap"){
                            
                            if mEmail.isEmpty{
                                return
                            }
                            if mPassword.isEmpty{
                                return
                            }
                            
                            userViewModel.signIn(email: mEmail, password: mPassword) { bool, error in
                                goToHome = bool
                            }
                        }.padding(16)
                            .foregroundColor(Color.white)
                            .glassEffect(.regular.interactive())
                            .frame(maxWidth: .infinity)
                    }
                    
                }.padding(.horizontal,16)
                
            }.frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.blue)
                .onAppear {
                    if Auth.auth().currentUser != nil {
                        goToHome = true
                        dismiss()
                    }
                }
        }
    }
}

#Preview {
    LoginScreen()
}

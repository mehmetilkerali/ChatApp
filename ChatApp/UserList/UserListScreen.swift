import SwiftUI

struct LoginScreen: View {
    
    @State var mUserName = ""
    @State var mEmail = ""
    @StateObject private var userViewModel = UserViewModel()
    
    var body: some View {
        
        ZStack{
            VStack{
                
                TextField("Kullanıcı adı", text: $mUserName)
                    .padding()
                    .foregroundColor(Color.white)
                    .glassEffect(.regular)
                
                
                TextField("Email", text: $mEmail)
                    .padding()
                    .foregroundColor(Color.white)
                    .glassEffect(.regular)
                
                Button("Giriş Yap"){
                    
                    if mUserName.isEmpty{
                        return
                    }
                    
                    if mEmail.isEmpty{
                        return
                    }
                    
                    let user = User(username: mUserName,
                                    email: mEmail,
                                    profileImageUrl: "",
                                    createdAt: Date.now,
                                    lastSeen: Date.now,
                                    isOnline: true)
                    
                    userViewModel.createUser(user: user)
                    
                }.padding(16)
                    .foregroundColor(Color.white)
                    .glassEffect(.regular.interactive())
                    .frame(maxWidth: .infinity)
                
                
            }.padding(.horizontal,16)
            
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.blue)
        
    }
    
}

#Preview {
    LoginScreen()
}



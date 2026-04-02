import SwiftUI
import FirebaseAuth

struct UserListScreen: View {
    
    @StateObject private var userViewModel = UserViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        
        NavigationStack{
            VStack(alignment: .leading){
                ForEach(userViewModel.users.filter { $0.uid != Auth.auth().currentUser?.uid }){ user in
                    NavigationLink{ChatDetailScreen(selectUser: user)} label: {
                        let lastMessages = userViewModel.lastMessages.first(where: { $0.uid == user.uid })
                        UserListItem(user: user,lastMessage: lastMessages)
                    }
                }
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.black)
            
        }
        .navigationTitle("Sohbetler")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.title3)
                        .fontWeight(.semibold)
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    // ayarlar vs.
                } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.title3)
                        .fontWeight(.semibold)
                }
            }
        }
        .task {
            userViewModel.fetchUsers()
        }
    }
}

struct UserListItem : View {
    @State var user: User
    @State var lastMessage: ChatModel?
    
    var body: some View {
        
        HStack{
            
            Image(systemName: "person.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)
                .foregroundColor(.white)
                .padding(8)
                .background(
                    Circle().fill(Color.blue) 
                )
            
            VStack{
                Text(user.email)
                    .font(Font.body.bold())
                    .foregroundColor(Color.white)
                
                Text(lastMessage?.text ?? "---- -----")
                    .foregroundColor(Color.white)
                
            }.frame(maxWidth: .infinity,alignment: .leading)
        }.frame(maxWidth: .infinity)
            .padding(16)
    }
}

#Preview {
    UserListScreen()
}

import SwiftUI
import FirebaseAuth

struct ChatDetailScreen: View {
    @State var showSheet = false
    @State var inputText = ""
    @State var showMessagePopup = false
    @StateObject private var chatService = ChatViewModel()
    @State private var didLoadInitialMessages = false
    @Environment(\.dismiss) private var dismiss
    
    let selectUser: User
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { scView in
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 8) {
                        ForEach(chatService.messages.indices, id: \.self) { index in
                            let message = chatService.messages[index]
                            ChatMessageItem(message: message)
                        }
                    }
                    .padding(.horizontal, 10)
                }
                .scrollDismissesKeyboard(.immediately)
                .onChange(of: chatService.messages.count) { newCountin in
                    guard let lastIndex = chatService.messages.indices.last else { return }
                    if didLoadInitialMessages {
                        withAnimation {
                            scView.scrollTo(lastIndex, anchor: .bottom)
                        }
                    } else {
                        DispatchQueue.main.async {
                            scView.scrollTo(lastIndex, anchor: .bottom)
                            didLoadInitialMessages = true
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            HStack(spacing: 10) {
                TextField("Mesaj yazın...", text: $inputText)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                    .foregroundColor(.white)
                    .accentColor(.white)
                    .scrollContentBackground(.hidden)
                    .background(
                        Capsule()
                            .fill(Color.white.opacity(0.08))
                            .overlay(
                                Capsule()
                                    .strokeBorder(Color.white.opacity(0.15), lineWidth: 1)
                            )
                    )
                    .font(.body)
                
                Button {
                    let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmed.isEmpty else { return }
                    
                    let chatId = chatService.generateChatID(
                        user1ID: Auth.auth().currentUser?.uid ?? "",
                        user2ID: selectUser.uid
                    )
                    
                    let message = ChatModel(
                        senderName: Auth.auth().currentUser?.displayName ?? "",
                        text: inputText,
                        isMyMessage: true,
                        isRead: true,
                        isDelivered: true,
                        timeStamp: Date.now,
                        uid: Auth.auth().currentUser?.uid ?? ""
                    )
                    
                    inputText = ""
                    chatService.sendMessage(message, chatId: chatId)
                } label: {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(13)
                        .background(
                            Circle()
                                .fill(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                                      ? Color.white.opacity(0.1)
                                      : Color.blue)
                        )
                }
                .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(.black)
        }
        .toolbarColorScheme(.dark, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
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
            
            ToolbarItem(placement: .principal) {
                VStack(spacing: 2) {
                    Text(selectUser.email)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    
                    if (chatService.isOnline == true){
                        HStack(spacing: 4) {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 8, height: 8)
                            
                            Text("Online")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.9))
                        }
                    }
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
            let chatId = chatService.generateChatID(
                user1ID: Auth.auth().currentUser?.uid ?? "",
                user2ID: selectUser.uid
            )
            chatService.listenMessages(chatID: chatId)
            chatService.fetchChatHistory(chatID: chatId)
            chatService.listenToUserStatus(listenUserId: selectUser.uid)
        }
        .background(.black)
    }
}

struct ChatMessageItem: View {
    
    var message: Message
    
    var body: some View {
        let isMyMessage = Auth.auth().currentUser?.uid == message.senderID
        
        HStack {
            if isMyMessage { Spacer() }
            
            Text(message.text)
                .padding()
                .background(isMyMessage ? Color.white : Color.blue)
                .foregroundColor(isMyMessage ? .black : .white)
                .cornerRadius(10)
                .frame(maxWidth: UIScreen.main.bounds.width * 0.7, alignment: isMyMessage ? .trailing : .leading)
            
            if !isMyMessage { Spacer() }
        }
        .padding(.horizontal)
    }
}

#Preview {
    ChatDetailScreen(selectUser: User(email: "mehmetali.cik@arneca.com", profileImageUrl: "", uid: "kasdşlaskd", createdAt: Date.now, lastSeen: Date.now, isOnline: true))
}

func getChatID(user1: String, user2: String) -> String {
    let sorted = [user1, user2].sorted()
    return sorted.joined(separator: "_")
}

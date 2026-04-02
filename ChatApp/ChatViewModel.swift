import SwiftUI

struct ContentView: View {
    @State var showSheet = false
    @State var inputText = ""
    @State var showMessagePopup = false
    @State var demoChatData: [ChatMessage] = [
        ChatMessage(senderName: "Ahmet", text: "Merhaba, nasılsın?", isMyMessage: false, isRead: true, isDelivered: true, timeStamp: Date().addingTimeInterval(-3600)),
        ChatMessage(senderName: "Me", text: "Selam Ahmet! İyiyim, sen nasılsın?", isMyMessage: true, isRead: true, isDelivered: true, timeStamp: Date().addingTimeInterval(-3550)),
        ChatMessage(senderName: "Ahmet", text: "Ben de iyiyim, teşekkürler. Bugün ne yaptın?", isMyMessage: false, isRead: true, isDelivered: true, timeStamp: Date().addingTimeInterval(-3500)),
        ChatMessage(senderName: "Me", text: "Evde çalıştım, biraz dinlendim.", isMyMessage: true, isRead: true, isDelivered: true, timeStamp: Date().addingTimeInterval(-3450)),
        ChatMessage(senderName: "Ahmet", text: "Güzel. Akşam planın var mı?", isMyMessage: false, isRead: true, isDelivered: true, timeStamp: Date().addingTimeInterval(-3400)),
        ChatMessage(senderName: "Me", text: "Hayır, evdeyim. Belki film izlerim.", isMyMessage: true, isRead: true, isDelivered: true, timeStamp: Date().addingTimeInterval(-3350)),
        ChatMessage(senderName: "Ahmet", text: "Hangi filmi izleyeceksin?", isMyMessage: false, isRead: true, isDelivered: true, timeStamp: Date().addingTimeInterval(-3300)),
        ChatMessage(senderName: "Me", text: "Henüz karar vermedim, önerin var mı?", isMyMessage: true, isRead: true, isDelivered: true, timeStamp: Date().addingTimeInterval(-3250)),
        ChatMessage(senderName: "Ahmet", text: "Belki bir komedi olabilir, rahatlatır.", isMyMessage: false, isRead: true, isDelivered: true, timeStamp: Date().addingTimeInterval(-3200)),
        ChatMessage(senderName: "Me", text: "Tamam, o zaman bir komedi bakarım.", isMyMessage: true, isRead: true, isDelivered: true, timeStamp: Date().addingTimeInterval(-3150)),
        ChatMessage(senderName: "Ahmet", text: "Bu arada yeni projenden bahsetmiştin, nasıl gidiyor?", isMyMessage: false, isRead: true, isDelivered: true, timeStamp: Date().addingTimeInterval(-3100)),
        ChatMessage(senderName: "Me", text: "İyi gidiyor, birkaç sorun vardı ama çözdüm.", isMyMessage: true, isRead: true, isDelivered: true, timeStamp: Date().addingTimeInterval(-3050)),
        ChatMessage(senderName: "Ahmet", text: "Harika! Başarılar dilerim.", isMyMessage: false, isRead: true, isDelivered: true, timeStamp: Date().addingTimeInterval(-3000)),
        ChatMessage(senderName: "Me", text: "Teşekkürler! Senin işler nasıl?", isMyMessage: true, isRead: true, isDelivered: true, timeStamp: Date().addingTimeInterval(-2950)),
        ChatMessage(senderName: "Ahmet", text: "Yoğun ama idare ediyoruz.", isMyMessage: false, isRead: true, isDelivered: true, timeStamp: Date().addingTimeInterval(-2900)),
        ChatMessage(senderName: "Me", text: "O zaman akşam biraz dinlenmek iyi olur.", isMyMessage: true, isRead: true, isDelivered: true, timeStamp: Date().addingTimeInterval(-2850)),
        ChatMessage(senderName: "Ahmet", text: "Evet, kesinlikle.", isMyMessage: false, isRead: true, isDelivered: true, timeStamp: Date().addingTimeInterval(-2800)),
        ChatMessage(senderName: "Me", text: "Yarın görüşelim mi?", isMyMessage: true, isRead: false, isDelivered: false, timeStamp: Date().addingTimeInterval(-2750)),
        ChatMessage(senderName: "Ahmet", text: "Olur, sabah 10 uygun mu?", isMyMessage: false, isRead: false, isDelivered: false, timeStamp: Date().addingTimeInterval(-2700)),
        ChatMessage(senderName: "Me", text: "Tamam, sabah 10'da görüşürüz.", isMyMessage: true, isRead: false, isDelivered: false, timeStamp: Date().addingTimeInterval(-2650))
    ]
    
    struct ChatMessage: Identifiable {
        let id = UUID()
        let senderName: String
        let text: String
        let isMyMessage: Bool
        var isRead: Bool
        let isDelivered: Bool
        let timeStamp: Date
    }
    
    var body: some View {
        
        VStack {
            HStack {
                Image(systemName: "chevron.left")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.black)
                    .padding(10)
                    .glassEffect(.regular.interactive())
                
                Text("Hello, world!")
                    .frame(maxWidth: .infinity)
                    .foregroundStyle(Color.white)
                    .bold()
                
                Image(systemName: "rectangle.stack")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.black)
                    .padding(10)
                    .glassEffect(.regular.interactive())
                    .onTapGesture { showSheet = true }
                    .sheet(isPresented: $showSheet) {
                        NavigationStack {
                            VStack(spacing: 20) {
                                Text("Sheet Ana Sayfa")
                                    .font(.title)
                                
                                NavigationLink("Detay Sayfasına Git") {
                                    UiDemo().navigationBarBackButtonHidden()
                                }
                                
                                Button("Sheet Kapat") {
                                    showSheet = false
                                }
                                .padding()
                                .background(.red)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                            }
                            .padding()
                            .presentationDetents([.medium, .large])
                        }
                    }
            }
            .padding()
            
            // Chat Scroll
            ScrollViewReader { scView in
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .trailing, spacing: 8) {
                        ForEach(demoChatData.indices, id: \.self) { index in
                            let message = demoChatData[index]
                            if message.isMyMessage {
                                Text(message.text)
                                    .padding()
                                    .background(Color.white)
                                    .foregroundColor(Color.black)
                                    .cornerRadius(10)
                                    .frame(maxWidth: UIScreen.main.bounds.width * 0.9, alignment:.trailing)
                                    .onLongPressGesture {
                                        showMessagePopup = true
                                    }
                                    .contextMenu {
                                        Button("Kopyala") {
                                            UIPasteboard.general.string = message.text
                                        }
                                        Button("Sil", role: .destructive) {
                                            // mesaj silme işlemi
                                        }
                                        Button("Paylaş") {
                                            
                                        }
                                    }
                            }else{
                                Text(message.text)
                                    .padding()
                                    .background(Color.green)
                                    .foregroundStyle(Color.white)
                                    .cornerRadius(10)
                                    .frame(maxWidth: UIScreen.main.bounds.width * 0.9, alignment:.leading)
                                    .onLongPressGesture {
                                        showMessagePopup = true
                                    }.contextMenu {
                                        Button("Kopyala") {
                                            UIPasteboard.general.string = message.text
                                        }
                                        Button("Sil", role: .destructive) {
                                            // mesaj silme işlemi
                                        }
                                        Button("Paylaş") {
                                            // paylaşma işlemi
                                        }
                                    }
                            }
                        }
                    }
                    .padding(.horizontal, 10)
                }.scrollDismissesKeyboard(.immediately)
                .onChange(of: demoChatData.count) { _ in
                    if let lastIndex = demoChatData.indices.last {
                        withAnimation {
                            scView.scrollTo(lastIndex, anchor: .bottom)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.gray.opacity(0.1))
            
            // Input Field
            HStack {
                TextField("Buraya yazınız", text: $inputText)
                    .padding()
                    .foregroundColor(Color.white)
                    .glassEffect(.regular.interactive())
                
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(10)
                    .glassEffect(.regular.interactive())
                    .onTapGesture {
                        let trimmed = inputText.trimmingCharacters(in: .whitespaces)
                        guard !trimmed.isEmpty else { return }
                        let message = ChatMessage(senderName: "mehmetali", text: inputText, isMyMessage: true, isRead: true, isDelivered: true, timeStamp: Date.now)
                        demoChatData.append(message)
                        inputText = ""
                    }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 10)
            .background(LinearGradient(gradient: Gradient(colors: [.black, .black]), startPoint: .top, endPoint: .bottom))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.blue)
    }
}

#Preview {
    ContentView()
}

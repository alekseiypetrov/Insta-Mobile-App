import SwiftUI

struct MessageRow: View {
    
    let message: Message
    let currentUserId: String
    
    private var isMine: Bool {
        message.senderId == currentUserId
    }
    
    var body: some View {
        HStack {
            
            if isMine {
                Spacer()
            }
            
            VStack(alignment: isMine ? .trailing : .leading,
                    spacing: 4) {
                
                Text(message.text)
                    .padding(10)
                    .background(
                        isMine
                        ? Color.blue.opacity(0.2)
                        : Color.gray.opacity(0.15)
                    )
                    .cornerRadius(12)
                
                Text(message.sentAt.toLocalDateString())
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            
            if !isMine {
                Spacer()
            }
        }
    }
}

#Preview {
    MessageRow(
        message: Message(
            id: "5",
            dialogId: "1",
            senderId: "10",
            text: "Hello",
            sentAt: "10:44"
        ),
        currentUserId: "9"
    )
}

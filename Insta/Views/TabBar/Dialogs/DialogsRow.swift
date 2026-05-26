import SwiftUI

struct DialogRow: View {
    
    let dialog: Dialog
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            
            Text(dialog.title)
                .bold()
            
            Text(dialog.lastMessage)
                .font(.body)
                .lineLimit(1)
            
            Text(dialog.lastSendMessageAt)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    DialogRow(
        dialog: Dialog(
            id: "1",
            title: "John Doe",
            lastMessage: "Привет",
            lastSendMessageAt: "10:44"
        )
    )
}


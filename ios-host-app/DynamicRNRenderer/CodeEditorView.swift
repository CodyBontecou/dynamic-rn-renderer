import SwiftUI

struct CodeEditorView: View {
    @Binding var code: String

    var body: some View {
        TextEditor(text: $code)
            .font(.system(.body, design: .monospaced))
            .foregroundColor(.white)
            .scrollContentBackground(.hidden)
            .background(Color(red: 0.12, green: 0.12, blue: 0.15))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
    }
}

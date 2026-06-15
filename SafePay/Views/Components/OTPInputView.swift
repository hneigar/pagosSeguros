import SwiftUI

struct OTPInputView: View {
    @Binding var code: String
    let digitCount: Int

    @FocusState private var isFocused: Bool

    init(code: Binding<String>, digitCount: Int = 6) {
        self._code = code
        self.digitCount = digitCount
    }

    var body: some View {
        ZStack {
            // Hidden text field that captures input
            TextField("", text: $code)
                .keyboardType(.numberPad)
                .focused($isFocused)
                .opacity(0.01)
                .frame(width: 1, height: 1)
                .onChange(of: code) { _, newValue in
                    let filtered = newValue.filter { $0.isNumber }
                    let clamped  = String(filtered.prefix(digitCount))
                    if clamped != newValue { code = clamped }
                }

            // Visual digit boxes
            HStack(spacing: 10) {
                ForEach(0..<digitCount, id: \.self) { index in
                    digitBox(at: index)
                }
            }
        }
        .onTapGesture { isFocused = true }
        .onAppear     { isFocused = true }
    }

    @ViewBuilder
    private func digitBox(at index: Int) -> some View {
        let char     = character(at: index)
        let isActive = code.count == index
        let isFilled = code.count > index

        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    isActive ? Color.spBlue : (isFilled ? Color.spBlue.opacity(0.45) : Color.spBorder),
                    lineWidth: isActive ? 2 : 1
                )

            Text(char)
                .font(.title2.bold())
                .foregroundStyle(.primary)
        }
        .frame(width: 48, height: 58)
        .animation(.easeInOut(duration: 0.15), value: isActive)
    }

    private func character(at index: Int) -> String {
        guard index < code.count else { return "" }
        let i = code.index(code.startIndex, offsetBy: index)
        return String(code[i])
    }
}

#Preview {
    @Previewable @State var code = "123"
    OTPInputView(code: $code)
        .padding()
}

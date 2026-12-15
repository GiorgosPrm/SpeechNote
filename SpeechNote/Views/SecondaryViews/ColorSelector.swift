
import SwiftUI

enum Colors: String, CaseIterable {
    case blue
    case beige
    case lightBlue
    case background
    case lightGreen

    var color: Color {
        switch self {
        case .blue:
            return Color("blue")
        case .beige:
            return Color("beige")
        case .lightBlue:
            return Color("lightBlue")
        case .background:
            return Color("backgroundColor")
        case .lightGreen:
            return Color("lightGreen")
        }
    }
}

struct ColorSelector: View {

    @Binding var colorCode: String

    var body: some View {
        HStack {
            ForEach(Colors.allCases, id: \.self) { color in
                Image(systemName: colorCode == color.rawValue
                      ? "record.circle.fill"
                      : "circle.fill")
                    .font(.title)
                    .foregroundStyle(color.color)
                    .onTapGesture {
                        colorCode = color.rawValue
                    }
            }
        }
    }
}

struct ColorSelector_Previews: PreviewProvider {
    static var previews: some View {
        ColorSelector(colorCode: .constant("beige"))
    }
}

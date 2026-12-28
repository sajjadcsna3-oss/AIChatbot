import SwiftUI

struct ToggleSwitch: View {
  @Binding var isOn: Bool
  var body: some View {
    Button {
      withAnimation(.easeInOut(duration: 0.2)) { isOn.toggle() }
    } label: {
      ZStack(alignment: isOn ? .trailing : .leading) {
        Capsule().fill(isOn ? Color.appPurple : Color.gray.opacity(0.3))
          .frame(width: 56, height: 32)
        Circle().fill(Color.white).frame(width: 26, height: 26)
          .padding(.horizontal, 3).shadow(radius: 2)
      }
    }
    .buttonStyle(.plain)
    .accessibilityLabel("Setting toggle")
    .accessibilityValue(isOn ? "On" : "Off")
    .accessibilityHint(isOn ? "Turn off" : "Turn on")
  }
}

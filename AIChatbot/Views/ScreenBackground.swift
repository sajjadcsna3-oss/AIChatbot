import SwiftUI

struct ScreenBackground: View {
  var body: some View {
    ZStack {
      Color.appBackground
      GeometryReader { geometry in
        let width = geometry.size.width
        let height = geometry.size.height
        Path { path in
          path.move(to: CGPoint(x: width * 0.52, y: 0))
          path.addLine(to: CGPoint(x: width, y: 0))
          path.addLine(to: CGPoint(x: width, y: height * 0.24))
          path.addCurve(
            to: CGPoint(x: width * 0.52, y: 0),
            control1: CGPoint(x: width * 0.76, y: height * 0.10),
            control2: CGPoint(x: width * 0.70, y: height * 0.22))
        }
        .fill(Color.appPurple.opacity(0.09))
        Path { path in
          path.move(to: CGPoint(x: width * 0.72, y: 0))
          path.addLine(to: CGPoint(x: width, y: 0))
          path.addLine(to: CGPoint(x: width, y: height * 0.15))
          path.addCurve(
            to: CGPoint(x: width * 0.72, y: 0),
            control1: CGPoint(x: width * 0.88, y: height * 0.04),
            control2: CGPoint(x: width * 0.82, y: height * 0.13))
        }
        .fill(Color.appPurpleLight.opacity(0.12))
        Path { path in
          path.move(to: CGPoint(x: 0, y: height * 0.86))
          path.addCurve(
            to: CGPoint(x: width * 0.48, y: height),
            control1: CGPoint(x: width * 0.20, y: height),
            control2: CGPoint(x: width * 0.28, y: height * 0.92))
          path.addLine(to: CGPoint(x: 0, y: height))
        }
        .fill(Color.appPurple.opacity(0.08))
      }
      .allowsHitTesting(false)
    }
    .ignoresSafeArea()
  }
}

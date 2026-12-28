import SwiftUI

enum Brand {
  static let purple = Color(red: 91 / 255, green: 66 / 255, blue: 243 / 255)
  static let deepPurple = Color(red: 66 / 255, green: 29 / 255, blue: 219 / 255)
  static let background = Color(red: 249 / 255, green: 249 / 255, blue: 255 / 255)
  static let lavender = Color(red: 238 / 255, green: 239 / 255, blue: 255 / 255)
  static let text = Color(red: 20 / 255, green: 27 / 255, blue: 43 / 255)
  static let muted = Color(red: 93 / 255, green: 101 / 255, blue: 121 / 255)
  static let gradient = LinearGradient(
    colors: [deepPurple, purple, Color(red: 111 / 255, green: 82 / 255, blue: 245 / 255)],
    startPoint: .topLeading, endPoint: .bottomTrailing)
}

struct AssetIcon: View {
  let name: String
  var size: CGFloat = 22
  var color: Color = Brand.purple
  var template: Bool = false
  var body: some View {
    Image(name).resizable().renderingMode(template ? .template : .original).scaledToFit()
      .frame(width: size, height: size)
      .clipShape(RoundedRectangle(cornerRadius: size * 0.285, style: .continuous))
      .foregroundStyle(color)
  }
}

struct BrandBadge: View {
  var size: CGFloat = 42
  var body: some View {
    Image("AppBrandIcon").resizable().scaledToFill()
      .frame(width: size, height: size).clipShape(
        RoundedRectangle(cornerRadius: size * 0.225, style: .continuous))
  }
}

struct PrimaryButton: View {
  let title: String
  var icon: String? = nil
  var height: CGFloat = 55
  var fontSize: CGFloat = 16
  var action: () -> Void
  var body: some View {
    Button(action: action) {
      HStack(spacing: 10) {
        if let icon { AssetIcon(name: icon, size: fontSize > 16 ? 20 : 18, color: .white) }
        Text(title).fontWeight(.semibold)
      }
      .font(.system(size: fontSize)).foregroundStyle(.white)
      .frame(maxWidth: .infinity).frame(height: height)
      .background(Brand.gradient, in: Capsule())
      .shadow(color: Brand.purple.opacity(0.18), radius: 12, y: 8)
    }
    .buttonStyle(.plain)
  }
}

struct SecondaryButton: View {
  let title: String
  var action: () -> Void
  var body: some View {
    Button(action: action) {
      Text(title).font(.system(size: 15, weight: .semibold)).foregroundStyle(Brand.purple)
        .frame(maxWidth: .infinity).frame(height: 52)
        .background(.white, in: Capsule())
    }.buttonStyle(.plain)
  }
}

struct Card<Content: View>: View {
  @ViewBuilder var content: Content
  var body: some View {
    content.padding(18).frame(maxWidth: .infinity, alignment: .leading)
      .background(.white, in: RoundedRectangle(cornerRadius: 22))
      .shadow(color: Brand.purple.opacity(0.035), radius: 12, y: 5)
  }
}

struct PageHeader: View {
  let title: String
  var back: (() -> Void)? = nil
  var body: some View {
    HStack(spacing: 12) {
      if let back {
        Button(action: back) {
          Image(systemName: "chevron.left").font(.system(size: 19, weight: .semibold))
            .foregroundStyle(Brand.purple).frame(width: 28)
        }
      } else {
        BrandBadge(size: 34)
      }
      Text(title).font(.system(size: 22, weight: .semibold)).foregroundStyle(Brand.text)
        .lineLimit(1).minimumScaleFactor(0.75).layoutPriority(1)
      Spacer()
      Image(systemName: "person.crop.circle.fill")
        .font(.system(size: 30))
        .foregroundStyle(Brand.purple)
        .accessibilityLabel("Profile")
    }
    .padding(.horizontal, 20).frame(height: 64)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(.white)
  }
}

struct SectionTitle: View {
  let title: String
  var trailing: String? = nil
  var body: some View {
    HStack {
      Text(title).font(.system(size: 19, weight: .semibold)).foregroundStyle(Brand.text)
      Spacer()
      if let trailing { Text(trailing).font(.system(size: 13)).foregroundStyle(Brand.muted) }
    }
  }
}

struct EmptyState: View {
  let icon: String
  let title: String
  let detail: String
  var body: some View {
    VStack(spacing: 12) {
      AssetIcon(name: icon, size: 42)
      Text(title).font(.title3.bold()).foregroundStyle(Brand.text)
      Text(detail).font(.subheadline).foregroundStyle(Brand.muted).multilineTextAlignment(.center)
    }
    .frame(maxWidth: .infinity).padding(30)
    .background(.white, in: RoundedRectangle(cornerRadius: 24))
  }
}

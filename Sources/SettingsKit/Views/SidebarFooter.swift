import SwiftUI

/// App-identity footer pinned to the bottom of the sidebar: optional logo on the
/// leading edge, app name + subtitle stacked beside it. Rendered only when an
/// app name is supplied.
struct SKSidebarFooter: View {
    let appName: String
    let appSubtitle: String?
    let logo: Image?

    var body: some View {
        HStack(spacing: 10) {
            if let logo {
                logo
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 36, height: 36)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            }
            VStack(alignment: .leading, spacing: 0) {
                Text(appName)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.primary)
                if let appSubtitle {
                    Text(appSubtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .overlay(alignment: .top) { Divider() }
        .background(.bar)
    }
}

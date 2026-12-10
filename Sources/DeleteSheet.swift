import SwiftUI

/// Branded delete confirmation that follows the app theme (not the system alert).
struct DeleteSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let job: DownloadJob

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 9) {
                Image(systemName: "trash")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(ToaColor.error)
                    .frame(width: 28, height: 28)
                    .background(ToaColor.error.opacity(0.1), in: .circle)
                Text("حذف التنزيل؟")
                    .font(TOAFont.font(15, .bold))
                    .foregroundStyle(ToaColor.textPrimary)
                Spacer()
            }

            Text(job.video.title)
                .font(TOAFont.font(11))
                .foregroundStyle(ToaColor.textSecondary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Text("الملف محفوظ على جهازك. اختر ما تريد:")
                .font(TOAFont.font(10))
                .foregroundStyle(ToaColor.textSecondary)

            VStack(spacing: 7) {
                Button {
                    model.trash(job)
                    dismiss()
                } label: {
                    Label("نقل الملف إلى سلة المهملات", systemImage: "trash")
                        .font(TOAFont.font(11.5, .semibold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 34)
                        .foregroundStyle(ToaColor.error)
                        .background(ToaColor.error.opacity(0.07), in: .rect(cornerRadius: 8))
                        .overlay { RoundedRectangle(cornerRadius: 8).strokeBorder(ToaColor.error.opacity(0.3), lineWidth: 1) }
                }
                .buttonStyle(.plain)

                Button {
                    model.remove(job)
                    dismiss()
                } label: {
                    Label("إزالة من القائمة", systemImage: "list.bullet")
                        .font(TOAFont.font(11.5))
                        .frame(maxWidth: .infinity)
                        .frame(height: 34)
                        .foregroundStyle(ToaColor.textPrimary)
                        .background(ToaColor.background.opacity(0.6), in: .rect(cornerRadius: 8))
                        .overlay { RoundedRectangle(cornerRadius: 8).strokeBorder(ToaColor.border, lineWidth: 1) }
                }
                .buttonStyle(.plain)

                Button("إلغاء") { dismiss() }
                    .buttonStyle(.plain)
                    .font(TOAFont.font(10.5))
                    .foregroundStyle(ToaColor.textSecondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 26)
            }
        }
        .padding(20)
        .frame(width: 340)
        .background(ToaColor.surface)
    }
}

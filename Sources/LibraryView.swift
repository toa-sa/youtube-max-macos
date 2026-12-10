import SwiftUI

struct LibraryView: View {
    @Environment(AppModel.self) private var model
    @State private var query = ""
    @State private var selection: UUID?
    @State private var pendingDelete: DownloadJob?

    private var items: [DownloadJob] {
        let base = model.jobs.filter { !$0.isActive }.sorted {
            ($0.finishedAt ?? $0.startedAt) > ($1.finishedAt ?? $1.startedAt)
        }
        guard !query.isEmpty else { return base }
        return base.filter {
            $0.video.title.localizedCaseInsensitiveContains(query)
                || $0.video.channel.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 10))
                    .foregroundStyle(ToaColor.textSecondary)
                TextField("بحث بالعنوان أو القناة", text: $query)
                    .textFieldStyle(.plain)
                    .font(TOAFont.font(11))
                    .frame(width: 220)
                Spacer()
                Text("\(items.count) عنصر")
                    .font(TOAFont.font(10))
                    .foregroundStyle(ToaColor.textSecondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(ToaColor.surface)
            .overlay(alignment: .bottom) {
                Rectangle().fill(ToaColor.border).frame(height: 1)
            }

            if items.isEmpty {
                emptyState
            } else {
                Table(items, selection: $selection) {
                    TableColumn("العنوان") { job in
                        HStack(spacing: 7) {
                            Text(job.video.title)
                                .font(TOAFont.font(11.5, .medium))
                                .lineLimit(1)
                            Spacer(minLength: 0)
                        }
                        .contextMenu {
                            if job.state == .finished {
                                Button("فتح") { model.open(job) }
                                Button("إظهار في Finder") { model.reveal(job) }
                            }
                            if case .failed = job.state {
                                Button("إعادة المحاولة") { model.retry(job) }
                            }
                            Divider()
                            Button("نقل الملف إلى سلة المهملات", role: .destructive) { pendingDelete = job }
                            Button("إزالة من القائمة") { model.remove(job) }
                        }
                    }
                    .width(min: 220, ideal: 360)

                    TableColumn("المنصة") { job in
                        PlatformBadge(platform: job.video.resolvedPlatform)
                    }
                    .width(70)

                    TableColumn("الصيغة") { job in
                        Text(job.profile.name)
                            .font(TOAFont.latin(9.5))
                    }
                    .width(90)

                    TableColumn("الجودة") { job in
                        Text(job.quality == .maximum ? "الأقصى" : "\(job.quality.rawValue)p")
                            .font(TOAFont.font(9.5))
                    }
                    .width(70)

                    TableColumn("الحالة") { job in
                        StateBadge(state: job.state)
                    }
                    .width(80)

                    TableColumn("التاريخ") { job in
                        Text((job.finishedAt ?? job.startedAt).toaStamp)
                            .font(TOAFont.font(9.5))
                            .foregroundStyle(ToaColor.textSecondary)
                    }
                    .width(120)

                    TableColumn("") { job in
                        Button {
                            pendingDelete = job
                        } label: {
                            Image(systemName: "trash")
                                .font(.system(size: 9.5, weight: .medium))
                                .foregroundStyle(ToaColor.error.opacity(0.9))
                        }
                        .buttonStyle(.plain)
                        .help("حذف")
                    }
                    .width(26)
                }
                .tableStyle(.inset(alternatesRowBackgrounds: true))
                .onChange(of: selection) { _, newValue in
                    model.selectedJobID = newValue
                    if newValue != nil && !model.inspectorVisible {
                        model.inspectorVisible = true
                    }
                }
                .contextMenu(forSelectionType: UUID.self) { ids in
                    if let id = ids.first, let job = items.first(where: { $0.id == id }) {
                        if job.state == .finished {
                            Button("فتح") { model.open(job) }
                            Button("إظهار في Finder") { model.reveal(job) }
                        }
                        if case .failed = job.state {
                            Button("إعادة المحاولة") { model.retry(job) }
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button {
                    model.openFolder()
                } label: {
                    Label("فتح المجلد", systemImage: "folder")
                }
                if let job = items.first(where: { $0.id == selection }) {
                    Button(role: .destructive) {
                        pendingDelete = job
                    } label: {
                        Label("حذف", systemImage: "trash")
                    }
                }
            }
        }
        .confirmationDialog("حذف التنزيل؟", isPresented: Binding(
            get: { pendingDelete != nil },
            set: { if !$0 { pendingDelete = nil } }
        ), titleVisibility: .visible, presenting: pendingDelete) { job in
            Button("نقل الملف إلى سلة المهملات", role: .destructive) { model.trash(job) }
            Button("إزالة من القائمة") { model.remove(job) }
            Button("إلغاء", role: .cancel) { }
        } message: { job in
            Text(job.video.title)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            TOASymbol(size: 56)
                .opacity(0.9)
            Text(query.isEmpty ? "لا توجد تنزيلات بعد" : "لا نتائج")
                .font(TOAFont.font(15, .bold))
                .foregroundStyle(ToaColor.textPrimary)
            Text(query.isEmpty ? "ابدأ من التنزيلات وستظهر الملفات هنا." : "جرّب كلمة أخرى.")
                .font(TOAFont.font(10.5))
                .foregroundStyle(ToaColor.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.bottom, 40)
    }
}

import SwiftData
import SwiftUI

struct RollsGridView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var accessPolicy: AccessPolicy
    @Query(sort: \FilmRoll.createdAt, order: .reverse) private var rolls: [FilmRoll]

    @State private var isShowingNewRoll = false
    @State private var rollLimitMessage: String?
    @State private var rollPendingDeletion: FilmRoll?
    @State private var deletionErrorMessage: String?

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 4)
    private let visibleSlots = 16

    var body: some View {
        ZStack {
            Color(red: 0.055, green: 0.052, blue: 0.047).ignoresSafeArea()

            ScrollView {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(0..<max(visibleSlots, rolls.count), id: \.self) { index in
                        if index < rolls.count {
                            NavigationLink {
                                RollDetailView(roll: rolls[index])
                            } label: {
                                RollCardView(roll: rolls[index])
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button(role: .destructive) {
                                    rollPendingDeletion = rolls[index]
                                } label: {
                                    Label("Delete Roll", systemImage: "trash")
                                }
                            }
                        } else {
                            Button {
                                showNewRollIfAllowed()
                            } label: {
                                EmptyRollSlotView(isLocked: rolls.count >= accessPolicy.rollLimit)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(14)
            }
        }
        .navigationTitle("Film Rolls")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showNewRollIfAllowed()
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("새 롤 만들기")
            }
        }
        .sheet(isPresented: $isShowingNewRoll) {
            NewRollSheet()
        }
        .alert("무료 모드 제한", isPresented: rollLimitAlert) {
            Button("확인") {
                rollLimitMessage = nil
            }
        } message: {
            Text(rollLimitMessage ?? "")
        }
        .confirmationDialog(
            "필름 롤을 삭제할까요?",
            isPresented: deleteConfirmationBinding,
            titleVisibility: .visible,
            presenting: rollPendingDeletion
        ) { roll in
            Button("Delete \(roll.presentationDisplayName)", role: .destructive) {
                deleteRoll(roll)
            }
            Button("Cancel", role: .cancel) {
                rollPendingDeletion = nil
            }
        } message: { roll in
            Text("롤 안의 모든 컷과 저장된 이미지 파일이 함께 삭제돼요. 개별 사진만 따로 삭제할 수는 없어요.")
        }
        .alert("삭제 실패", isPresented: deletionErrorAlert) {
            Button("확인") {
                deletionErrorMessage = nil
            }
        } message: {
            Text(deletionErrorMessage ?? "")
        }
        .task {
            await NotificationManager.requestAuthorizationIfNeeded()
            if rolls.isEmpty {
                seedStarterRoll()
            }
        }
    }

    private func seedStarterRoll() {
        guard let template = RollTemplate.catalog.first else { return }
        modelContext.insert(
            FilmRoll(
                displayName: template.displayName,
                brandName: template.brandName,
                stockName: template.stockName,
                maxFrames: template.maxFrames,
                colorHex: template.colorHex,
                accentHex: template.accentHex
            )
        )
    }

    private func showNewRollIfAllowed() {
        if rolls.count >= accessPolicy.rollLimit {
            rollLimitMessage = "무료 모드에서는 필름 롤을 2개까지 만들 수 있어요."
        } else {
            isShowingNewRoll = true
        }
    }

    private func deleteRoll(_ roll: FilmRoll) {
        do {
            let fileNames = roll.sortedPhotos.map(\.fileName)
            try PhotoFileStore().delete(fileNames: fileNames)
            modelContext.delete(roll)
            try modelContext.save()
            rollPendingDeletion = nil
        } catch {
            deletionErrorMessage = error.localizedDescription
        }
    }

    private var rollLimitAlert: Binding<Bool> {
        Binding {
            rollLimitMessage != nil
        } set: { isPresented in
            if !isPresented {
                rollLimitMessage = nil
            }
        }
    }

    private var deleteConfirmationBinding: Binding<Bool> {
        Binding {
            rollPendingDeletion != nil
        } set: { isPresented in
            if !isPresented {
                rollPendingDeletion = nil
            }
        }
    }

    private var deletionErrorAlert: Binding<Bool> {
        Binding {
            deletionErrorMessage != nil
        } set: { isPresented in
            if !isPresented {
                deletionErrorMessage = nil
            }
        }
    }
}

private struct EmptyRollSlotView: View {
    let isLocked: Bool

    var body: some View {
        VStack(spacing: 7) {
            RoundedRectangle(cornerRadius: 6)
                .strokeBorder(.white.opacity(0.16), style: StrokeStyle(lineWidth: 1, dash: [5, 5]))
                .renderRollGlass(in: RoundedRectangle(cornerRadius: 6, style: .continuous), tint: .white.opacity(0.03))
                .overlay {
                    Image(systemName: isLocked ? "lock.fill" : "plus")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white.opacity(isLocked ? 0.42 : 0.72))
                }
                .aspectRatio(0.68, contentMode: .fit)

            Text(isLocked ? "Locked" : "New")
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(.white.opacity(0.42))
                .lineLimit(1)
        }
    }
}

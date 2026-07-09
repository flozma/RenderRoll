import SwiftUI

struct RollDetailView: View {
    enum ViewMode: String, CaseIterable, Identifiable {
        case carousel = "Carousel"
        case grid = "Grid"

        var id: String { rawValue }
    }

    let roll: FilmRoll

    @State private var isShowingCamera = false
    @State private var viewMode: ViewMode = .carousel
    @State private var selectedFrame = 0

    var body: some View {
        TimelineView(.periodic(from: .now, by: 5 * 60)) { _ in
            detailContent
        }
        .navigationTitle(roll.presentationDisplayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    isShowingCamera = true
                } label: {
                    Image(systemName: "camera.fill")
                }
                .disabled(!roll.canShoot)
                .accessibilityLabel("촬영하기")
            }
        }
        .safeAreaInset(edge: .bottom) {
            bottomControls
        }
        .fullScreenCover(isPresented: $isShowingCamera) {
            CameraView(roll: roll)
        }
    }

    private var detailContent: some View {
        ZStack {
            Color(red: 0.055, green: 0.052, blue: 0.047).ignoresSafeArea()

            VStack(spacing: contentSpacing) {
                RollHeader(roll: roll)

                if roll.sortedPhotos.isEmpty {
                    emptyState
                } else if viewMode == .carousel {
                    carousel
                } else {
                    grid
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
        }
    }

    private var bottomControls: some View {
        VStack(spacing: 10) {
            if !roll.sortedPhotos.isEmpty {
                Picker("보기 방식", selection: $viewMode) {
                    ForEach(ViewMode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
            }

            Button {
                isShowingCamera = true
            } label: {
                Label("Shoot", systemImage: "camera.fill")
                    .font(.headline.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .buttonStyle(.plain)
            .foregroundStyle(roll.canShoot ? .white : .white.opacity(0.38))
            .renderRollGlass(
                in: RoundedRectangle(cornerRadius: 18, style: .continuous),
                tint: roll.canShoot ? Color(hex: roll.colorHex).opacity(0.46) : .white.opacity(0.03),
                interactive: roll.canShoot
            )
            .disabled(!roll.canShoot)
            .accessibilityLabel("Shoot")
        }
        .padding(.horizontal, 14)
        .padding(.top, 12)
        .padding(.bottom, 10)
        .renderRollGlass(
            in: RoundedRectangle(cornerRadius: 28, style: .continuous),
            tint: .white.opacity(0.04)
        )
        .padding(.horizontal, 8)
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("아직 첫 컷이 없어요", systemImage: "film")
        } description: {
            Text("셔터를 누르면 바로 확인하지 못하고, 롤의 현상 조건이 끝난 뒤에만 볼 수 있어요.")
        }
        .foregroundStyle(.white)
    }

    private var carousel: some View {
        TabView(selection: $selectedFrame) {
            ForEach(Array(roll.sortedPhotos.enumerated()), id: \.element.id) { index, photo in
                DevelopingImageView(photo: photo, progress: visibleProgress)
                    .clipShape(RoundedRectangle(cornerRadius: 7))
                    .padding(.horizontal, 4)
                    .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .automatic))
        .frame(maxWidth: .infinity)
        .aspectRatio(0.75, contentMode: .fit)
    }

    private var grid: some View {
        ScrollView {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 14), count: 3), spacing: 14) {
                ForEach(roll.sortedPhotos) { photo in
                    DevelopingImageView(photo: photo, progress: visibleProgress)
                        .aspectRatio(1, contentMode: .fill)
                        .clipShape(RoundedRectangle(cornerRadius: 5))
                }
            }
            .padding(.top, 10)
            .padding(.bottom, 150)
        }
    }

    private var contentSpacing: CGFloat {
        viewMode == .grid ? 22 : 16
    }

    private var visibleProgress: Double {
        switch roll.status {
        case .shooting:
            0
        case .developing:
            roll.developmentProgress
        case .developed:
            1
        }
    }
}

private struct RollHeader: View {
    let roll: FilmRoll

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(roll.presentationDisplayName)
                        .font(.title3.weight(.bold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(labelColor)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color(hex: roll.colorHex).opacity(0.92), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

                    Text("\(roll.framesUsed)/\(roll.maxFrames) frames")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(.white.opacity(0.62))
                }

                Spacer()

                Text(status)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(labelColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color(hex: roll.colorHex).opacity(0.92), in: Capsule())
            }

            ProgressView(value: progress)
                .tint(Color(hex: roll.colorHex))
        }
        .padding(14)
        .renderRollGlass(
            in: RoundedRectangle(cornerRadius: 24, style: .continuous),
            tint: Color(hex: roll.colorHex).opacity(0.18)
        )
        .foregroundStyle(.white)
    }

    private var status: String {
        switch roll.status {
        case .shooting:
            "SHOOT"
        case .developing:
            "DEVELOPING"
        case .developed:
            "READY"
        }
    }

    private var progress: Double {
        switch roll.status {
        case .shooting:
            Double(roll.framesUsed) / Double(max(roll.maxFrames, 1))
        case .developing:
            roll.developmentProgress
        case .developed:
            1
        }
    }

    private var labelColor: Color {
        roll.prefersDarkLabel ? .black.opacity(0.82) : .white
    }
}

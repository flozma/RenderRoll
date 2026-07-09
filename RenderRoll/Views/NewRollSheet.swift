import SwiftData
import SwiftUI

struct NewRollSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var selectedTemplate = RollTemplate.catalog[0]
    @State private var selectedPolicy: DevelopmentPolicy = .afterTwentyFourHours

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.055, green: 0.052, blue: 0.047).ignoresSafeArea()

                VStack(spacing: 20) {
                    RollPreview(template: selectedTemplate)
                        .frame(maxWidth: 180)
                        .padding(.top, 20)

                    Picker("필름", selection: $selectedTemplate) {
                        ForEach(RollTemplate.catalog) { template in
                            Text(template.displayName).tag(template)
                        }
                    }
                    .pickerStyle(.wheel)

                    Picker("현상 조건", selection: $selectedPolicy) {
                        ForEach(DevelopmentPolicy.allCases) { policy in
                            Text(policy.title).tag(policy)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    Spacer()
                }
            }
            .navigationTitle("새 필름")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("만들기") {
                        createRoll()
                    }
                }
            }
        }
    }

    private func createRoll() {
        modelContext.insert(
            FilmRoll(
                displayName: selectedTemplate.displayName,
                brandName: selectedTemplate.brandName,
                stockName: selectedTemplate.stockName,
                maxFrames: selectedTemplate.maxFrames,
                colorHex: selectedTemplate.colorHex,
                accentHex: selectedTemplate.accentHex,
                developmentPolicy: selectedPolicy
            )
        )
        dismiss()
    }
}

private struct RollPreview: View {
    let template: RollTemplate

    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color(hex: template.colorHex))
            .overlay(alignment: .top) {
                Capsule()
                    .fill(Color(hex: template.accentHex))
                    .frame(height: 18)
                    .padding(16)
            }
            .overlay {
                VStack {
                    Text(template.brandName)
                        .font(.title2.weight(.black))
                    Text(template.stockName)
                        .font(.headline.weight(.semibold))
                    Text("\(template.maxFrames) EXP")
                        .font(.caption.monospacedDigit())
                        .padding(.top, 8)
                }
                .foregroundStyle(template.prefersDarkLabel ? .black.opacity(0.78) : .white)
            }
            .aspectRatio(0.68, contentMode: .fit)
    }
}

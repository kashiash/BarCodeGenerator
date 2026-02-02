 //
//  ContentView.swift
//  BarCodeGenerator
//
//  Created by Jacek Kosiński on 02/02/2026.
//

import SwiftUI
import Combine

private let payloadFormatter: DateFormatter = {
    let f = DateFormatter()
    f.dateFormat = "yyyyMMddHHmmssSSS"
    f.locale = Locale(identifier: "en_US_POSIX")
    return f
}()

private let intervalOptions: [Double] = [0.2, 0.5, 1.0, 5.0, 10.0]

struct ContentView: View {
    @State private var barcodeType: BarcodeType = .code128
    @State private var intervalIndex: Int = 2
    @State private var currentBarcodeImage: UIImage?
    @State private var currentPayload: String = ""

    private var intervalSeconds: Double { intervalOptions[intervalIndex] }

    private var timer: Timer.TimerPublisher {
        Timer.publish(every: intervalSeconds, on: .main, in: .common)
    }

    /// Margines od krawędzi ekranu – minimalny, żeby kod był prawie od brzegu do brzegu.
    private let horizontalPadding: CGFloat = 16

    var body: some View {
        GeometryReader { geometry in
            let codeWidth = max(0, geometry.size.width - 2 * horizontalPadding)
            ScrollView {
                VStack(spacing: 20) {
                    Picker("Typ kodu", selection: $barcodeType) {
                        ForEach(BarcodeType.allCases) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.menu)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Interwał: 1 kod / \(formatInterval(intervalSeconds)) s")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        SteppedIntervalSlider(intervalIndex: $intervalIndex, steps: intervalOptions.count)
                    }

                    if let image = currentBarcodeImage {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: codeWidth)
                    } else {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(.quaternary)
                            .frame(width: codeWidth, height: 200)
                            .overlay { Text("Brak obrazu").foregroundStyle(.secondary) }
                    }

                    if !currentPayload.isEmpty {
                        Text(currentPayload)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, horizontalPadding)
                .padding(.vertical)
            }
            .id(geometry.size)
        }
        .onAppear {
            generateBarcode()
        }
        .onReceive(timer.autoconnect()) { _ in
            generateBarcode()
        }
        .id(intervalSeconds)
    }

    private func generateBarcode() {
        let now = Date()
        currentPayload = payloadFormatter.string(from: now)
        currentBarcodeImage = BarcodeImageGenerator.image(for: barcodeType, payload: currentPayload)
    }

    private func formatInterval(_ seconds: Double) -> String {
        if seconds == floor(seconds) {
            return String(Int(seconds))
        }
        return String(format: "%.1f", seconds)
    }
}

// MARK: - Stepped interval slider (0.2 / 0.5 / 1 / 5 / 10 s) z kropką w osobnym kolorze
struct SteppedIntervalSlider: View {
    @Binding var intervalIndex: Int
    let steps: Int

    var body: some View {
        IntervalSliderUIKit(
            value: Binding(
                get: { Double(intervalIndex) },
                set: { intervalIndex = min(steps - 1, max(0, Int($0.rounded()))) }
            ),
            range: 0...Double(steps - 1),
            step: 1,
            thumbColor: .systemOrange
        )
    }
}

private struct IntervalSliderUIKit: UIViewRepresentable {
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let thumbColor: UIColor

    func makeUIView(context: Context) -> UISlider {
        let slider = UISlider()
        slider.minimumValue = Float(range.lowerBound)
        slider.maximumValue = Float(range.upperBound)
        slider.value = Float(value)
        slider.thumbTintColor = thumbColor
        slider.minimumTrackTintColor = .systemGray3
        slider.maximumTrackTintColor = .systemGray5
        slider.addTarget(context.coordinator, action: #selector(Coordinator.valueChanged), for: .valueChanged)
        return slider
    }

    func updateUIView(_ uiView: UISlider, context: Context) {
        let stepped = Float(step)
        uiView.value = stepped * round(Float(value) / stepped)
        uiView.thumbTintColor = thumbColor
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject {
        let parent: IntervalSliderUIKit
        init(_ parent: IntervalSliderUIKit) { self.parent = parent }
        @objc func valueChanged(_ sender: UISlider) {
            let stepped = Float(parent.step)
            parent.value = Double(stepped * round(sender.value / stepped))
        }
    }
}

#Preview {
    ContentView()
}

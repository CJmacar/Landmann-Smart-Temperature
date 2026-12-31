import SwiftUI

struct ContentView: View {
    @StateObject private var bluetoothManager = BluetoothManager()
    @State private var isMenuOpen = false
    @State private var thresholdP1: Float = 65
    @State private var thresholdP2: Float = 65

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                GaugeView(current: bluetoothManager.temperatureP1, color: .blue, minValue: -10, maxValue: 120)
                    .frame(maxWidth: 320)
                    .aspectRatio(1, contentMode: .fit)
                    .padding(.top, 8)

                Text("Probe 2: \(Int(bluetoothManager.temperatureP2))°")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.black.opacity(0.7))
                    .cornerRadius(8)

                thresholdSlider(title: "Probe 1 alarm", value: $thresholdP1)
                thresholdSlider(title: "Probe 2 alarm", value: $thresholdP2)

                Spacer(minLength: 0)
            }
            .padding(.horizontal)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                Image("barbecue_background")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            )
            .navigationTitle("Landmann Temp")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: {
                        bluetoothManager.scanForPeripherals()
                        isMenuOpen.toggle()
                    }) {
                        Image(systemName: "ellipsis.circle")
                            .font(.title2)
                    }
                    .accessibilityLabel("Select thermometer")
                }
            }
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarBackground(Color.black.opacity(0.55), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(isPresented: $isMenuOpen) {
                DeviceSelectionView(bluetoothManager: bluetoothManager, isMenuOpen: $isMenuOpen)
            }
            .onChange(of: bluetoothManager.temperatureP1) { _, _ in
                bluetoothManager.updateThreshold()
            }
            .onChange(of: bluetoothManager.temperatureP2) { _, _ in
                bluetoothManager.updateThreshold()
            }
        }
    }

    private func thresholdSlider(title: String, value: Binding<Float>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.white)
            HStack {
                Slider(value: value, in: 0...100, step: 1)
                Text("\(Int(value.wrappedValue))°")
                    .foregroundColor(.white)
                    .frame(minWidth: 44)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(Color.black.opacity(0.7))
                    .cornerRadius(5)
            }
        }
        .padding(10)
        .background(Color.black.opacity(0.35))
        .cornerRadius(10)
    }
}

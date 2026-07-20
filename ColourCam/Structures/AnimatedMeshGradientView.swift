//
//  AnimatedMeshGradientView.swift
//  ColourCam
//
//  Created by Jarrod Norwell on 29/5/2026.
//

import SwiftUI

struct AnimatedMeshGradientView : View {
    var meshGradientColorsModel: MeshGradientColorsModel
    
    @State private var meshDimension: Int = 3
    
    public init(meshGradientColorsModel: MeshGradientColorsModel) {
        self.meshGradientColorsModel = meshGradientColorsModel
    }
    
    public var body: some View {
        TimelineView(.animation) { timeline in
            MeshGradient(
                width: meshDimension,
                height: meshDimension,
                locations: .points(animatedPoints(for: timeline.date.timeIntervalSince1970)),
                colors: .colors(animatedColours(for: timeline.date.timeIntervalSince1970)),
                background: .clear,
                smoothsColors: true
            )
            .background(Color.clear)
            .clipShape(ConcentricRectangle())
        }
        /*
        .onChange(of: meshGradientColorsModel.colours.count) {
            let required =
                max(
                    3,
                    Int(
                        ceil(
                            sqrt(
                                Double(meshGradientColorsModel.colours.count)
                            )
                        )
                    )
                )

            if required > meshDimension {
                meshDimension = required
            }
        }
         */
        .ignoresSafeArea()
    }
    
    private func animatedPoints(
        for time: TimeInterval
    ) -> [SIMD2<Float>] {

        let t = Float(time)
        
        let totalPoints = meshDimension * meshDimension
        let width = meshDimension
        let height = meshDimension

        return (0..<totalPoints).map { index in

            let row = index / width
            let column = index % width

            let baseX =
                Float(column) / Float(width - 1)

            let baseY =
                Float(row) / Float(height - 1)

            // Only animate interior points heavily
            let isEdge =
                row == 0 ||
                row == height - 1 ||
                column == 0 ||
                column == width - 1

            // Slight edge movement
            let edgeAmplitude: Float = 0.1 // 0.03

            // Strong interior movement
            let interiorAmplitude: Float = 0.29 // 0.22

            let amplitude =
                isEdge
                ? edgeAmplitude
                : interiorAmplitude

            let phase = Float(index) * 1.37

            // Layer multiple wave frequencies
            let x =
                baseX +
                sin(t * 1.8 + phase) * amplitude +
                cos(t * 0.9 + phase * 1.7) * amplitude * 0.45 +
                sin(t * 3.2 + phase * 0.4) * amplitude * 0.2

            let y =
                baseY +
                cos(t * 1.5 + phase * 1.2) * amplitude +
                sin(t * 1.1 + phase * 0.8) * amplitude * 0.4 +
                cos(t * 2.8 + phase * 0.3) * amplitude * 0.2

            return SIMD2<Float>(
                clamp(x, min: 0, max: 1),
                clamp(y, min: 0, max: 1)
            )
        }
    }
    
    private func expandedColours() -> [Color] {

        guard !meshGradientColorsModel.colours.isEmpty else {
                return Array(
                    repeating: .clear,
                    count: meshDimension * meshDimension
                )
            }

            // Repeat colours to fill mesh
            return (0..<meshDimension * meshDimension).map {
                meshGradientColorsModel.colours[$0 % meshGradientColorsModel.colours.count]
            }
        }
    
    private func animatedColours(
        for time: TimeInterval
    ) -> [Color] {

        let expanded = expandedColours()

        return expanded.enumerated().map {
            index,
            colour in

            let phase = Double(index)

            let amount =
                sin(time * 1.4 + phase * 0.3) * 0.12 +
                cos(time * 0.7 + phase * 1.1) * 0.05

            return shift(
                colour: colour,
                by: amount
            )
        }
    }
    
    // MARK: - Hue Shift
    
    private func shift(
        colour: Color,
        by amount: Double
    ) -> Color {
        
        var hue: CGFloat = 0
        var saturation: CGFloat = 0
        var brightness: CGFloat = 0
        var alpha: CGFloat = 0
        
        UIColor(colour).getHue(
            &hue,
            saturation: &saturation,
            brightness: &brightness,
            alpha: &alpha
        )
        
        hue += amount
        hue = hue.truncatingRemainder(
            dividingBy: 1.0
        )
        
        if hue < 0 {
            hue += 1
        }
        
        return Color(
            hue: hue,
            saturation: saturation,
            brightness: brightness,
            opacity: alpha
        )
    }
    
    // MARK: - Helpers
    
    private func clamp(
        _ value: Float,
        min: Float,
        max: Float
    ) -> Float {
        Swift.max(
            min,
            Swift.min(max, value)
        )
    }
}

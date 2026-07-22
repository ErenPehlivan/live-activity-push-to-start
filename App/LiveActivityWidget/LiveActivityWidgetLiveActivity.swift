//
//  LiveActivityWidgetLiveActivity.swift
//  LiveActivityWidget
//
//  Created by Eren Pehlivan on 21.07.2026.
//

import ActivityKit
import SwiftUI
import WidgetKit

struct LiveActivityWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: LiveActivityAttributes.self) { context in
            TransitLockScreenView(
                lineName: context.attributes.lineName,
                stops: context.attributes.stops,
                currentStopIndex: context.state.currentStopIndex,
                progressToNextStop: context.state.progressToNextStop,
                estimatedMinutes: context.state.estimatedMinutes
            )
            .activityBackgroundTint(.black)
            .activitySystemActionForegroundColor(.white)

        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 6) {
                        Image(systemName: "tram.fill")
                            .font(.system(size: 17, weight: .regular))
                            .frame(width: 20)

                        Text(context.attributes.lineName)
                            .font(.system(size: 13, weight: .regular))
                            .lineLimit(1)
                    }
                    .foregroundStyle(Color.lightGreen)
                    .padding(.leading, 4)
                }

                DynamicIslandExpandedRegion(.trailing) {
                    HStack {
                        Text("\(context.state.estimatedMinutes) min")
                            .font(.system(size: 13, weight: .semibold))
                            .monospacedDigit()
                            .lineLimit(1)
                    }
                    .frame(maxHeight: .infinity, alignment: .center)
                    .foregroundStyle(Color.lightGreen)
                    .padding(.trailing, 4)
                }
                
                DynamicIslandExpandedRegion(.bottom) {
                    TransitProgressView(
                        stops: context.attributes.stops,
                        currentStopIndex: context.state.currentStopIndex,
                        progressToNextStop: context.state.progressToNextStop
                    )
                    .padding(.horizontal, 4)
                    .padding(.top, 6)
                    
                }

            } compactLeading: {
                Image(systemName: "tram.fill")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(Color.limeGreen)

            } compactTrailing: {
                Text("\(context.state.estimatedMinutes) min")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(Color.limeGreen)
                    .monospacedDigit()

            }minimal: {
                Text("\(context.state.estimatedMinutes) min")
                    .font(.system(size: 11, weight: .regular))
                    .monospacedDigit()
                    .lineLimit(1)
                    .foregroundStyle(Color.limeGreen)
                    
                    
            }
            .keylineTint(Color.limeGreen)
        }
    }
}


// MARK: - Lock Screen

private struct TransitLockScreenView: View {
    let lineName: String
    let stops: [String]
    let currentStopIndex: Int
    let progressToNextStop: Double
    let estimatedMinutes: Int

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "tram.fill")
                    .font(.title3)

                Text(lineName)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .lineLimit(1)

                Spacer(minLength: 8)

                Text("\(estimatedMinutes) min")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .lineLimit(1)
            }
            .foregroundStyle(Color.limeGreen)

            TransitProgressView(
                stops: stops,
                currentStopIndex: currentStopIndex,
                progressToNextStop: progressToNextStop
            )
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        
    }
}


// MARK: - Transit Progress

private struct TransitProgressView: View {
    let stops: [String]
    let currentStopIndex: Int
    let progressToNextStop: Double

    private let progressBarHeight: CGFloat = 12
    private let stationSize: CGFloat = 16
    private let markerSize: CGFloat = 18
    private let labelHeight: CGFloat = 20

    private var visibleStops: [String] {
        Array(stops.prefix(4))
    }

    private var horizontalInset: CGFloat {
        max(stationSize, markerSize) / 2
    }

    private var clampedStopIndex: Int {
        guard !visibleStops.isEmpty else {
            return 0
        }

        return min(max(currentStopIndex, 0), visibleStops.count - 1)
    }

    private var clampedSegmentProgress: Double {
        min(max(progressToNextStop, 0), 1)
    }

    private var totalProgress: Double {
        guard visibleStops.count > 1 else {
            return 0
        }

        if clampedStopIndex >= visibleStops.count - 1 {
            return 1
        }

        return (Double(clampedStopIndex) + clampedSegmentProgress) / Double(visibleStops.count - 1)
    }

    var body: some View {
        VStack(spacing: 7) {
            progressTrack
            stationLabels
        }
    }

    private var progressTrack: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let availableWidth = max(width - (horizontalInset * 2), 0)
            let markerX = horizontalInset + availableWidth * totalProgress
            let centerY = geometry.size.height / 2

            ZStack {
                Capsule()
                    .fill(Color.darkGreen)
                    .frame(width: availableWidth, height: progressBarHeight)
                    .position(x: width / 2, y: centerY)

                Capsule()
                    .fill(Color.limeGreen)
                    .frame(width: max(markerX - horizontalInset, 0), height: progressBarHeight)
                    .position(x: horizontalInset + max(markerX - horizontalInset, 0) / 2, y: centerY)

                ForEach(visibleStops.indices, id: \.self) { index in
                    Circle()
                        .fill(.black)
                        .overlay {
                            Circle()
                                .stroke(Color.limeGreen, lineWidth: 2)
                        }
                        .frame(width: stationSize, height: stationSize)
                        .position(x: stopPosition(index: index, width: width), y: centerY)
                }

                Circle()
                    .fill(.white)
                    .overlay {
                        Circle()
                            .stroke(Color.limeGreen, lineWidth: 2)
                    }
                    .frame(width: markerSize, height: markerSize)
                    .shadow(color: .black.opacity(0.4), radius: 2, x: 0, y: 1)
                    .position(x: markerX, y: centerY)
            }
        }
        .frame(height: markerSize)
    }

    private var stationLabels: some View {
        GeometryReader { geometry in
            ZStack {
                ForEach(visibleStops.indices, id: \.self) { index in
                    stationLabel(
                        visibleStops[index],
                        index: index
                    )
                    .frame(
                        maxWidth: .infinity,
                        alignment: labelAlignment(for: index)
                    )
                    .offset(
                        x: labelOffset(
                            for: index,
                            width: geometry.size.width
                        )
                    )
                }
            }
        }
        .padding(.horizontal, 3)
        .frame(height: labelHeight)
    }

    private func labelAlignment(for index: Int) -> Alignment {
        if index == 0 {
            return .leading
        }

        if index == visibleStops.count - 1 {
            return .trailing
        }

        return .center
    }

    private func labelOffset(for index: Int, width: CGFloat) -> CGFloat {
        guard index > 0, index < visibleStops.count - 1 else {
            return 0
        }

        return stopPosition(index: index, width: width) - width / 2
    }

    private func stationLabel(_ title: String, index: Int ) -> some View {
        Text(title)
            .font(.caption2)
            .fontWeight(index == clampedStopIndex ? .semibold : .regular)
            .foregroundStyle(index <= clampedStopIndex ? Color.limeGreen : Color.limeGreen.opacity(0.55))
            .lineLimit(1)
            .minimumScaleFactor(0.65)
    }

    private func stopPosition(index: Int, width: CGFloat) -> CGFloat {
        guard visibleStops.count > 1 else {
            return width / 2
        }

        let availableWidth = max(width - horizontalInset * 2, 0)
        let fraction = CGFloat(index) / CGFloat(visibleStops.count - 1)
        return horizontalInset + availableWidth * fraction
    }
}




// MARK: - Preview Data

private enum PreviewData {
    static let attributes = LiveActivityAttributes(
        lineName: "Yamanote",
        stops: ["Shinjuku", "Shibuya", "Harajuku", "Tokyo"]
    )

    static let state = LiveActivityAttributes.ContentState(
        currentStopIndex: 1,
        progressToNextStop: 0.6,
        estimatedMinutes: 4
    )
}

// MARK: - Expanded

#Preview("Dynamic Island Expanded", as: .dynamicIsland(.expanded), using: PreviewData.attributes) {
    LiveActivityWidgetLiveActivity()
} contentStates: {
    PreviewData.state
}

// MARK: - Compact

#Preview("Dynamic Island Compact", as: .dynamicIsland(.compact), using: PreviewData.attributes) {
    LiveActivityWidgetLiveActivity()
} contentStates: {
    PreviewData.state
}

// MARK: - Minimal

#Preview("Dynamic Island Minimal", as: .dynamicIsland(.minimal), using: PreviewData.attributes) {
    LiveActivityWidgetLiveActivity()
} contentStates: {
    PreviewData.state
}

// MARK: - Lock Screen

#Preview("Lock Screen", as: .content, using: PreviewData.attributes) {
    LiveActivityWidgetLiveActivity()
} contentStates: {
    PreviewData.state
}

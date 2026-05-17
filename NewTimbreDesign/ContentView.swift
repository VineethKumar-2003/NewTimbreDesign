//
//  ContentView.swift
//  NewTimbreDesign
//
//  Created by Vineeth Kumar G on 08/05/26.
//

import SwiftUI

struct ContentView: View {
    var aspectRatio: CGFloat = 9.0 / 16.0
    @State private var showOptions = true
    @State private var isPlaying = false
    @State private var activeTool: String? = nil
    @Environment(\.colorScheme) private var colorScheme

    private var showOverlay: Bool { !isPlaying && activeTool == nil }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ThemeManager.colors(for: colorScheme).backgroundPrimary.ignoresSafeArea()

                VStack(spacing: 0) {
                    VideoPlayerPlaceholder(
                        screen: CGSize(
                            width: geo.size.width,
                            height: activeTool != nil ? geo.size.height * 0.52 : geo.size.height
                        ),
                        aspectRatio: aspectRatio
                    )
                    .frame(maxHeight: activeTool != nil ? geo.size.height * 0.52 : .infinity)
                    .animation(.spring(response: 0.45, dampingFraction: 0.85), value: activeTool != nil)

                    if activeTool == "Trim" {
                        TrimTimeline(duration: 17)
                            .padding(.horizontal, 16)
                            .padding(.bottom, 20)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }

                backButton
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.leading, 10)
                    .padding(.top, 10)

                if showOverlay {
                    rightColumn
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                        .padding(.top, 10)
                        .transition(.opacity.combined(with: .scale(scale: 0.92, anchor: .topTrailing)))
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Back Button

    private var backButton: some View {
        Button { } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 46, height: 46)
                .background {
                    Circle()
                        .fill(ThemeManager.colors(for: colorScheme).surfaceElevated)
                }
        }
    }

    // MARK: - Right Column (checkmark + capsule)

    private var rightColumn: some View {
        VStack(spacing: 12) {
            checkmarkButton
            if showOptions {
                ToolsCapsule(onToolSelected: { name in
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                        activeTool = (activeTool == name) ? nil : name
                    }
                })
                .transition(
                    .opacity.combined(with: .scale(scale: 0.92, anchor: .top))
                )
            }
        }
    }

    private var checkmarkButton: some View {
        Button {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
                showOptions.toggle()
            }
        } label: {
            Image(systemName: "checkmark")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 46, height: 46)
                .background {
                    Circle()
                        .fill(.green)
                }
        }
    }
}

// MARK: - Video Player

struct VideoPlayerPlaceholder: View {
    let screen: CGSize
    var aspectRatio: CGFloat = 9.0 / 16.0   // width ÷ height
    @Environment(\.colorScheme) private var colorScheme

    private var size: CGSize {
        // Fit-in-box: fill screen width, clamp if taller than screen height
        let hFromW = screen.width / aspectRatio
        if hFromW <= screen.height {
            return CGSize(width: screen.width, height: hFromW)
        }
        return CGSize(width: screen.height * aspectRatio, height: screen.height)
    }

    var body: some View {
        let theme = ThemeManager.colors(for: colorScheme)
        RoundedRectangle(cornerRadius: 20)
            .fill(theme.surfacePrimary)
            .frame(width: size.width, height: size.height)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(theme.surfaceStroke, lineWidth: 1)
            )
            .overlay(
                Image(systemName: "play.fill")
                    .font(.system(size: 40, weight: .medium))
                    .foregroundStyle(.white.opacity(0.25))
            )
            .animation(.spring(response: 0.38, dampingFraction: 0.82), value: aspectRatio)
    }
}

// MARK: - Tools Capsule

private struct ToolItem: Identifiable {
    let id = UUID()
    let icon: String
    let label: String?

    init(icon: String, label: String? = nil) {
        self.icon = icon
        self.label = label
    }
}

private let primaryTools: [ToolItem] = [
    .init(icon: "scissors",                    label: "Trim"),
    .init(icon: "arrow.triangle.2.circlepath", label: "Convert"),
    .init(icon: "link",                        label: "Join"),
    .init(icon: "rectangle.split.2x1",         label: "Split"),
    .init(icon: "speedometer",                 label: "Speed"),
    .init(icon: "speaker.slash.fill",          label: "Mute"),
]

private let expandedFeaturedTools: [ToolItem] = [
    .init(icon: "speaker.wave.2",                      label: "Volume"),
    .init(icon: "arrow.up.left.and.arrow.down.right",  label: "Resize"),
]

private let moreTools: [ToolItem] = [
    .init(icon: "eye.slash",                           label: "Omit"),
    .init(icon: "signature",                           label: "Watermark"),
    .init(icon: "arrow.left.and.right.righttriangle.left.righttriangle.right", label: "Mirror"),
    .init(icon: "rotate.right",                        label: "Rotate"),
    .init(icon: "camera.on.rectangle",                 label: "Extract Frame"),
    .init(icon: "livephoto",                           label: "Create GIF"),
]

struct ToolsCapsule: View {
    var onToolSelected: (String) -> Void = { _ in }
    @State private var isExpanded = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    ForEach(primaryTools) { tool in
                        Button { onToolSelected(tool.label ?? "") } label: {
                            ToolButton(icon: tool.icon, label: tool.label)
                        }
                        .buttonStyle(.plain)
                    }

                    if isExpanded {
                        Rectangle()
                            .fill(.white.opacity(0.2))
                            .frame(width: 24, height: 0.5)
                            .transition(.opacity)

                        ForEach(expandedFeaturedTools) { tool in
                            Button { onToolSelected(tool.label ?? "") } label: {
                                ToolButton(icon: tool.icon, label: tool.label)
                            }
                            .buttonStyle(.plain)
                            .transition(.opacity.combined(with: .scale(scale: 0.82, anchor: .top)))
                        }

                        ForEach(moreTools) { tool in
                            Button { onToolSelected(tool.label ?? "") } label: {
                                ToolButton(icon: tool.icon, label: tool.label)
                            }
                            .buttonStyle(.plain)
                            .transition(.opacity.combined(with: .scale(scale: 0.82, anchor: .top)))
                        }
                    }
                }
                .padding(.top, 22)
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
            .scrollDisabled(!isExpanded)
            .frame(maxHeight: isExpanded ? 460 : nil)

            Rectangle()
                .fill(.white.opacity(0.15))
                .frame(height: 0.5)
                .padding(.horizontal, 8)

            Button {
                withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
                    isExpanded.toggle()
                }
            } label: {
                Image(systemName: "chevron.down")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.6))
                    .rotationEffect(.degrees(isExpanded ? 180 : 0))
                    .animation(.spring(response: 0.42, dampingFraction: 0.82), value: isExpanded)
                    .frame(width: 50, height: 30)
            }
            .padding(.bottom, 8)
        }
        .fixedSize(horizontal: true, vertical: true)
        .background {
            Capsule()
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
        }
    }
}

struct ToolButton: View {
    let icon: String
    let label: String?

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
            if let label {
                Text(label)
                    .font(.system(size: 12, weight: .semibold))
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                    .multilineTextAlignment(.center)
            }
        }
        .foregroundStyle(.white)
        .frame(width: 40)
    }
}

// MARK: - Trim Timeline

struct TrimTimeline: View {
    let duration: Double

    @State  private var committedTime: Double = 1.0
    @GestureState private var liveDrag: CGFloat = 0
    @State  private var committedZoom: CGFloat = 1.0
    @GestureState private var zoomDelta: CGFloat = 1.0

    private var activeZoom: CGFloat  { max(1, min(6, committedZoom * zoomDelta)) }
    private var segmentWidth: CGFloat { 60 * activeZoom }
    private var segmentCount: Int    { max(1, Int(ceil(duration))) }
    private var totalWidth: CGFloat  { segmentWidth * CGFloat(segmentCount) }

    private var currentTime: Double {
        let delta = -Double(liveDrag) / Double(segmentWidth)
        return max(0, min(duration, committedTime + delta))
    }

    private func filmOffset(containerWidth: CGFloat) -> CGFloat {
        containerWidth / 2 - CGFloat(currentTime / duration) * totalWidth
    }

    private var scrubGesture: some Gesture {
        DragGesture(minimumDistance: 1)
            .updating($liveDrag) { value, state, _ in
                state = value.translation.width
            }
            .onEnded { value in
                let delta = -Double(value.translation.width) / Double(segmentWidth)
                committedTime = max(0, min(duration, committedTime + delta))
            }
    }

    private var zoomGesture: some Gesture {
        MagnificationGesture()
            .updating($zoomDelta) { value, state, _ in
                state = value
            }
            .onEnded { value in
                committedZoom = max(1, min(6, committedZoom * value))
            }
    }

    var body: some View {
        VStack(spacing: 12) {
            playControls

            GeometryReader { geo in
                ZStack {
                    HStack(spacing: 2) {
                        ForEach(0..<segmentCount, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 3)
                                .fill(Color(white: 0.22))
                                .frame(width: segmentWidth - 2, height: 64)
                        }
                    }
                    .offset(x: filmOffset(containerWidth: geo.size.width))
                    .gesture(scrubGesture)
                    .simultaneousGesture(zoomGesture)

                    playhead
                }
            }
            .frame(height: 64)
            .clipped()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 14)
        .background {
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
        }
    }

    private var playControls: some View {
        HStack(spacing: 10) {
            Button { } label: {
                Image(systemName: "play.fill")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white)
            }
            Text(timeString(currentTime) + " / " + timeString(duration))
                .font(.system(size: 14, weight: .medium, design: .monospaced))
                .foregroundStyle(.white)
            Spacer()
        }
    }

    private var playhead: some View {
        VStack(spacing: 0) {
            InvertedTriangle()
                .fill(.white)
                .frame(width: 10, height: 7)
            Rectangle()
                .fill(.white)
                .frame(width: 2, height: 64)
        }
        .allowsHitTesting(false)
    }

    private func timeString(_ t: Double) -> String {
        String(format: "%d:%02d", Int(t) / 60, Int(t) % 60)
    }
}

// MARK: - Inverted Triangle Shape

private struct InvertedTriangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

#Preview("Vertical 4K")      { ContentView(aspectRatio: 9.0/16.0) }
#Preview("Horizontal 4K")    { ContentView(aspectRatio: 16.0/9.0) }
#Preview("Laptop 1080p")     { ContentView(aspectRatio: 1920.0/1080.0) }
#Preview("Screen Recording") { ContentView(aspectRatio: 9.0/19.5) }
#Preview("Trim Timeline")    { TrimTimeline(duration: 17).padding().background(.black) }

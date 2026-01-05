//
//  PremiumGraphicsEngine.swift
//  diabete- care
//
//  Advanced graphics engine using Metal shaders, Core Animation,
//  and enhanced Core Haptics for Bevel-level premium experience
//
//  Features:
//  1. Metal Aurora Shader - GPU-accelerated aurora effect for glucose cards
//  2. Core Animation Stress Gauge - Smooth needle with spring physics
//  3. Enhanced Core Haptics - Comprehensive haptic feedback patterns
//

import SwiftUI
import MetalKit
import QuartzCore
import CoreHaptics
import UIKit

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: METAL AURORA SHADER VIEW
// MARK: ═══════════════════════════════════════════════════════════════

/// Metal-based aurora effect for glucose visualization
/// GPU-accelerated smooth color flow animation
struct MetalAuroraView: UIViewRepresentable {
    let glucoseValue: Int
    let isAnimating: Bool

    func makeUIView(context: Context) -> MTKView {
        let mtkView = MTKView()
        mtkView.device = MTLCreateSystemDefaultDevice()
        mtkView.delegate = context.coordinator
        mtkView.preferredFramesPerSecond = 60
        mtkView.enableSetNeedsDisplay = false
        mtkView.isPaused = !isAnimating
        mtkView.framebufferOnly = false
        mtkView.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
        mtkView.isOpaque = false
        mtkView.backgroundColor = .clear
        return mtkView
    }

    func updateUIView(_ uiView: MTKView, context: Context) {
        context.coordinator.glucoseValue = glucoseValue
        uiView.isPaused = !isAnimating
    }

    func makeCoordinator() -> AuroraMetalCoordinator {
        AuroraMetalCoordinator(glucoseValue: glucoseValue)
    }
}

class AuroraMetalCoordinator: NSObject, MTKViewDelegate {
    var glucoseValue: Int
    private var device: MTLDevice?
    private var commandQueue: MTLCommandQueue?
    private var pipelineState: MTLRenderPipelineState?
    private var startTime: CFAbsoluteTime = CFAbsoluteTimeGetCurrent()
    private var vertexBuffer: MTLBuffer?

    init(glucoseValue: Int) {
        self.glucoseValue = glucoseValue
        super.init()
        setupMetal()
    }

    private func setupMetal() {
        guard let device = MTLCreateSystemDefaultDevice() else { return }
        self.device = device
        self.commandQueue = device.makeCommandQueue()

        // Create shader library
        let shaderSource = """
        #include <metal_stdlib>
        using namespace metal;

        struct VertexIn {
            float2 position [[attribute(0)]];
            float2 texCoord [[attribute(1)]];
        };

        struct VertexOut {
            float4 position [[position]];
            float2 texCoord;
        };

        struct Uniforms {
            float time;
            float glucoseNormalized;
            float2 resolution;
        };

        vertex VertexOut vertexShader(uint vertexID [[vertex_id]],
                                       constant float2 *vertices [[buffer(0)]]) {
            VertexOut out;
            float2 pos = vertices[vertexID];
            out.position = float4(pos, 0.0, 1.0);
            out.texCoord = (pos + 1.0) * 0.5;
            return out;
        }

        // Noise functions for aurora effect
        float hash(float2 p) {
            return fract(sin(dot(p, float2(127.1, 311.7))) * 43758.5453);
        }

        float noise(float2 p) {
            float2 i = floor(p);
            float2 f = fract(p);
            f = f * f * (3.0 - 2.0 * f);

            float a = hash(i);
            float b = hash(i + float2(1.0, 0.0));
            float c = hash(i + float2(0.0, 1.0));
            float d = hash(i + float2(1.0, 1.0));

            return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
        }

        float fbm(float2 p, int octaves) {
            float value = 0.0;
            float amplitude = 0.5;
            float frequency = 1.0;

            for (int i = 0; i < octaves; i++) {
                value += amplitude * noise(p * frequency);
                amplitude *= 0.5;
                frequency *= 2.0;
            }
            return value;
        }

        fragment float4 fragmentShader(VertexOut in [[stage_in]],
                                        constant Uniforms &uniforms [[buffer(0)]]) {
            float2 uv = in.texCoord;
            float2 center = float2(0.5, 0.5);
            float dist = distance(uv, center);

            // Time-based animation
            float t = uniforms.time * 0.3;

            // Aurora color based on glucose
            float3 lowColor = float3(0.95, 0.35, 0.35);   // Red for low
            float3 normalColor = float3(0.2, 0.78, 0.45); // Green for normal
            float3 highColor = float3(1.0, 0.58, 0.0);    // Orange for high

            float3 baseColor;
            float glucose = uniforms.glucoseNormalized;

            if (glucose < 0.35) {
                baseColor = mix(lowColor, normalColor, glucose / 0.35);
            } else if (glucose < 0.7) {
                baseColor = normalColor;
            } else {
                baseColor = mix(normalColor, highColor, (glucose - 0.7) / 0.3);
            }

            // Aurora wave patterns
            float2 warpedUV = uv;
            warpedUV.x += sin(uv.y * 6.0 + t) * 0.1;
            warpedUV.y += cos(uv.x * 6.0 + t * 1.3) * 0.1;

            float aurora1 = fbm(warpedUV * 3.0 + float2(t * 0.5, t * 0.3), 4);
            float aurora2 = fbm(warpedUV * 2.0 - float2(t * 0.4, t * 0.2), 4);
            float aurora3 = fbm(warpedUV * 4.0 + float2(t * 0.6, -t * 0.4), 3);

            // Combine aurora layers
            float aurora = aurora1 * 0.5 + aurora2 * 0.3 + aurora3 * 0.2;

            // Radial falloff for circular appearance
            float radialMask = 1.0 - smoothstep(0.3, 0.5, dist);

            // Inner glow
            float innerGlow = exp(-dist * 3.0) * 0.8;

            // Breathing animation
            float breathing = 0.9 + 0.1 * sin(t * 2.0);

            // Final color
            float3 color = baseColor * (aurora * 0.6 + 0.4);
            color += baseColor * innerGlow * 0.5;
            color *= breathing;

            // Alpha based on radial mask and aurora intensity
            float alpha = radialMask * (aurora * 0.5 + 0.5) * 0.8;
            alpha = clamp(alpha, 0.0, 1.0);

            return float4(color, alpha);
        }
        """

        do {
            let library = try device.makeLibrary(source: shaderSource, options: nil)
            let vertexFunction = library.makeFunction(name: "vertexShader")
            let fragmentFunction = library.makeFunction(name: "fragmentShader")

            let pipelineDescriptor = MTLRenderPipelineDescriptor()
            pipelineDescriptor.vertexFunction = vertexFunction
            pipelineDescriptor.fragmentFunction = fragmentFunction
            pipelineDescriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
            pipelineDescriptor.colorAttachments[0].isBlendingEnabled = true
            pipelineDescriptor.colorAttachments[0].sourceRGBBlendFactor = .sourceAlpha
            pipelineDescriptor.colorAttachments[0].destinationRGBBlendFactor = .oneMinusSourceAlpha
            pipelineDescriptor.colorAttachments[0].sourceAlphaBlendFactor = .sourceAlpha
            pipelineDescriptor.colorAttachments[0].destinationAlphaBlendFactor = .oneMinusSourceAlpha

            pipelineState = try device.makeRenderPipelineState(descriptor: pipelineDescriptor)

            // Create vertex buffer for fullscreen quad
            let vertices: [Float] = [
                -1.0, -1.0,
                 1.0, -1.0,
                -1.0,  1.0,
                 1.0, -1.0,
                 1.0,  1.0,
                -1.0,  1.0
            ]
            vertexBuffer = device.makeBuffer(bytes: vertices, length: vertices.count * MemoryLayout<Float>.size, options: [])

        } catch {
            print("Metal setup error: \(error)")
        }
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard let device = device,
              let commandQueue = commandQueue,
              let pipelineState = pipelineState,
              let drawable = view.currentDrawable,
              let descriptor = view.currentRenderPassDescriptor,
              let vertexBuffer = vertexBuffer else { return }

        let commandBuffer = commandQueue.makeCommandBuffer()
        let encoder = commandBuffer?.makeRenderCommandEncoder(descriptor: descriptor)

        encoder?.setRenderPipelineState(pipelineState)
        encoder?.setVertexBuffer(vertexBuffer, offset: 0, index: 0)

        // Calculate uniforms
        let time = Float(CFAbsoluteTimeGetCurrent() - startTime)
        let glucoseNormalized = Float(min(max((glucoseValue - 50), 0), 200)) / 200.0

        var uniforms = (time, glucoseNormalized, SIMD2<Float>(Float(view.drawableSize.width), Float(view.drawableSize.height)))
        encoder?.setFragmentBytes(&uniforms, length: MemoryLayout.size(ofValue: uniforms), index: 0)

        encoder?.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
        encoder?.endEncoding()

        commandBuffer?.present(drawable)
        commandBuffer?.commit()
    }
}

// MARK: - SwiftUI Wrapper for Metal Aurora
struct MetalAuroraBackground: View {
    let glucoseValue: Int
    @State private var isAnimating = true

    var body: some View {
        MetalAuroraView(glucoseValue: glucoseValue, isAnimating: isAnimating)
            .onAppear { isAnimating = true }
            .onDisappear { isAnimating = false }
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: CORE ANIMATION STRESS GAUGE
// MARK: ═══════════════════════════════════════════════════════════════

/// UIView-based stress gauge with Core Animation for smooth needle movement
class StressGaugeCAView: UIView {
    // Configuration
    var stressValue: CGFloat = 50 {
        didSet { animateNeedle(to: stressValue) }
    }

    var stressColor: UIColor = .orange {
        didSet { updateColors() }
    }

    // Layers
    private let backgroundArcLayer = CAShapeLayer()
    private let coloredArcLayer = CAShapeLayer()
    private let needleLayer = CAShapeLayer()
    private let needleShadowLayer = CAShapeLayer()
    private let centerCapLayer = CAShapeLayer()
    private let glowLayer = CAGradientLayer()
    private var tickLayers: [CAShapeLayer] = []

    // Constants
    private let startAngle: CGFloat = -.pi * 1.25  // -225 degrees
    private let endAngle: CGFloat = .pi * 0.25      // 45 degrees
    private let arcWidth: CGFloat = 10

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayers()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupLayers()
    }

    private func setupLayers() {
        backgroundColor = .clear

        // Add glow layer
        glowLayer.type = .radial
        glowLayer.colors = [
            UIColor.clear.cgColor,
            stressColor.withAlphaComponent(0.2).cgColor,
            UIColor.clear.cgColor
        ]
        glowLayer.locations = [0.0, 0.5, 1.0]
        glowLayer.startPoint = CGPoint(x: 0.5, y: 0.6)
        glowLayer.endPoint = CGPoint(x: 1.0, y: 1.0)
        layer.addSublayer(glowLayer)

        // Background arc
        backgroundArcLayer.fillColor = UIColor.clear.cgColor
        backgroundArcLayer.strokeColor = UIColor.systemGray5.cgColor
        backgroundArcLayer.lineWidth = arcWidth
        backgroundArcLayer.lineCap = .round
        layer.addSublayer(backgroundArcLayer)

        // Colored arc segments
        coloredArcLayer.fillColor = UIColor.clear.cgColor
        coloredArcLayer.lineWidth = arcWidth - 2
        coloredArcLayer.lineCap = .butt
        layer.addSublayer(coloredArcLayer)

        // Needle shadow
        needleShadowLayer.fillColor = UIColor.black.withAlphaComponent(0.2).cgColor
        needleShadowLayer.shadowColor = UIColor.black.cgColor
        needleShadowLayer.shadowOffset = CGSize(width: 2, height: 2)
        needleShadowLayer.shadowRadius = 4
        needleShadowLayer.shadowOpacity = 0.3
        layer.addSublayer(needleShadowLayer)

        // Needle
        needleLayer.fillColor = stressColor.cgColor
        layer.addSublayer(needleLayer)

        // Center cap
        centerCapLayer.fillColor = stressColor.cgColor
        layer.addSublayer(centerCapLayer)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        updateLayout()
    }

    private func updateLayout() {
        let center = CGPoint(x: bounds.midX, y: bounds.height - 15)
        let radius = min(bounds.width, bounds.height * 1.8) / 2 - 15

        // Update glow
        glowLayer.frame = bounds

        // Background arc path
        let bgPath = UIBezierPath(arcCenter: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: true)
        backgroundArcLayer.path = bgPath.cgPath

        // Colored segments gradient
        updateColoredSegments(center: center, radius: radius)

        // Tick marks
        updateTickMarks(center: center, radius: radius)

        // Center cap
        let capRadius: CGFloat = 10
        centerCapLayer.path = UIBezierPath(ovalIn: CGRect(x: center.x - capRadius, y: center.y - capRadius, width: capRadius * 2, height: capRadius * 2)).cgPath

        // Initial needle position
        updateNeedlePath(center: center, radius: radius, value: stressValue)
    }

    private func updateColoredSegments(center: CGPoint, radius: CGFloat) {
        let segmentColors: [(start: CGFloat, end: CGFloat, color: UIColor)] = [
            (0.0, 0.2, UIColor(red: 0.95, green: 0.35, blue: 0.35, alpha: 1)),    // High Stress
            (0.2, 0.4, UIColor(red: 1.0, green: 0.5, blue: 0.3, alpha: 1)),       // Stressed
            (0.4, 0.6, UIColor(red: 1.0, green: 0.75, blue: 0.3, alpha: 1)),      // Moderate
            (0.6, 0.8, UIColor(red: 0.3, green: 0.7, blue: 0.9, alpha: 1)),       // Calm
            (0.8, 1.0, UIColor(red: 0.2, green: 0.78, blue: 0.45, alpha: 1))      // Relaxed
        ]

        // Remove old segment layers
        coloredArcLayer.sublayers?.forEach { $0.removeFromSuperlayer() }

        let totalAngle = endAngle - startAngle

        for segment in segmentColors {
            let segmentStart = startAngle + totalAngle * segment.start
            let segmentEnd = startAngle + totalAngle * segment.end

            let segmentPath = UIBezierPath(arcCenter: center, radius: radius, startAngle: segmentStart, endAngle: segmentEnd, clockwise: true)

            let segmentLayer = CAShapeLayer()
            segmentLayer.path = segmentPath.cgPath
            segmentLayer.fillColor = UIColor.clear.cgColor
            segmentLayer.strokeColor = segment.color.cgColor
            segmentLayer.lineWidth = arcWidth - 2
            segmentLayer.lineCap = .butt

            coloredArcLayer.addSublayer(segmentLayer)
        }
    }

    private func updateTickMarks(center: CGPoint, radius: CGFloat) {
        // Remove old tick layers
        tickLayers.forEach { $0.removeFromSuperlayer() }
        tickLayers.removeAll()

        let totalAngle = endAngle - startAngle

        for i in 0...10 {
            let progress = CGFloat(i) / 10.0
            let angle = startAngle + totalAngle * progress
            let isMajor = i % 5 == 0

            let innerRadius = radius - 6
            let outerRadius = radius + (isMajor ? 6 : 3)

            let startPoint = CGPoint(
                x: center.x + innerRadius * cos(angle),
                y: center.y + innerRadius * sin(angle)
            )
            let endPoint = CGPoint(
                x: center.x + outerRadius * cos(angle),
                y: center.y + outerRadius * sin(angle)
            )

            let tickPath = UIBezierPath()
            tickPath.move(to: startPoint)
            tickPath.addLine(to: endPoint)

            let tickLayer = CAShapeLayer()
            tickLayer.path = tickPath.cgPath
            tickLayer.strokeColor = UIColor.systemGray3.cgColor
            tickLayer.lineWidth = isMajor ? 2 : 1
            tickLayer.lineCap = .round

            layer.insertSublayer(tickLayer, below: needleShadowLayer)
            tickLayers.append(tickLayer)
        }
    }

    private func updateNeedlePath(center: CGPoint, radius: CGFloat, value: CGFloat) {
        let totalAngle = endAngle - startAngle
        let needleAngle = startAngle + totalAngle * (value / 100.0)
        let needleLength = radius - 18

        let needleTip = CGPoint(
            x: center.x + needleLength * cos(needleAngle),
            y: center.y + needleLength * sin(needleAngle)
        )

        // Create needle shape (triangle)
        let needleWidth: CGFloat = 4
        let perpAngle = needleAngle + .pi / 2

        let needlePath = UIBezierPath()
        needlePath.move(to: CGPoint(
            x: center.x + needleWidth * cos(perpAngle),
            y: center.y + needleWidth * sin(perpAngle)
        ))
        needlePath.addLine(to: needleTip)
        needlePath.addLine(to: CGPoint(
            x: center.x - needleWidth * cos(perpAngle),
            y: center.y - needleWidth * sin(perpAngle)
        ))
        needlePath.close()

        needleLayer.path = needlePath.cgPath

        // Shadow follows needle
        let shadowPath = needlePath.copy() as! UIBezierPath
        shadowPath.apply(CGAffineTransform(translationX: 2, y: 2))
        needleShadowLayer.path = shadowPath.cgPath
    }

    private func updateColors() {
        needleLayer.fillColor = stressColor.cgColor
        centerCapLayer.fillColor = stressColor.cgColor
        glowLayer.colors = [
            UIColor.clear.cgColor,
            stressColor.withAlphaComponent(0.15).cgColor,
            UIColor.clear.cgColor
        ]
    }

    func animateNeedle(to value: CGFloat) {
        let center = CGPoint(x: bounds.midX, y: bounds.height - 15)
        let radius = min(bounds.width, bounds.height * 1.8) / 2 - 15

        // Store old path
        let oldPath = needleLayer.path

        // Calculate new path
        updateNeedlePath(center: center, radius: radius, value: value)
        let newPath = needleLayer.path

        // Spring animation for needle
        let animation = CASpringAnimation(keyPath: "path")
        animation.fromValue = oldPath
        animation.toValue = newPath
        animation.damping = 12
        animation.stiffness = 100
        animation.mass = 0.8
        animation.initialVelocity = 0
        animation.duration = animation.settlingDuration

        needleLayer.add(animation, forKey: "needleSpring")

        // Shadow animation
        let shadowAnimation = CASpringAnimation(keyPath: "path")
        shadowAnimation.fromValue = needleShadowLayer.path

        // Create shadow path from needle path
        var shadowPathCopy: CGPath?
        if let path = needleLayer.path {
            var transform = CGAffineTransform(translationX: 2, y: 2)
            shadowPathCopy = path.copy(using: &transform)
        }

        shadowAnimation.toValue = shadowPathCopy
        shadowAnimation.damping = 12
        shadowAnimation.stiffness = 100
        shadowAnimation.mass = 0.8
        shadowAnimation.duration = shadowAnimation.settlingDuration

        needleShadowLayer.path = shadowPathCopy
        needleShadowLayer.add(shadowAnimation, forKey: "shadowSpring")

        // Pulse glow on value change
        pulseGlow()

        // Haptic feedback
        PremiumHaptics.shared.gaugeValueChanged(intensity: Float(abs(value - stressValue) / 100.0))
    }

    private func pulseGlow() {
        let pulseAnimation = CABasicAnimation(keyPath: "opacity")
        pulseAnimation.fromValue = 0.8
        pulseAnimation.toValue = 0.3
        pulseAnimation.duration = 0.5
        pulseAnimation.autoreverses = true
        pulseAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

        glowLayer.add(pulseAnimation, forKey: "pulse")
    }
}

// MARK: - SwiftUI Wrapper for CA Stress Gauge
struct CoreAnimationStressGauge: UIViewRepresentable {
    let value: CGFloat
    let stressColor: Color

    func makeUIView(context: Context) -> StressGaugeCAView {
        let view = StressGaugeCAView()
        view.stressValue = value
        view.stressColor = UIColor(stressColor)
        return view
    }

    func updateUIView(_ uiView: StressGaugeCAView, context: Context) {
        uiView.stressColor = UIColor(stressColor)
        uiView.stressValue = value
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: CARD HAPTIC MODIFIERS
// MARK: ═══════════════════════════════════════════════════════════════

struct CardSelectionHapticModifier: ViewModifier {
    let action: () -> Void

    func body(content: Content) -> some View {
        content
            .onTapGesture {
                PremiumHaptics.shared.cardSelected()
                action()
            }
    }
}

struct ValueChangeHapticModifier: ViewModifier {
    let value: Double

    func body(content: Content) -> some View {
        content
            .onChange(of: value) { oldValue, newValue in
                let change = abs(newValue - oldValue)
                PremiumHaptics.shared.valueChanged(intensity: Float(min(change / 50.0, 1.0)))
            }
    }
}

extension View {
    func withCardSelectionHaptic(action: @escaping () -> Void) -> some View {
        modifier(CardSelectionHapticModifier(action: action))
    }

    func withValueChangeHaptic(value: Double) -> some View {
        modifier(ValueChangeHapticModifier(value: value))
    }
}

// MARK: - ═══════════════════════════════════════════════════════════════
// MARK: PREVIEWS
// MARK: ═══════════════════════════════════════════════════════════════

#Preview("Metal Aurora") {
    ZStack {
        Color.black.ignoresSafeArea()
        MetalAuroraBackground(glucoseValue: 120)
            .frame(width: 250, height: 250)
            .clipShape(Circle())
    }
}

#Preview("Core Animation Stress Gauge") {
    VStack(spacing: 20) {
        CoreAnimationStressGauge(value: 75, stressColor: .green)
            .frame(width: 200, height: 120)

        CoreAnimationStressGauge(value: 45, stressColor: .orange)
            .frame(width: 200, height: 120)

        CoreAnimationStressGauge(value: 20, stressColor: .red)
            .frame(width: 200, height: 120)
    }
    .padding()
    .background(Color(red: 0.96, green: 0.96, blue: 0.97))
}

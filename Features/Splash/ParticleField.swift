import SwiftUI

struct Particle {
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var baseSpeed: CGFloat
    var radius: CGFloat
    var isEmerald: Bool
}

/// Particle simulation with a spatial grid so 1,000+ particles can be linked
/// (constellation effect) every frame without O(n²) comparisons.
final class ParticleField {
    private(set) var particles: [Particle] = []

    private let particleCount: Int
    private let linkDistance: CGFloat = 34
    private let maxLinksPerParticle = 3
    private let touchRadius: CGFloat = 130

    private var size: CGSize = .zero
    private var lastTime: TimeInterval = 0
    private var cols = 1
    private var rows = 1
    private var heads: [Int] = []
    private var nextIndex: [Int] = []

    init(count: Int = 1100) {
        particleCount = count
    }

    // MARK: - Setup

    func prepare(size newSize: CGSize) {
        guard newSize.width > 0, newSize.height > 0 else { return }
        if particles.isEmpty {
            particles = (0..<particleCount).map { _ in
                let angle = CGFloat.random(in: 0..<(2 * .pi))
                let speed = CGFloat.random(in: 6...22)
                return Particle(x: CGFloat.random(in: 0..<newSize.width),
                                y: CGFloat.random(in: 0..<newSize.height),
                                vx: cos(angle) * speed, vy: sin(angle) * speed,
                                baseSpeed: speed,
                                radius: CGFloat.random(in: 0.7...1.6),
                                isEmerald: Bool.random())
            }
        }
        if newSize != size {
            size = newSize
            cols = max(1, Int(newSize.width / linkDistance) + 1)
            rows = max(1, Int(newSize.height / linkDistance) + 1)
            heads = Array(repeating: -1, count: cols * rows)
            nextIndex = Array(repeating: -1, count: particleCount)
        }
    }

    // MARK: - Physics

    func step(now: TimeInterval, touch: CGPoint?) {
        guard !particles.isEmpty, size.width > 0 else { return }

        var delta = now - lastTime
        lastTime = now
        if delta <= 0 || delta > 0.05 { delta = 1.0 / 60.0 }
        let dt = CGFloat(delta)
        let damping = CGFloat(pow(0.92, Double(dt) * 60))
        let radiusSquared = touchRadius * touchRadius

        for index in particles.indices {
            var p = particles[index]

            if let touch {
                let dx = p.x - touch.x
                let dy = p.y - touch.y
                let distSquared = dx * dx + dy * dy
                if distSquared < radiusSquared && distSquared > 0.01 {
                    let dist = distSquared.squareRoot()
                    let falloff = 1 - dist / touchRadius
                    let nx = dx / dist
                    let ny = dy / dist
                    let repel = 900 * falloff * falloff
                    let swirl = 520 * falloff
                    p.vx += (nx * repel - ny * swirl) * dt
                    p.vy += (ny * repel + nx * swirl) * dt
                }
            }

            // Ease back to the particle's natural drifting speed.
            let speed = (p.vx * p.vx + p.vy * p.vy).squareRoot()
            if speed > p.baseSpeed {
                let target = p.baseSpeed + (speed - p.baseSpeed) * damping
                let k = target / speed
                p.vx *= k
                p.vy *= k
            } else if speed > 0.01 {
                let k = p.baseSpeed / speed
                p.vx *= k
                p.vy *= k
            } else {
                let angle = CGFloat.random(in: 0..<(2 * .pi))
                p.vx = cos(angle) * p.baseSpeed
                p.vy = sin(angle) * p.baseSpeed
            }

            p.x += p.vx * dt
            p.y += p.vy * dt

            // Wrap around the screen edges.
            if p.x < 0 { p.x += size.width } else if p.x > size.width { p.x -= size.width }
            if p.y < 0 { p.y += size.height } else if p.y > size.height { p.y -= size.height }

            particles[index] = p
        }
    }

    // MARK: - Rendering

    func draw(in context: inout GraphicsContext, touch: CGPoint?) {
        guard !particles.isEmpty, !heads.isEmpty else { return }

        // Build the spatial grid.
        for i in heads.indices { heads[i] = -1 }
        for index in particles.indices {
            let p = particles[index]
            let cx = min(max(Int(p.x / linkDistance), 0), cols - 1)
            let cy = min(max(Int(p.y / linkDistance), 0), rows - 1)
            let cell = cy * cols + cx
            nextIndex[index] = heads[cell]
            heads[cell] = index
        }

        var nearLines = Path()
        var farLines = Path()
        var emeraldDots = Path()
        var blueDots = Path()
        let linkSquared = linkDistance * linkDistance
        let nearSquared = linkSquared * 0.4

        for i in particles.indices {
            let p = particles[i]
            let rect = CGRect(x: p.x - p.radius, y: p.y - p.radius, width: p.radius * 2, height: p.radius * 2)
            if p.isEmerald { emeraldDots.addEllipse(in: rect) } else { blueDots.addEllipse(in: rect) }

            let cx = min(max(Int(p.x / linkDistance), 0), cols - 1)
            let cy = min(max(Int(p.y / linkDistance), 0), rows - 1)
            var links = 0

            search: for oy in -1...1 {
                let ny = cy + oy
                if ny < 0 || ny >= rows { continue }
                for ox in -1...1 {
                    let nx = cx + ox
                    if nx < 0 || nx >= cols { continue }
                    var j = heads[ny * cols + nx]
                    while j != -1 {
                        if j > i {
                            let q = particles[j]
                            let dx = p.x - q.x
                            let dy = p.y - q.y
                            let d2 = dx * dx + dy * dy
                            if d2 < linkSquared {
                                if d2 < nearSquared {
                                    nearLines.move(to: CGPoint(x: p.x, y: p.y))
                                    nearLines.addLine(to: CGPoint(x: q.x, y: q.y))
                                } else {
                                    farLines.move(to: CGPoint(x: p.x, y: p.y))
                                    farLines.addLine(to: CGPoint(x: q.x, y: q.y))
                                }
                                links += 1
                                if links >= maxLinksPerParticle { break search }
                            }
                        }
                        j = nextIndex[j]
                    }
                }
            }
        }

        context.stroke(farLines, with: .color(Theme.blue.opacity(0.14)), lineWidth: 0.5)
        context.stroke(nearLines, with: .color(Theme.emerald.opacity(0.35)), lineWidth: 0.6)
        context.fill(blueDots, with: .color(Theme.blue.opacity(0.85)))
        context.fill(emeraldDots, with: .color(Theme.emerald.opacity(0.9)))

        if let touch {
            let glow = Path(ellipseIn: CGRect(x: touch.x - 90, y: touch.y - 90, width: 180, height: 180))
            context.fill(glow, with: .radialGradient(
                Gradient(colors: [Theme.emerald.opacity(0.35), Color.clear]),
                center: touch, startRadius: 0, endRadius: 90))
        }
    }
}

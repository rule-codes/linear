#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Foundation
    import Linear
    import Testing

    extension Allocations {
        typealias Plane = Linear<Swift.Double, Swift.Int>

        @Test
        func `Linear operators counted by hand`() {
            let vector = Plane.Vector<3>([1, 2, 3])
            let flat = Plane.Vector<2>([3, 4])
            let factor = Scale<1, Swift.Double>(2)
            Self.record("*(_:_:)", expected: 0) {
                Benchmark.consume(vector * factor)
                Benchmark.consume(factor * vector)
            }
            Self.record("/(_:_:)", expected: 0) { Benchmark.consume(vector / factor) }
            Self.record("dot(_:_:)", expected: 0) {
                Benchmark.consume(dot(vector, vector))
                Benchmark.consume(dot(flat, flat))
            }
            Self.record("Tagged::Tagged.atan2(y:x:)", expected: 0) {
                Benchmark.consume(Angle.Radian.Value<Swift.Double>.atan2(y: flat.dy, x: flat.dx))
            }
        }

        @Test
        func `Linear.Matrix counted by hand`() throws {
            let square = Plane.Matrix<2, 2>(a: 2, b: 1, c: 1, d: 3)
            let other = Plane.Matrix<2, 2>(a: 1, b: 0, c: 4, d: 1)
            let wide = Plane.Matrix<2, 3>(rows: [[1, 2, 3], [4, 5, 6]])
            let flat = Plane.Vector<2>([3, 4])
            Self.record("Linear.Matrix.*(_:_:)", expected: 0) {
                Benchmark.consume(square * flat)
                Benchmark.consume(square * wide)
            }
            Self.record("Linear.Matrix.multiplied(by:)", expected: 0) { Benchmark.consume(square.multiplied(by: wide)) }
            Self.record("Linear.Matrix.*=(_:_:)", expected: 0) {
                var product = square
                product *= other
                Benchmark.consume(product)
            }
            Self.record("Linear.Matrix.+(_:_:)", expected: 0) { Benchmark.consume(square + other) }
            Self.record("Linear.Matrix.-(_:_:)", expected: 0) { Benchmark.consume(square - other) }
            Self.record("Linear.Matrix.prefix -(_:)", expected: 0) { Benchmark.consume(-square) }
            Self.record("Linear.Matrix.==(_:_:)", expected: 0) { Benchmark.consume(square == other) }
            Self.record("Linear.Matrix.hash(into:)", expected: 0) {
                var hasher = Hasher()
                square.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
            Self.record("Linear.Matrix.identity", expected: 0) { Benchmark.consume(Plane.Matrix<3, 3>.identity) }
            Self.record("Linear.Matrix.zero", expected: 0) { Benchmark.consume(Plane.Matrix<3, 2>.zero) }
            Self.record("Linear.Matrix.init(rows:)", expected: 0) {
                Benchmark.consume(Plane.Matrix<2, 3>(rows: [[1, 2, 3], [4, 5, 6]]))
            }
            Self.record("Linear.Matrix.rows", expected: 0) { Benchmark.consume(wide.rows) }
            Self.record("Linear.Matrix.map(_:)", expected: 0) { Benchmark.consume(wide.map { $0 * 2 }) }
            Self.record("Linear.Matrix.subscript(_:_:)", expected: 0) { Benchmark.consume(wide[1, 2]) }
            Self.record("Linear.Matrix.subscript(row:)", expected: 0) { Benchmark.consume(wide[row: 1]) }
            Self.record("Linear.Matrix.trace", expected: 0) { Benchmark.consume(square.trace) }
            Self.record("Linear.Matrix.trace(_:)", expected: 0) { Benchmark.consume(Plane.Matrix<2, 2>.trace(square)) }
            Self.record("Linear.Matrix.transpose", expected: 0) { Benchmark.consume(wide.transpose) }
            Self.record("Linear.Matrix.transpose(_:)", expected: 0) {
                Benchmark.consume(Plane.Matrix<2, 3>.transpose(wide))
            }
            Self.record("Linear.Matrix.scale(_:)", expected: 0) {
                Benchmark.consume(Plane.Matrix<2, 2>.scale(Scale<1, Swift.Double>(2)))
            }
            Self.record("Linear.Matrix.rotation(_:)", expected: 0) {
                Benchmark.consume(Plane.Matrix<2, 2>.rotation(Angle.Radian.Value<Swift.Double>(_unchecked: 0.5)))
                Benchmark.consume(Plane.Matrix<2, 2>.rotation(Angle.Degree.Value<Swift.Double>(_unchecked: 30)))
            }
            Self.record("Linear.Matrix.decomposition", expected: 0) { Benchmark.consume(square.decomposition) }
            Self.record("Linear.Matrix.decomposition(_:)", expected: 0) {
                Benchmark.consume(Plane.Matrix<2, 2>.decomposition(square))
            }
            let encoder = JSONEncoder()
            let decoder = JSONDecoder()
            let data = try encoder.encode(square)
            Self.record("Linear.Matrix.encode(to:)", expected: 11) {
                do { Benchmark.consume(try encoder.encode(square)) } catch {}
            }
            Self.record("Linear.Matrix.init(from:)", expected: 16) {
                do { Benchmark.consume(try decoder.decode(Plane.Matrix<2, 2>.self, from: data)) } catch {}
            }
        }

        @Test
        func `Linear.Vector counted by hand`() throws {
            let vector = Plane.Vector<3>([1, 2, 3])
            let other = Plane.Vector<3>([3, 1, 2])
            let flat = Plane.Vector<2>([3, 4])
            let turn = Plane.Vector<2>([-4, 3])
            let angle = Angle.Radian.Value<Swift.Double>(_unchecked: 0.5)
            Self.record("Linear.Vector.==(_:_:)", expected: 0) { Benchmark.consume(vector == other) }
            Self.record("Linear.Vector.hash(into:)", expected: 0) {
                var hasher = Hasher()
                vector.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
            Self.record("Linear.Vector.components", expected: 0) { Benchmark.consume(vector.components) }
            Self.record("Linear.Vector.init(_:)", expected: 0) { Benchmark.consume(Plane.Vector<3>([1, 2, 3])) }
            Self.record("Linear.Vector.init(_:_:)", expected: 0) {
                Benchmark.consume(Plane.Vector<3>(vector) { $0 * 2 })
            }
            Self.record("Linear.Vector.map(_:)", expected: 0) { Benchmark.consume(vector.map { $0 * 2 }) }
            Self.record("Linear.Vector.subscript(_:)", expected: 0) { Benchmark.consume(vector[2]) }
            Self.record("Linear.Vector.zero", expected: 0) { Benchmark.consume(Plane.Vector<4>.zero) }
            Self.record("Linear.Vector.zip(_:_:_:)", expected: 0) {
                Benchmark.consume(Plane.Vector<3>.zip(vector, other) { $0 + $1 })
            }
            Self.record("Linear.Vector.length", expected: 0) { Benchmark.consume(vector.length) }
            Self.record("Linear.Vector.length(_:)", expected: 0) { Benchmark.consume(Plane.Vector<3>.length(vector)) }
            Self.record("Linear.Vector.normalized", expected: 0) { Benchmark.consume(vector.normalized) }
            Self.record("Linear.Vector.normalized(_:)", expected: 0) {
                Benchmark.consume(Plane.Vector<3>.normalized(vector))
            }
            Self.record("Linear.Vector.dot(_:)", expected: 0) { Benchmark.consume(vector.dot(other)) }
            Self.record("Linear.Vector.dot(_:_:)", expected: 0) { Benchmark.consume(Plane.Vector<3>.dot(vector, other)) }
            Self.record("Linear.Vector.projection(onto:)", expected: 0) { Benchmark.consume(vector.projection(onto: other)) }
            Self.record("Linear.Vector.projection(_:onto:)", expected: 0) {
                Benchmark.consume(Plane.Vector<3>.projection(vector, onto: other))
            }
            Self.record("Linear.Vector.rejection(from:)", expected: 0) { Benchmark.consume(vector.rejection(from: other)) }
            Self.record("Linear.Vector.rejection(_:from:)", expected: 0) {
                Benchmark.consume(Plane.Vector<3>.rejection(vector, from: other))
            }
            Self.record("Linear.Vector.distance(to:)", expected: 0) { Benchmark.consume(vector.distance(to: other)) }
            Self.record("Linear.Vector.distance(_:to:)", expected: 0) {
                Benchmark.consume(Plane.Vector<3>.distance(vector, to: other))
            }
            Self.record("Linear.Vector.init(dx:dy:)", expected: 0) {
                Benchmark.consume(Plane.Vector<2>(dx: flat.dx, dy: flat.dy))
            }
            Self.record("Linear.Vector.init(dx:dy:dz:)", expected: 0) {
                Benchmark.consume(Plane.Vector<3>(dx: vector.dx, dy: vector.dy, dz: vector.dz))
            }
            let space = Plane.Vector<4>([1, 2, 3, 4])
            Self.record("Linear.Vector.init(dx:dy:dz:dw:)", expected: 0) {
                Benchmark.consume(Plane.Vector<4>(dx: space.dx, dy: space.dy, dz: space.dz, dw: space.dw))
            }
            Self.record("Linear.Vector.init(_:dz:)", expected: 0) { Benchmark.consume(Plane.Vector<3>(flat, dz: vector.dz)) }
            Self.record("Linear.Vector.init(_:dw:)", expected: 0) { Benchmark.consume(Plane.Vector<4>(vector, dw: space.dw)) }
            Self.record("Linear.Vector.angle", expected: 0) { Benchmark.consume(flat.angle) }
            Self.record("Linear.Vector.angle(_:)", expected: 0) { Benchmark.consume(Plane.Vector<2>.angle(flat)) }
            Self.record("Linear.Vector.angle(to:)", expected: 0) { Benchmark.consume(flat.angle(to: turn)) }
            Self.record("Linear.Vector.angle(_:to:)", expected: 0) {
                Benchmark.consume(Plane.Vector<2>.angle(flat, to: turn))
            }
            Self.record("Linear.Vector.rotation(to:)", expected: 0) { Benchmark.consume(flat.rotation(to: turn)) }
            Self.record("Linear.Vector.rotation(_:to:)", expected: 0) {
                Benchmark.consume(Plane.Vector<2>.rotation(flat, to: turn))
            }
            Self.record("Linear.Vector.unit(at:)", expected: 0) { Benchmark.consume(Plane.Vector<2>.unit(at: angle)) }
            Self.record("Linear.Vector.polar(length:angle:)", expected: 0) {
                Benchmark.consume(Plane.Vector<2>.polar(length: flat.length, angle: angle))
            }
            let degrees = Angle.Degree.Value<Swift.Double>(_unchecked: 30)
            Self.record("Linear.Vector.rotated(by:)", expected: 0) {
                Benchmark.consume(flat.rotated(by: angle))
                Benchmark.consume(flat.rotated(by: degrees))
            }
            Self.record("Linear.Vector.rotated(_:by:)", expected: 0) {
                Benchmark.consume(Plane.Vector<2>.rotated(flat, by: angle))
                Benchmark.consume(Plane.Vector<2>.rotated(flat, by: degrees))
            }
            let encoder = JSONEncoder()
            let decoder = JSONDecoder()
            let data = try encoder.encode(vector)
            Self.record("Linear.Vector.encode(to:)", expected: 11) {
                do { Benchmark.consume(try encoder.encode(vector)) } catch {}
            }
            Self.record("Linear.Vector.init(from:)", expected: 16) {
                do { Benchmark.consume(try decoder.decode(Plane.Vector<3>.self, from: data)) } catch {}
            }
        }
    }
#endif

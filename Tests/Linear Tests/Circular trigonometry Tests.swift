import Linear
import Numeric
import Testing
import Trigonometry

private typealias Vector = Linear<Double, Void>.Vector<2>

@Test
func `Matrix rotation and angle extraction reuse the circular capability`() {
    typealias Matrix = Linear<Double, Void>.Matrix<2, 2>
    let angle = Angle.Radian.Value(_unchecked: Double.pi / 3)
    let matrix = Matrix.rotation(angle)
    let parts = matrix.decomposition
    #expect(abs((parts?.rotation.underlying ?? .nan) - angle.underlying) < 1e-12)
    #expect(abs((parts?.scale.x ?? .nan) - 1) < 1e-12)
    #expect(abs((parts?.scale.y ?? .nan) - 1) < 1e-12)
    #expect(abs(parts?.shear ?? .nan) < 1e-12)
    #expect(abs(matrix.determinant - 1) < 1e-12)
}

@Test
func `Decomposition of a sheared matrix recovers rotation, scale and shear`() throws {
    typealias Matrix = Linear<Double, Void>.Matrix<2, 2>
    let angle = Angle.Radian.Value(_unchecked: Double.pi / 5)
    let matrix = Matrix.rotation(angle) * Matrix.scale(x: 2, y: 3) * Matrix.shear(x: 0.5, y: 0)
    let parts = try #require(matrix.decomposition)
    #expect(abs(parts.rotation.underlying - angle.underlying) < 1e-12)
    #expect(abs(parts.scale.x - 2) < 1e-12)
    #expect(abs(parts.scale.y - 3) < 1e-12)
    #expect(abs(parts.shear - 0.5) < 1e-12)
    let rebuilt =
        Matrix.rotation(parts.rotation) * Matrix.scale(x: parts.scale.x, y: parts.scale.y)
        * Matrix.shear(x: parts.shear, y: 0)
    #expect(abs(rebuilt.a - matrix.a) < 1e-12)
    #expect(abs(rebuilt.b - matrix.b) < 1e-12)
    #expect(abs(rebuilt.c - matrix.c) < 1e-12)
    #expect(abs(rebuilt.d - matrix.d) < 1e-12)
}

@Test
func `Decomposition carries a reflection in the y scale and is nil for a zero first column`() throws {
    typealias Matrix = Linear<Double, Void>.Matrix<2, 2>
    let parts = try #require(Matrix.scale(x: 2, y: -4).decomposition)
    #expect(abs(parts.rotation.underlying) < 1e-12)
    #expect(parts.scale.x == 2)
    #expect(parts.scale.y == -4)
    #expect(parts.shear == 0)
    #expect(Matrix(a: 0, b: 1, c: 0, d: 1).decomposition == nil)
}

@Test
func `Polar construction requires only circular trigonometry`() {
    let vector = Vector.unit(at: Angle.Radian.Value(_unchecked: Double.pi / 2))
    #expect(abs(vector.dx.underlying) < 1e-12)
    #expect(abs(vector.dy.underlying - 1) < 1e-12)
}

@Test
func `Signed angle uses the circular atan2 capability`() {
    let right = Vector(dx: 1, dy: 0)
    let down = Vector(dx: 0, dy: -1)
    #expect(abs(right.rotation(to: down).underlying + Double.pi / 2) < 1e-12)
}

@Test
func `Rotating by a quarter turn preserves the vector length`() {
    let vector = Vector(dx: 3, dy: 4)
    let rotated = vector.rotated(by: Angle.Radian.Value(_unchecked: Double.pi / 2))
    #expect(abs(rotated.dx.underlying + 4) < 1e-12)
    #expect(abs(rotated.dy.underlying - 3) < 1e-12)
    #expect(abs(rotated.length.underlying - 5) < 1e-12)
}

@Test
func `Angle between parallel vectors is not NaN when rounding pushes the cosine past one`() {
    let vector = Vector(dx: 0.3468563115085088, dy: 0.6267339884069809)
    let same = vector.angle(to: vector)
    #expect(!same.underlying.isNaN)
    #expect(abs(same.underlying) < 1e-12)
    let opposite = Vector(dx: -0.3468563115085088, dy: -0.6267339884069809)
    let reversed = vector.angle(to: opposite)
    #expect(!reversed.underlying.isNaN)
    #expect(abs(reversed.underlying - Double.pi) < 1e-12)
}

@Test
func `The angle of a vector and the polar form at that angle are inverse`() {
    let vector = Vector.polar(length: 2, angle: Angle.Radian.Value(_unchecked: Double.pi / 6))
    #expect(abs(vector.angle.underlying - Double.pi / 6) < 1e-12)
    #expect(abs(vector.length.underlying - 2) < 1e-12)
}

@Test
func `Degrees rotate vectors and matrices as the same radians do`() {
    typealias Matrix = Linear<Double, Void>.Matrix<2, 2>
    let quarter = Angle.Degree.Value(_unchecked: Double(90))
    let vector = Vector(dx: 1, dy: 0)
    let rotated = vector.rotated(by: quarter)
    #expect(abs(rotated.dx.underlying) < 1e-12)
    #expect(abs(rotated.dy.underlying - 1) < 1e-12)
    let turned = Matrix.rotation(quarter) * vector
    #expect(abs(turned.dy.underlying - 1) < 1e-12)
}

@Test
func `atan2 of coordinates gives the angle of the vector`() {
    let vector = Vector(dx: -1, dy: 1)
    let angle = Angle.Radian.Value.atan2(y: vector.dy, x: vector.dx)
    #expect(abs(angle.underlying - 3 * Double.pi / 4) < 1e-12)
}

@Test
func `The angle to a vector without length is zero`() {
    let vector = Vector(dx: 3, dy: 4)
    #expect(vector.angle(to: .zero) == .zero)
    #expect(Vector.zero.angle(to: vector) == .zero)
}

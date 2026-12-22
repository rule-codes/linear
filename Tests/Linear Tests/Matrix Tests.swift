import Scale
import Tagged
import Testing

@testable import Linear

@Suite
struct `Linear.Matrix Tests` {
    typealias Matrix2x2 = Linear<Double, Void>.Matrix2x2
    typealias Matrix3x3 = Linear<Double, Void>.Matrix3x3
    typealias Vec2 = Linear<Double, Void>.Vector<2>

    @Test
    func `2x2 matrix construction with a,b,c,d`() {
        let m = Matrix2x2(a: 1, b: 2, c: 3, d: 4)
        #expect(m.a == 1)
        #expect(m.b == 2)
        #expect(m.c == 3)
        #expect(m.d == 4)
    }

    @Test
    func `Subscript access`() {
        var m = Matrix2x2(a: 1, b: 2, c: 3, d: 4)
        #expect(m[0, 0] == 1)
        #expect(m[0, 1] == 2)
        #expect(m[1, 0] == 3)
        #expect(m[1, 1] == 4)

        m[0, 1] = 10
        #expect(m[0, 1] == 10)
    }

    @Test
    func `Identity matrix`() {
        let id = Matrix2x2.identity
        #expect(id.a == 1)
        #expect(id.b == 0)
        #expect(id.c == 0)
        #expect(id.d == 1)
    }

    @Test
    func `3x3 identity matrix`() {
        let id = Matrix3x3.identity
        #expect(id[0, 0] == 1)
        #expect(id[0, 1] == 0)
        #expect(id[1, 1] == 1)
        #expect(id[2, 2] == 1)
    }

    @Test
    func `Zero matrix`() {
        let zero = Matrix2x2.zero
        #expect(zero.a == 0)
        #expect(zero.b == 0)
        #expect(zero.c == 0)
        #expect(zero.d == 0)
    }

    @Test
    func `Matrix addition`() {
        let a = Matrix2x2(a: 1, b: 2, c: 3, d: 4)
        let b = Matrix2x2(a: 5, b: 6, c: 7, d: 8)
        let sum = a + b
        #expect(sum.a == 6)
        #expect(sum.b == 8)
        #expect(sum.c == 10)
        #expect(sum.d == 12)
    }

    @Test
    func `Matrix subtraction`() {
        let a = Matrix2x2(a: 5, b: 6, c: 7, d: 8)
        let b = Matrix2x2(a: 1, b: 2, c: 3, d: 4)
        let diff = a - b
        #expect(diff.a == 4)
        #expect(diff.b == 4)
        #expect(diff.c == 4)
        #expect(diff.d == 4)
    }

    @Test
    func `Scalar multiplication`() {
        let m = Matrix2x2(a: 1, b: 2, c: 3, d: 4)
        let scaled = m.map { $0 * 2 }
        #expect(scaled.a == 2)
        #expect(scaled.b == 4)
        #expect(scaled.c == 6)
        #expect(scaled.d == 8)
    }

    @Test
    func `Negation`() {
        let m = Matrix2x2(a: 1, b: -2, c: 3, d: -4)
        let neg = -m
        #expect(neg.a == -1)
        #expect(neg.b == 2)
        #expect(neg.c == -3)
        #expect(neg.d == 4)
    }

    @Test
    func `Matrix-vector multiplication`() {
        let m = Matrix2x2(a: 1, b: 2, c: 3, d: 4)
        let v = Vec2(dx: 1, dy: 1)
        let result = m * v
        #expect(result.dx == 3)
        #expect(result.dy == 7)
    }

    @Test
    func `Matrix-matrix multiplication`() {
        let a = Matrix2x2(a: 1, b: 2, c: 3, d: 4)
        let b = Matrix2x2(a: 5, b: 6, c: 7, d: 8)
        let result = a.multiplied(by: b)

        #expect(result.a == 19)
        #expect(result.b == 22)
        #expect(result.c == 43)
        #expect(result.d == 50)
    }

    @Test
    func `Identity multiplication`() {
        let m = Matrix2x2(a: 1, b: 2, c: 3, d: 4)
        let id = Matrix2x2.identity
        let result = m.multiplied(by: id)
        #expect(result == m)
    }

    @Test
    func `Transpose`() {
        let m = Matrix2x2(a: 1, b: 2, c: 3, d: 4)
        let t = m.transpose
        #expect(t.a == 1)
        #expect(t.b == 3)
        #expect(t.c == 2)
        #expect(t.d == 4)
    }

    @Test
    func `2x2 determinant`() {
        let m = Matrix2x2(a: 1, b: 2, c: 3, d: 4)
        #expect(m.determinant == -2)
    }

    @Test
    func `3x3 determinant`() {

        var m = Matrix3x3.zero
        m[0, 0] = 1
        m[0, 1] = 2
        m[0, 2] = 3
        m[1, 0] = 4
        m[1, 1] = 5
        m[1, 2] = 6
        m[2, 0] = 7
        m[2, 1] = 8
        m[2, 2] = 9
        #expect(m.determinant == 0)
    }

    @Test
    func `3x3 non-singular determinant`() {

        var m = Matrix3x3.zero
        m[0, 0] = 1
        m[1, 1] = 2
        m[2, 2] = 3
        #expect(m.determinant == 6)
    }

    @Test
    func `2x2 inverse`() {
        let m = Matrix2x2(a: 4, b: 7, c: 2, d: 6)

        guard let inv = m.inverse else {
            #expect(Bool(false), "Matrix should be invertible")
            return
        }
        #expect(abs(inv.a - 0.6) < 1e-10)
        #expect(abs(inv.b - (-0.7)) < 1e-10)
        #expect(abs(inv.c - (-0.2)) < 1e-10)
        #expect(abs(inv.d - 0.4) < 1e-10)
    }

    @Test
    func `Singular matrix has no inverse`() {
        let m = Matrix2x2(a: 1, b: 2, c: 2, d: 4)
        #expect(m.inverse == nil)
    }

    @Test
    func `A matrix inverts by its shape, not by the size of its entries`() throws {
        for size in [1e200, 1e-200] {
            let matrix = Matrix2x2(a: size, b: 0, c: 0, d: size)
            let inverse = try #require(matrix.inverse)
            #expect(abs(inverse.a * size - 1) < 1e-15 && abs(inverse.d * size - 1) < 1e-15)
        }
        let rounded = Matrix2x2(a: 0.1, b: 0.3, c: 0.1 * 0.7, d: 0.3 * 0.7)
        #expect(rounded.inverse == nil)
    }

    @Test
    func `Inverse * original = identity`() {
        let m = Matrix2x2(a: 4, b: 7, c: 2, d: 6)
        guard let inv = m.inverse else {
            #expect(Bool(false), "Matrix should be invertible")
            return
        }
        let product = m.multiplied(by: inv)
        #expect(abs(product.a - 1) < 1e-10)
        #expect(abs(product.b) < 1e-10)
        #expect(abs(product.c) < 1e-10)
        #expect(abs(product.d - 1) < 1e-10)
    }

    @Test
    func `Trace`() {
        let m = Matrix2x2(a: 1, b: 2, c: 3, d: 4)
        #expect(m.trace == 5)
    }

    @Test
    func `3x3 trace`() {
        var m = Matrix3x3.zero
        m[0, 0] = 1
        m[1, 1] = 2
        m[2, 2] = 3
        #expect(m.trace == 6)
    }

    @Test
    func `Matrix equality`() {
        let a = Matrix2x2(a: 1, b: 2, c: 3, d: 4)
        let b = Matrix2x2(a: 1, b: 2, c: 3, d: 4)
        let c = Matrix2x2(a: 1, b: 2, c: 3, d: 5)
        #expect(a == b)
        #expect(a != c)
    }

    @Test
    func `Non-square matrix multiplication`() {

        let m23: Linear<Double, Void>.Matrix<2, 3> = .init(rows: [
            [1, 2, 3],
            [4, 5, 6],
        ])
        let m32: Linear<Double, Void>.Matrix<3, 2> = .init(rows: [
            [1, 2],
            [3, 4],
            [5, 6],
        ])
        let result: Linear<Double, Void>.Matrix<2, 2> = m23.multiplied(by: m32)

        #expect(result[0, 0] == 22)
        #expect(result[0, 1] == 28)
        #expect(result[1, 0] == 49)
        #expect(result[1, 1] == 64)
    }

    @Test
    func `Compound multiplication concatenates on the right`() {
        let scale = Matrix2x2(a: 2, b: 0, c: 0, d: 3)
        let shear = Matrix2x2(a: 1, b: 1, c: 0, d: 1)
        var accumulated = scale
        accumulated *= shear
        #expect(accumulated == scale * shear)
    }

    @Test
    func `the entries of a 2x2 matrix can each be set`() {
        var m = Matrix2x2.zero
        m.a = 1
        m.b = 2
        m.c = 3
        m.d = 4
        #expect(m == Matrix2x2(a: 1, b: 2, c: 3, d: 4))
    }

    @Test
    func `equal matrices hash alike`() {
        let m = Matrix2x2(a: 1, b: 2, c: 3, d: 4)
        #expect(Set([m, m, Matrix2x2.identity]).count == 2)
    }

    @Test
    func `scaling by a factor scales both axes`() {
        #expect(Matrix2x2.scale(Scale<1, Double>(3)) == Matrix2x2(a: 3, b: 0, c: 0, d: 3))
    }
}

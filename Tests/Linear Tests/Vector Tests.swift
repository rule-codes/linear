import Foundation
import Linear
import Scale
import Testing

private enum Drawing {}
private enum MappingFailure: Swift.Error { case stop }

enum `Vector Tests` {}

extension `Vector Tests` {
    @Suite struct `Linear atom delegation` {
        @Test func `empty vectors map without evaluating transform`() throws {
            let vector = Linear<Int, Drawing>.Vector<0>([])
            var calls = 0
            let mapped: Linear<String, Drawing>.Vector<0> = vector.map { value in
                calls += 1
                return String(value)
            }
            #expect(mapped.components.count == 0)
            #expect(calls == 0)
            let encoded = try JSONEncoder().encode(vector)
            #expect(String(decoding: encoded, as: UTF8.self) == "[]")
            #expect(try JSONDecoder().decode(Linear<Int, Drawing>.Vector<0>.self, from: encoded) == vector)
        }

        @Test func `vector mapping visits once in order and preserves typed failure`() {
            let vector = Linear<Int, Drawing>.Vector<3>([3, 1, 2])
            var visited: [Int] = []
            let mapped = vector.map { value in
                visited.append(value)
                return String(value)
            }
            #expect(visited == [3, 1, 2])
            #expect(mapped[0] == "3" && mapped[2] == "2")
            visited = []
            do throws(MappingFailure) {
                let _: Linear<Int, Drawing>.Vector<3> = try vector.map { (value: Int) throws(MappingFailure) in
                    visited.append(value)
                    if value == 1 { throw .stop }
                    return value
                }
                Issue.record("Expected mapping failure")
            } catch {
                let typed: MappingFailure = error
                #expect(typed == .stop)
            }
            #expect(visited == [3, 1])
        }

        @Test func `vector decoding enforces exact dimension`() throws {
            typealias V = Linear<Int, Drawing>.Vector<2>
            for json in ["[]", "[1]", "[1,2,3]", "[1,\"x\"]"] {
                #expect(throws: DecodingError.self) { try JSONDecoder().decode(V.self, from: Data(json.utf8)) }
            }
            let decoded = try JSONDecoder().decode(V.self, from: Data("[1,2]".utf8))
            #expect(decoded == V([1, 2]))
            #expect(Set([decoded, V([1, 2]), V([2, 1])]).count == 2)
        }

        @Test func `delegated value storage supports snapshot and component writeback`() {
            var vector = Linear<Int, Drawing>.Vector<2>([1, 2])
            let snapshot = vector
            vector.components[0] = 9
            vector[1] = 8
            #expect(snapshot[0] == 1 && snapshot[1] == 2)
            #expect(vector[0] == 9 && vector[1] == 8)
            var matrix = Linear<Int, Drawing>.Matrix<2, 2>(rows: [[1, 2], [3, 4]])
            let old = matrix
            matrix.rows[0][1] = 7
            matrix[row: 1] = [8, 9]
            #expect(old[0, 1] == 2 && old[1, 1] == 4)
            #expect(matrix[0, 1] == 7 && matrix[1, 1] == 9)
        }

        @Test func `empty matrix shapes transpose and map without scalar access`() {
            let noRows = Linear<Int, Drawing>.Matrix<0, 3>(rows: [])
            let transposed: Linear<Int, Drawing>.Matrix<3, 0> = noRows.transpose
            #expect(transposed.rows.count == 3)
            #expect(transposed[row: 0].count == 0)
            #expect(transposed.transpose == noRows)
            var calls = 0
            let result = transposed.map { value in
                calls += 1
                return String(value)
            }
            #expect(result.rows.count == 3)
            #expect(calls == 0)
            let none = Linear<Double, Drawing>.Matrix<0, 3>(rows: [])
            let product: Linear<Double, Drawing>.Matrix<3, 3> = none.transpose.multiplied(by: none)
            #expect(product == .zero)
        }

        @Test func `matrix mapping visits each scalar once in row order`() {
            let matrix = Linear<Int, Drawing>.Matrix<2, 2>(rows: [[1, 2], [3, 4]])
            var visited: [Int] = []
            let result = matrix.map { value in
                visited.append(value)
                return String(value)
            }
            #expect(visited == [1, 2, 3, 4])
            #expect(result[1, 0] == "3")
            visited = []
            do throws(MappingFailure) {
                let _ = try matrix.map { (value: Int) throws(MappingFailure) in
                    visited.append(value)
                    if value == 2 { throw .stop }
                    return value
                }
                Issue.record("Expected failure")
            } catch {
                let typed: MappingFailure = error
                #expect(typed == .stop)
            }
            #expect(visited == [1, 2])
        }

        @Test func `matrix keeps its legacy keyed wire format`() throws {
            typealias M = Linear<Int, Drawing>.Matrix<2, 2>
            let original = M(a: 1, b: 2, c: 3, d: 4)
            let data = try JSONEncoder().encode(original)
            #expect(try JSONDecoder().decode([String: Int].self, from: data) == ["a": 1, "b": 2, "c": 3, "d": 4])
            #expect(try JSONDecoder().decode(M.self, from: data) == original)
        }
    }
}

extension `Vector Tests`.`Linear atom delegation` {
    private typealias Plane = Linear<Double, Drawing>

    @Test func `a scale multiplies and divides each component, on either side`() {
        let vector = Plane.Vector<3>([1, 2, 4])
        let double = Scale<1, Double>(2)
        #expect((vector * double).components[2] == 8)
        #expect((double * vector).components[1] == 4)
        #expect((vector / double).components[0] == 0.5)
    }

    @Test func `addition, subtraction and negation work component by component`() {
        let a = Plane.Vector<3>([1, 2, 3])
        let b = Plane.Vector<3>([4, 6, 8])
        #expect(a + b == Plane.Vector<3>([5, 8, 11]))
        #expect(b - a == Plane.Vector<3>([3, 4, 5]))
        #expect(-a == Plane.Vector<3>([-1, -2, -3]))
        #expect(a + .zero == a)
    }

    @Test func `normalizing gives unit length and keeps zero at zero`() {
        let vector = Plane.Vector<2>([3, 4])
        #expect(vector.normalized == Plane.Vector<2>([0.6, 0.8]))
        #expect(Plane.Vector<2>.zero.normalized == .zero)
    }

    @Test func `projection keeps the part along the other vector`() {
        let vector = Plane.Vector<2>([3, 4])
        let axis = Plane.Vector<2>([2, 0])
        #expect(vector.dot(axis) == 6)
        #expect(vector.projection(onto: axis) == Plane.Vector<2>([3, 0]))
        #expect(vector.projection(onto: .zero) == .zero)
    }

    @Test func `distance is the length of the difference`() {
        let origin = Plane.Vector<2>.zero
        #expect(origin.distance(to: Plane.Vector<2>([3, 4])).underlying == 5)
    }

    @Test func `the coordinates of two, three and four dimensions read and write their component`() {
        var flat = Plane.Vector<2>([1, 2])
        flat.dx = 5
        flat.dy = 6
        #expect(flat.components[0] == 5 && flat.components[1] == 6)

        var space = Plane.Vector<3>(flat, dz: 7)
        #expect(space.dx.underlying == 5 && space.dy.underlying == 6 && space.dz.underlying == 7)
        space.dx = 1
        space.dy = 2
        space.dz = 3
        #expect(space == Plane.Vector<3>(dx: 1, dy: 2, dz: 3))

        var four = Plane.Vector<4>(space, dw: 4)
        #expect(four.dx.underlying == 1 && four.dy.underlying == 2 && four.dz.underlying == 3)
        #expect(four.dw.underlying == 4)
        four.dx = 5
        four.dy = 6
        four.dz = 7
        four.dw = 8
        #expect(four == Plane.Vector<4>(dx: 5, dy: 6, dz: 7, dw: 8))
    }

    @Test func `cross products follow the right hand rule`() {
        let x = Plane.Vector<2>([1, 0])
        let y = Plane.Vector<2>([0, 1])
        #expect(x.cross(y).underlying == 1)
        #expect(y.cross(x).underlying == -1)
        let i = Plane.Vector<3>([1, 0, 0])
        let j = Plane.Vector<3>([0, 1, 0])
        #expect(i.cross(j) == Plane.Vector<3>([0, 0, 1]))
        #expect(j.cross(i) == Plane.Vector<3>([0, 0, -1]))
    }
}

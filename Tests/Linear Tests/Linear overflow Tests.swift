import Linear
import Testing

private enum Pixels {}

private typealias Narrow = Linear<Int8, Pixels>

@Suite struct `Linear overflow Tests` {
    @Test func `The largest and smallest vectors are exact`() {
        #expect(Narrow.Vector<1>([126]) + Narrow.Vector<1>([1]) == Narrow.Vector<1>([127]))
        #expect(Narrow.Vector<1>([-127]) - Narrow.Vector<1>([1]) == Narrow.Vector<1>([-128]))
        #expect(-Narrow.Vector<1>([-127]) == Narrow.Vector<1>([127]))
        #expect(Narrow.Vector<3>([0, 8, 0]).cross(Narrow.Vector<3>([0, 0, -16])) == Narrow.Vector<3>([-128, 0, 0]))
    }

    @Test func `The largest and smallest matrices are exact`() {
        let row = Narrow.Matrix<1, 2>(rows: [[126, -127]])
        #expect(row + Narrow.Matrix<1, 2>(rows: [[1, -1]]) == Narrow.Matrix<1, 2>(rows: [[127, -128]]))
        #expect(row - Narrow.Matrix<1, 2>(rows: [[-1, 1]]) == Narrow.Matrix<1, 2>(rows: [[127, -128]]))
        #expect(-row == Narrow.Matrix<1, 2>(rows: [[-126, 127]]))
        #expect(Narrow.Matrix<2, 2>(a: 63, b: 0, c: 0, d: 64).trace == 127)
    }

    #if os(macOS) || os(Linux) || os(Windows)
        @Test(.timeLimit(.minutes(1)))
        func `A vector sum, difference and negation stop past the scalar`() async {
            await #expect(processExitsWith: .failure) {
                #expect(Narrow.Vector<1>([127]) + Narrow.Vector<1>([1]) == .zero)
            }
            await #expect(processExitsWith: .failure) {
                #expect(Narrow.Vector<1>([-128]) - Narrow.Vector<1>([1]) == .zero)
            }
            await #expect(processExitsWith: .failure) { #expect(-Narrow.Vector<1>([-128]) == .zero) }
        }

        @Test(.timeLimit(.minutes(1)))
        func `A cross product stops past the scalar`() async {
            await #expect(processExitsWith: .failure) {
                #expect(Narrow.Vector<3>([0, 8, 0]).cross(Narrow.Vector<3>([0, 0, 16])) == .zero)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `A matrix negation and a trace stop past the scalar`() async {
            await #expect(processExitsWith: .failure) {
                #expect(-Narrow.Matrix<1, 1>(rows: [[-128]]) == .zero)
            }
            await #expect(processExitsWith: .failure) {
                #expect(Narrow.Matrix<2, 2>(a: 64, b: 0, c: 0, d: 64).trace == 0)
            }
        }
    #endif
}

public import Scale
public import Tagged

@inlinable
public func * <Scalar: FloatingPoint, Space, let N: Int>(
    lhs: Linear<Scalar, Space>.Vector<N>,
    rhs: Scale<1, Scalar>
) -> Linear<Scalar, Space>.Vector<N> {
    var result = lhs.components
    for i in 0..<N {
        result[i] = lhs.components[i] * rhs.value
    }
    return Linear<Scalar, Space>.Vector<N>(result)
}

@inlinable
public func * <Scalar: FloatingPoint, Space, let N: Int>(
    lhs: Scale<1, Scalar>,
    rhs: Linear<Scalar, Space>.Vector<N>
) -> Linear<Scalar, Space>.Vector<N> {
    var result = rhs.components
    for i in 0..<N {
        result[i] = lhs.value * rhs.components[i]
    }
    return Linear<Scalar, Space>.Vector<N>(result)
}

@inlinable
public func / <Scalar: FloatingPoint, Space, let N: Int>(
    lhs: Linear<Scalar, Space>.Vector<N>,
    rhs: Scale<1, Scalar>
) -> Linear<Scalar, Space>.Vector<N> {
    var result = lhs.components
    for i in 0..<N {
        result[i] = lhs.components[i] / rhs.value
    }
    return Linear<Scalar, Space>.Vector<N>(result)
}

@inlinable
public func dot<Scalar: Swift::Numeric, Space, let N: Int>(
    _ lhs: Linear<Scalar, Space>.Vector<N>,
    _ rhs: Linear<Scalar, Space>.Vector<N>
) -> Scalar {
    var sum: Scalar = .zero
    for i in 0..<N {
        sum += lhs.components[i] * rhs.components[i]
    }
    return sum
}

@inlinable
public func dot<Scalar: Swift::Numeric, Space>(
    _ lhs: Linear<Scalar, Space>.Vector<2>,
    _ rhs: Linear<Scalar, Space>.Vector<2>
) -> Scalar {
    lhs.dx.underlying * rhs.dx.underlying + lhs.dy.underlying * rhs.dy.underlying
}

@inlinable
public func cross<Scalar: Swift::Numeric, Space>(
    _ lhs: Linear<Scalar, Space>.Vector<2>,
    _ rhs: Linear<Scalar, Space>.Vector<2>
) -> Scalar {
    lhs.dx.underlying * rhs.dy.underlying - lhs.dy.underlying * rhs.dx.underlying
}

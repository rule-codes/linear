public import Angle
public import Scale
internal import Space
public import Tagged
public import Trigonometry

extension Linear.Vector where N == 2, Scalar: BinaryFloatingPoint & Trigonometry.Circular {

    @inlinable
    public static func angle(_ vector: Self) -> Angle.Radian.Value<Scalar> {
        .atan2(y: vector.dy, x: vector.dx)
    }

    @inlinable
    public var angle: Angle.Radian.Value<Scalar> {
        Self.angle(self)
    }

    @inlinable
    public static func unit(at angle: Angle.Radian.Value<Scalar>) -> Self {
        Self(dx: Linear.Dx(_unchecked: angle.cos.value), dy: Linear.Dy(_unchecked: angle.sin.value))
    }

    @inlinable
    public static func polar(length: Linear.Length, angle: Angle.Radian.Value<Scalar>) -> Self {
        let r = length.underlying
        return Self(
            dx: Linear.Dx(_unchecked: r * angle.cos.value),
            dy: Linear.Dy(_unchecked: r * angle.sin.value)
        )
    }

    @inlinable
    public static func angle(_ lhs: Self, to rhs: Self) -> Angle.Radian.Value<Scalar> {
        let dotProduct = dot(lhs, rhs)
        let magnitudes = lhs.length.underlying * rhs.length.underlying
        guard magnitudes > 0 else { return .zero }
        let ratio = Swift.min(Swift.max(dotProduct / magnitudes, -1), 1)
        return .acos(Scale(ratio))
    }

    @inlinable
    public func angle(to other: Self) -> Angle.Radian.Value<Scalar> {
        Self.angle(self, to: other)
    }

    /// The rotation that turns the direction of `lhs` to the direction of `rhs`: positive counterclockwise, in
    /// `-π ... π`. `angle(_:to:)` is its magnitude.
    @inlinable
    public static func rotation(_ lhs: Self, to rhs: Self) -> Angle.Radian.Value<Scalar> {
        Angle.Radian.Value(_unchecked: Scalar.atan2(Self.cross(lhs, rhs).underlying, dot(lhs, rhs)))
    }

    @available(*, deprecated, renamed: "rotation(_:to:)")
    @inlinable
    public static func signedAngle(_ lhs: Self, to rhs: Self) -> Angle.Radian.Value<Scalar> {
        rotation(lhs, to: rhs)
    }

    /// The rotation that turns this vector's direction to the direction of `other`: positive counterclockwise, in
    /// `-π ... π`. `rotated(by: rotation(to: other))` points the way `other` does.
    @inlinable
    public func rotation(to other: Self) -> Angle.Radian.Value<Scalar> {
        Self.rotation(self, to: other)
    }

    @available(*, deprecated, renamed: "rotation(to:)")
    @inlinable
    public func signedAngle(to other: Self) -> Angle.Radian.Value<Scalar> {
        rotation(to: other)
    }

    @inlinable
    public static func rotated(_ vector: Self, by angle: Angle.Radian.Value<Scalar>) -> Self {
        let c = angle.cos.value
        let s = angle.sin.value
        let x = vector.dx.underlying
        let y = vector.dy.underlying
        return Self(
            dx: Linear.Dx(_unchecked: x * c - y * s),
            dy: Linear.Dy(_unchecked: x * s + y * c)
        )
    }

    @inlinable
    public func rotated(by angle: Angle.Radian.Value<Scalar>) -> Self {
        Self.rotated(self, by: angle)
    }

    @inlinable
    public static func rotated(_ vector: Self, by angle: Angle.Degree.Value<Scalar>) -> Self {
        rotated(vector, by: angle.radians)
    }

    @inlinable
    public func rotated(by angle: Angle.Degree.Value<Scalar>) -> Self {
        Self.rotated(self, by: angle)
    }
}

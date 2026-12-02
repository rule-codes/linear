public import Angle
public import Space
public import Tagged
public import Trigonometry

extension Tagged::Tagged
where Tag == Angle.Radian, Underlying: BinaryFloatingPoint & Trigonometry.Circular {

    @inlinable
    public static func atan2<Space>(
        y: Space::Space.Displacement.Y<Space>.Value<Underlying>,
        x: Space::Space.Displacement.X<Space>.Value<Underlying>
    ) -> Self {
        Self(_unchecked: Underlying.atan2(y.underlying, x.underlying))
    }
}

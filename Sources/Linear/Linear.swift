public import Space
public import Tagged

@frozen public enum Linear<Scalar: ~Copyable, Space>: ~Copyable {}

extension Linear: Copyable where Scalar: Copyable {}
extension Linear: Sendable where Scalar: Sendable {}

extension Linear {

    public typealias Dx = Space::Space.Displacement.X<Space>.Value<Scalar>

    public typealias Dy = Space::Space.Displacement.Y<Space>.Value<Scalar>

    public typealias Dz = Space::Space.Displacement.Z<Space>.Value<Scalar>

    public typealias Dw = Space::Space.Displacement.W<Space>.Value<Scalar>

    public typealias Magnitude = Space::Space.Magnitude<Space>.Value<Scalar>

    public typealias Width = Space::Space.Extent.X<Space>.Value<Scalar>

    public typealias Height = Space::Space.Extent.Y<Space>.Value<Scalar>

    public typealias Depth = Space::Space.Extent.Z<Space>.Value<Scalar>
}

extension Linear {

    public typealias Length = Space::Space.Length<Space, Scalar>

    public typealias Radius = Space::Space.Radius<Space, Scalar>

    public typealias Diameter = Space::Space.Diameter<Space, Scalar>

    public typealias Distance = Space::Space.Distance<Space, Scalar>

    public typealias Circumference = Space::Space.Circumference<Space, Scalar>

    public typealias Perimeter = Space::Space.Perimeter<Space, Scalar>

    public typealias ArcLength = Space::Space.ArcLength<Space, Scalar>

    public typealias Area = Space::Space.Area<Space>.Value<Scalar>
}

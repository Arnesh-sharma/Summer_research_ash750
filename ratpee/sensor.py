import cadquery as cq

# ==========================
# PARAMETERS
# ==========================

outer_size = 100.0      # mm (overall square size)
trace_width = 0.43       # mm
spacing = 3.0           # mm gap between adjacent traces
thickness = -0.43         # mm extrusion height

output_file = "square_spiral.step"

# ==========================
# GENERATE CENTERLINE
# ==========================

pitch = trace_width + spacing

# Start at centre
x = 0.0
y = 0.0

points = [(x, y)]

step_length = pitch

direction = 0

max_radius = outer_size / 2 - trace_width / 2

while True:

    if direction == 0:      # right
        x += step_length
    elif direction == 1:    # up
        y += step_length
    elif direction == 2:    # left
        x -= step_length
    elif direction == 3:    # down
        y -= step_length

    points.append((x, y))

    if (
        abs(x) > max_radius or
        abs(y) > max_radius
    ):
        break

    direction = (direction + 1) % 4

    # Increase length every second segment
    if direction in [0, 2]:
        step_length += pitch

# ==========================
# CREATE SPIRAL PATH
# ==========================

wp = cq.Workplane("XY")

path = (
    wp.polyline(points)
)

# Sweep a rectangular conductor profile
profile = (
    cq.Workplane("YZ")
    .rect(trace_width, thickness)
)

solid = profile.sweep(path.val())

cq.exporters.export(solid, output_file)

print(f"STEP exported: {output_file}")
class_name Common

# rotation:
# [x,y] * [ cos(a), -sin(a) ]
#         [ sin(a),  cos(a) ]
#
# ==
#
# [x*cos(a) + y*sin(a), y*cos(a) - x*sin(a)]
#
# a=90deg: CCW
# cos(a) = 0
# sin(a) = 1
# => [y, -x]
# 
# a=-90deg: CW
# cos(a) = 0
# sin(a) = -1
# => [-y, x]

static func rotate_v2i_cw(v: Vector2i) -> Vector2i:
	return Vector2i(-v.y,v.x)

static func rotate_v2i_ccw(v: Vector2i) -> Vector2i:
	return Vector2i(v.y,-v.x)

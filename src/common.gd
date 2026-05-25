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

enum ROT {
	CCW = 1,
	CW = -1,
}

static func rotated_v2i(v: Vector2i, dir: ROT) -> Vector2i:
	return Vector2i(dir*v.y,-dir*v.x)

static func rotated_v2(v: Vector2, dir: ROT) -> Vector2:
	return Vector2(dir*v.y,-dir*v.x)

static func rot2index(r: ROT) -> int:
	return (r+1)/2

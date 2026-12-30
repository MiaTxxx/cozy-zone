extends Node2D

# Roof contours in local world pixels, from the left to the right drip edge.
const LINES := {
	"Cottage":[[-38,-37,-23,-68,11,-56,26,-36,36,-40],[-38,-37,-6,-26,11,-56],[-24,-51,-18,-58,-12,-50],[21,-19,37,-24],[15,-69,26,-69]],
	"StationShelter":[[-57,-38,-29,-38,0,-62,29,-38,57,-38]],
	"StationShelter_Depot":[[-52,-33,52,-33]],
	"WoodPavilion":[[-25,-34,0,-52,25,-34],[-23,-31,0,-27,23,-31]],
	"Windmill":[[-21,-51,-1,-83,19,-51],[-21,-51,-12,-47,-1,-45,11,-47,19,-51],[-31,-23,-17,-35],[-10,-17,-1,-27,8,-17]],
	"SecretDoor1":[[-26,-40,0,-58,26,-40],[-27,-24,0,-39,27,-24],[-10,-21,0,-28,10,-21]],
	"SecretDoor4":[[-30,-29,0,-56,30,-29],[-24,-25,-11,-25,0,-30,11,-25,24,-25],[12,-60,23,-60]],
	"SecretDoor7":[[-30,-31,0,-59,30,-31],[-11,-26,0,-33,11,-26],[14,-60,23,-60]],
	"SecretDoor9":[[-30,-18,-23,-33,-10,-43,0,-46,11,-43,23,-33,30,-18]],
	"Stall":[[-21,-23,21,-23],[-17,-35,-9,-35],[9,-35,17,-35]],
	"RoofedWell":[[-9,-23,0,-28,9,-23]],
	"Brick":[[-44,-83,31,-83],[45,-83,52,-83],[-46,-42,53,-42],[-32,-61,-18,-74,-6,-61],[16,-61,28,-74,40,-61],[-31,-31,16,-31],[32,-94,44,-94]],
	"Slate":[[-40,-81,32,-81],[44,-81,48,-81],[-42,-42,48,-42],[-30,-61,-18,-74,-6,-61],[10,-61,22,-74,34,-61],[-29,-31,13,-31],[32,-94,43,-94]]
}
var profile: String
var depth := 0

func coat(amount: float) -> void:
	var level := roundi(amount*20)
	if depth==level:
		return
	depth = level
	visible = depth>0
	queue_redraw()

func _draw() -> void:
	if depth==0:
		return
	var snow := depth/20.0
	var scale_factor := 0.62 if profile in ["Stall","RoofedWell"] else 1.0
	for line in LINES[profile]:
		for i in range(0,line.size()-2,2):
			var start: int = line[i]
			var end: int = line[i+2]
			for x in range(start,end):
				var y := roundf(lerpf(line[i+1],line[i+3],float(x-start)/(end-start)))
				var bump := sin(x*0.34+line[1])*0.45+cos(x*0.68)*0.3
				var thick := roundf((3.4+bump*2.25)*snow*scale_factor)
				if thick<1:
					continue
				var lip := 1 if snow>0.6 and bump>0 else 0
				if snow>0.7 and (x+line[1])%13==0:
					var drop := roundf((snow-0.7)*(10+abs(x)%12)*scale_factor)
					draw_rect(Rect2(x,y,1,drop+1),Color("b5d9f8"))
					draw_rect(Rect2(x,y+drop,1,1),Color("f6fcff"))
				draw_rect(Rect2(x,y-thick,1,thick+lip+1),Color("7b97bc"))
				draw_rect(Rect2(x,y-thick,1,thick+lip),Color("cfe1f7"))
				draw_rect(Rect2(x,y-thick,1,1),Color("fffdf8"))


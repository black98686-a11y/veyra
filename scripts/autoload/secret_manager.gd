extends Node
## Five hidden collectibles, one per beacon.

var collected: Array[String] = []
var fragments: Dictionary = {
	"secret_1": "The first light remembers the shore.",
	"secret_2": "The crown sank, but its will did not.",
	"secret_3": "Five lights make one dawn.",
	"secret_4": "The bearer carries more than a lantern.",
	"secret_5": "The kingdom wakes when the crown rises.",
	"secret_6": "Ash falls where the crown once burned.",
	"secret_7": "The watchtower fell, but its log remains.",
	"secret_8": "Ember glass remembers the old fire.",
	"secret_9": "The warden's line guards the hohgland still.",
	"secret_10": "Cinderhold rose from the ash of the crown.",
	"secret_11": "Six lights make the dawn complete.",
	"secret_12": "The fen mirrors the crown's lost light.",
	"secret_13": "Mist bridges remember the old paths.",
	"secret_14": "Lantern-lilies bloom where sorrow sank.",
	"secret_15": "The widow guards the drowned crown.",
	"secret_16": "Reedwater endures on floating ground.",
	"secret_17": "Seven lights make the night complete.",
	"secret_18": "The shelf remembers the frozen crown.",
	"secret_19": "Ice cracks where the old path ran.",
	"secret_20": "The chorister sings the crown's lament.",
	"secret_21": "Hearthstone endures on frozen ground.",
	"secret_22": "Eight lights make the storm complete.",
	"secret_23": "The ice keeps what the sea forgot.",
	"secret_24": "The market drowned, but its shrines remain.",
	"secret_25": "Tide pools hold the old city's memory.",
	"secret_26": "The serpent guards the sunken crown.",
	"secret_27": "Saltgate endures on broken arcades.",
	"secret_28": "Nine lights make the tide complete.",
	"secret_29": "The canal remembers every lost name.",
	"secret_30": "The steppe hums with old storm light.",
	"secret_31": "Standing stones remember the first thunder.",
	"secret_32": "The herald guards the storm crown.",
	"secret_33": "Windcall endures on open ground.",
	"secret_34": "Ten lights make the storm complete.",
	"secret_35": "The cathedral keeps the lightning's name.",
	"secret_36": "The spire sank, but its crown remains.",
	"secret_37": "Beacon light reaches the deepest water.",
	"secret_38": "The warden guards the drowned crown.",
	"secret_39": "Spire camp endures on broken stone.",
	"secret_40": "Twelve lights make the spire complete.",
	"secret_41": "The crown surfaces when all lights burn.",
	"secret_42": "Lantern Rest endures where the spire meets the sea.",
	"secret_43": "The deep remembers every drowned name.",
	"secret_44": "Beacon light reaches the deepest water.",
	"secret_45": "The warden's line guards the spire still.",
	"secret_46": "Thirteen lights make the crown complete.",
	"secret_47": "The spire keeps what the sea forgot.",
	"secret_48": "The deep glass remembers every drowned name.",
	"secret_49": "The last warden guards the final crown.",
	"secret_50": "Glass breaks, but the light endures.",
	"secret_51": "The epilogue is written in light.",
	"secret_52": "The orchard drowned, but its lantern fruit still glows.",
	"secret_53": "The Keeper walks the flooded rows and counts the trees.",
	"secret_54": "Every lantern fruit holds a small dawn.",
	"secret_55": "The roots remember the crown's first light.",
	"secret_56": "Fruitmere endures where the water rises.",
	"secret_57": "Fourteen lights make the orchard complete.",
	"secret_58": "The terraces were cut from salt and storm wind.",
	"secret_59": "The Matron counts every wind tide that crosses the kiln.",
	"secret_60": "Saltglass bends the light but does not lose it.",
	"secret_61": "The wind remembers the crown's first breath.",
	"secret_62": "Brinewatch endures where the gust line turns.",
	"secret_63": "Fifteen lights make the terraces complete.",
	"secret_64": "The observatory remembers the crown's first light.",
	"secret_65": "Star mirrors turn where the old sky sank.",
	"secret_66": "The Keeper reads the beams and keeps the vault.",
	"secret_67": "Starglass bends the light but does not lose it.",
	"secret_68": "Starfall endures where the mirrors turn.",
	"secret_69": "Sixteen lights make the observatory complete.",
	"secret_70": "Black glass remembers the crown's last light.",
	"secret_71": "The coast keeps what the deep forgot.",
	"secret_72": "Mirror shards hold the old shore's memory.",
	"secret_73": "The sovereign counts every tide that crosses the glass.",
	"secret_74": "Blackglass Cove endures where the shore turns.",
	"secret_75": "Seventeen lights make the coast complete.",
	"secret_76": "Amber resin remembers the crown's warm light.",
	"secret_77": "The reach keeps what the gully forgot.",
	"secret_78": "Dust motes hold the old steppe's memory.",
	"secret_79": "The warden counts every tide that crosses the resin.",
	"secret_80": "Amberhollow endures where the grass turns.",
	"secret_81": "Eighteen lights make the reach complete.",
	"secret_82": "The moor keeps what the bell forgot.",
	"secret_83": "Black water remembers the old ring.",
	"secret_84": "Mist holds the sunken crown's echo.",
	"secret_85": "Lowfen endures on soft ground.",
	"secret_86": "The bellringer counts every toll.",
	"secret_87": "Nineteen lights make the moor complete.",
	"secret_88": "The choir keeps what the arch forgot.",
	"secret_89": "Wind remembers the hollow cantor's note.",
	"secret_90": "Glass hearts hold the nave's last song.",
	"secret_91": "Choirhold endures where the arches turn.",
	"secret_92": "The cantor counts every silent toll.",
	"secret_93": "Twenty lights make the choir complete.",
	"secret_94": "The kiln keeps what the dunes forgot.",
	"secret_95": "Glass remembers the warden's last fire.",
	"secret_96": "Hot floors hold the old works' memory.",
	"secret_97": "Sandwatch endures where the kiln turns.",
	"secret_98": "The warden counts every cooling hour.",
	"secret_99": "Twenty-one lights make the dunes complete.",
	"secret_100": "The sink keeps what the marsh forgot.",
	"secret_101": "Grey water remembers the drowned shrine.",
	"secret_102": "Mud holds the old singer's last note.",
	"secret_103": "Reedwater endures where the sink turns.",
	"secret_104": "The caller counts every rising tide.",
	"secret_105": "Twenty-two lights make the marsh complete.",
	"secret_106": "The shaft keeps what the mine forgot.",
	"secret_107": "Iron remembers the foreman's last drill.",
	"secret_108": "Rails hold the old digger's last run.",
	"secret_109": "Anvilrest endures where the lift turns.",
	"secret_110": "The foreman counts every fallen stone.",
	"secret_111": "Twenty-three lights make the steps complete.",
	"secret_112": "Steam feeds the glasshouse beds.",
	"secret_113": "The conservatory remembers warm rain.",
	"secret_114": "Broken glass roofs still catch light.",
	"secret_115": "A burning vault hides bright seeds.",
	"secret_116": "The gardener tends the last bloom.",
	"secret_117": "Cinder heart beats in the ash.",
	"secret_118": "Coral tunnels hide bright grottos.",
	"secret_119": "Tide pools shelter reef crawlers.",
	"secret_120": "Air pockets ring the labyrinth.",
	"secret_121": "The matron crowns the reef.",
	"secret_122": "Tide rope binds the surge.",
	"secret_123": "Reef pearl gleams in the grotto.",
}

signal secret_collected(secret_id: String)

func _ready() -> void:
	pass

func collect(secret_id: String) -> bool:
	if not fragments.has(secret_id):
		return false
	if collected.has(secret_id):
		return false
	collected.append(secret_id)
	secret_collected.emit(secret_id)
	return true

func get_fragment(secret_id: String) -> String:
	return String(fragments.get(secret_id, ""))

func all_collected() -> bool:
	return collected.size() >= fragments.size()

func epilogue_bonus() -> bool:
	return all_collected()

func to_dict() -> Dictionary:
	return {"collected": collected.duplicate()}

func from_dict(data: Dictionary) -> void:
	collected.clear()
	if data.has("collected") and data["collected"] is Array:
		for s in data["collected"]:
			collected.append(String(s))

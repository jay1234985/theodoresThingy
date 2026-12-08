extends AnimatedSprite2D
var floweys_dialog = [
	"{amimationDefalt}",
	"Howdy! I'm FLOWEY. FLOWEY the FLOWER!",
	"Hmmm... You're new to the UNDERGROUND, aren'tcha?",
	"Golly, you must be so confused. Someone ought to teach you how things work around here!",
	"I guess little old me will have to do. ",
	"See that heart?",
	"That is your uhh.",
	"{amimationTweek}",
	"Fuck I forgot my lines. Anyone know where my script is?",
	"{amimationDefalt}",
	"No one? Not ANYONE knows where my script is?",
	"...",
	"IM A IDIOT",
	"{amimationTweek}",
	"..?",
	"wait no not HER",
	"{end dialog}"
]
var fallen_down_goat_lady_thing_dialog = [
	"What a terrible creature, torturing such a. poor. innocent. youth?..",
	"Wait.",
	"Your not a child.",
	"...",
	"I was told a Child named 'BERGLE' was going to fall down today.",
	"Ah, do not be afraid, you adult. I am TORIEL, caretaker of the RUINS. I shal not hurt you.",
	"My efforts are not for the older class, Im leaving now goodbye.",
	"{end dialog}"
]
var papyrus_dialog = [
	"[i]HELLO HUMAN IT IS I, THE GREAT PAPYRUS[/i]",
	"[i]NEYH HEH HEEEEH[/i]",
	"[i]...[/i]",
	"[i]WHERE ARE WE?[/i]",
	"[i]HUMAN YOU MUST KNOW WHATS HAPPENING, NOW TElL ME![/i]",
	"[i]WHAT HUMAN? IT SAYS GULIBLE ON THE CEILING?[/i]",
	"[i]IM NOT FALLING FOR THAT SHIT.[/i]",
	"{someAnimation}",
	"[i]IM FALLING SHIT[/i]",
	"{end dialog}"
]
var Asgore_dialog = [
	"{carattack}",
	"{end dialog}"
]
var WD_dialog = [
	"Intresting.",
	"Very Very Interesting.",
	"Something Out Of The Ordinary has accured.",
	"...",
	"Time To Cleanse This Time Line.",
	"...",
	"[i]also im green[/i]",
	"{kill}"
]
var all_dialog = [
	floweys_dialog,
	fallen_down_goat_lady_thing_dialog,
	papyrus_dialog,
	Asgore_dialog,
	WD_dialog
]
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		if len(all_dialog[0]) == 0:
			all_dialog.pop_front()
			$"../text box sprite/RichTextLabel".visible_ratio = 0
			var final_text = all_dialog[0][0]
			 
			$"../text box sprite/RichTextLabel".text = final_text
			all_dialog[0].pop_front()
		elif len(all_dialog) == 0:
			$"../text box sprite/RichTextLabel".visible_ratio = 0
		else:
			$"../text box sprite/RichTextLabel".visible_ratio = 0
			$"../text box sprite/RichTextLabel".text = all_dialog[0][0]
			all_dialog[0].pop_front()
		
		
	$"../text box sprite/RichTextLabel".visible_ratio += 0.1
	pass

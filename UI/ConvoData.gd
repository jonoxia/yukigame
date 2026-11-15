extends Node

# TODO i could simplify this format -- "position" isn't
# needed because it's always yuki one side, the other
# person on the other.
var dialog1 = [
	"Sayuri, like_and_subscribe: Hi, what's up?",
	"Yuki, bored: Ummm...."
]#"yuki_bored.jpg"

# complain that he's not finishing his work
# get him to follow you to an isolated location ("I have gundam model kits /
# seafood") - costs more spoons than you have at first
# ask him about his checkered past
# talk about work ("can you help me with this bug / can you code review this PR?")

# he... doesn't particularly have any agenda towards you? other than
# maybe "warn you to stay away from digging into company secrets"

# wait seriously what does yuki see in this guy, she has terrible taste
# maybe her standards are just real low after not meeting anybody for a while
# i think i should write/draw him as younger than i used to; a little more
# punk

# yuki thinks that fudai is real cool and confident but the
# truth is he's just completely checked out and doesn't give a shit
# anymore

# Should i make it that you can kokuhaku to anyone, actually?


var discover_bad_commit_dlog = [
	"Yuki, idea: Discover bad commit line 1",
	"Sayuri, like_and_subscribe: Discover bad commit line 2"
];
var investigate_commit_dlog = [
	"Yuki, sus: I picked choice 2 from A",
	"Sayuri, calculating: Going to state C"
];
var blame_nakamura_dlog= [
	"Yuki, bad_realization: I picked choice 1 from B",
	"Sayuri, calculating: Going back to state A"
];
var bad_release_ending = [
	"Yuki, curious: I picked choice 2 from B",
	"Sayuri, disappointed: Going to state C"
];
var nakamura_casual_start = [
	"Yuki, amused: I picked choice 3 from C",
    "Sayuri, scary: Going back to state A"
];
var not_enough_spoons_dlog = [
	"Yuki, taken_aback: I picked choice 4 from C",
	"Sayuri, disappointed: End of the conversation?",
	"Yuki, taken_aback: Yeah, end of conversation."
];
var b_to_a_dlog = [
	"Yuki, curious: I picked choice 2 from B",
	"Sayuri, disappointed: Going to state C"
];
var b_to_c_dlog = [
	"Yuki, amused: I picked choice 3 from C",
    "Sayuri, scary: Going back to state A"
];
var c_to_end_dlog = [
	"Yuki, amused: I picked choice 3 from C",
    "Sayuri, scary: Going back to state A"
];
var c_to_a_dlog = [
	"Yuki, idea: Discover bad commit line 1",
	"Sayuri, like_and_subscribe: Discover bad commit line 2"
];
var bad_release_dlog = [
	"Yuki, taken_aback: I picked choice 4 from C",
	"Sayuri, disappointed: End of the conversation?",
	"Yuki, taken_aback: Yeah, end of conversation."
];


# Is there a better way to express this graph in text? some kinda yaml maybe?
var nakamura_convo_map = {
	"start": [discover_bad_commit_dlog, "bad_commit"],
	"bad_commit": {"Figure out what this new code does": [investigate_commit_dlog, "testing_code"],
		  "Figure out who dared shove this in": [blame_nakamura_dlog, null]},
	"testing_code": {"choice1": [b_to_a_dlog,  null],
		  "choice2": [b_to_c_dlog, null]},
	"what_do_about_nakamura": {"Confront him immediately": [c_to_a_dlog, "not_enough_spoons"],
		  "Go to the boss about it": [c_to_end_dlog, "escalate_boss"],
		  "Not my problem. Ignore it": [bad_release_ending, null],
		  "Nonchalantly sidle up to Nakamura": [nakamura_casual_start, "nakamura_casual_intro"]
		 },
	"not_enough_spoons": [not_enough_spoons_dlog, "what_do_about_nakamura"],
	"nakamura_casual_intro": [["Yuki, idea: Hi nakamura-san what up"], null],
	"escalate_boss": [["Yuki, bad_realization: I must go to the boss"], null],
	
}
# behavior: state always starts at "start".
# if state is a dict, offer those choices.
# Otherwise just do the one thing given.
# Each thing consists of dialog to play and the state to transition to.
# if the state to transition to is "null", end the convo.

var panel_defs = {
	"complain_p1": {
		"dialog": ["Chef, irasshaimase: Irasshaimase!",
				   "Yuki, sus(Thought): Every time I come here, they put negi in my ramen."],
		"background": "ramenya.jpg"
	},
	"complain_p2": 	{
		"dialog": ["Chef, irasshaimase: What'll it be?",
				   "Yuki, sus(Thought): I should do it, I should ask for no negi this time."
				   ],
		"background": "ramenya.jpg"
	},
	"silent_panel": {
		"dialog": ["Yuki, coldsweat: ...",
				   ],
		"background": "ramenya.jpg"
	},
	"self_question": {
		"dialog": ["Yuki, coldsweat(Thought): Why can't I ask this simple thing?"],
		"background": "bubbles_screentone.jpg"
	},
	"introspection": {
		"dialog": ["Yuki, neutral(Thought): i feel like I don't deserve to ask for things I want"],
		"background": "bubbles_screentone.jpg"
	},
	"revolting_essence": {
		"dialog": ["Yuki, disgusted(Thought): it's too late! The pristine ramen broth is already irrevocably tainted by the loathsome, acrid essence of Allium Fistulosum"],
		"background": "evil_negi.jpg"
	},
	"get_good_ramen": {
		"dialog": ["Yuki, amused(Thought): it worked! I should have done this a year ago"],
		"background": "ramen_closeup.jpg"
	}
}

# convo_map keys are nodes; they must match names of panels in panel_defs. The convo_map
# value is where to go after that panel: either a next panel, or a choice, or null to end.
var convo_map = {
	"start": "complain_p1",
	"complain_p1": "complain_p2",
	"complain_p2": {
		"silently endure your negi fate": "revolting_essence",
		"break protocol and ask for no negi": "silent_panel"
	},
	"silent_panel": "self_question",
	"self_question": {
		"introspect about that": "introspection",
		"just take the ramen": "revolting_essence"
	},
	"introspection": {
		"challenge my preconceptions": "get_good_ramen",
		"don't do that": "complain_p2"
	},
	"get_good_ramen": null,
	"revolting_essence": null,
}
# maybe we can use the yaml structure that comic-generator uses!!! then a page worth of
# panels can just be one big blockquote string, and we yaml-parse it into a data sctructure.

# from that yaml by name in creating its structure of paths.

# I could install this: https://github.com/godotengine/emacs-gdscript-mode#installing-manually
# also need an emacs mode that inserts tabs instead of spaces.
# ok can do that with:
# M-: (setq indent-tabs-mode t)
# M-: (setq tab-width 4)

# TODO: a place in the convo data to specify background??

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


var a_to_b_dlog = [
	"Yuki, idea: I picked choice 1 from A",
	"Sayuri, like_and_subscribe: Going to state B"
]

var a_to_c_dlog = [
	"Yuki, sus: I picked choice 2 from A",
	"Sayuri, calculating: Going to state C"
]

var b_to_a_dlog = [
	"Yuki, bad_realization: I picked choice 1 from B",
	"Sayuri, calculating: Going back to state A"
]
var b_to_c_dlog = [
	"Yuki, curious: I picked choice 2 from B",
	"Sayuri, disappointed: Going to state C"
]
var c_to_a_dlog = [
	"Yuki, amused: I picked choice 3 from C",
    "Sayuri, scary: Going back to state A"
]
var c_to_end_dlog = [
	"Yuki, taken_aback: I picked choice 4 from C",
	"Sayuri, disappointed: End of the conversation?",
	"Yuki, taken_aback: Yeah, end of conversation."
]

var discover_bad_commit_dlog = [
	
];
var investigate_commit_dlog = [
	
];
var blame_nakamura_dlog = [
	
	
];
var bad_release_ending = [];

var nakamura_casual_start = [];

var not_enough_spoons_dlog = [];

# Is there a better way to express this graph in text? some kinda yaml maybe?
var convo_map = {
	"start": [discover_bad_commit_dlog, "bad_commit"],
	"bad_commit": {"Figure out what this new code does": [investigate_commit_dlog, "testing_code"],
		  "Figure out who dared shove this in": [blame_nakamura_dlog, ""]},
	"testing_code": {"choice1": [b_to_a_dlog, "A"],
		  "choice2": [b_to_c_dlog, "C"]},
	"what_do_about_nakamura": {"Confront him immediately": [c_to_a_dlog, "not_enough_spoons"],
		  "Go to the boss about it": [c_to_end_dlog, "escalate_boss"],
		  "Not my problem. Ignore it": [bad_release_ending, null],
		  "Nonchalantly sidle up to Nakamura": [nakamura_casual_start, "nakmaura_casual_intro"]
		 },
	"not_enough_spoons": [not_enough_spoons_dlog, "what_to_do_about_nakamura"],
	
}
# behavior: state always starts at "start".
# if state is a dict, offer those choices.
# Otherwise just do the one thing given.
# Each thing consists of dialog to play and the state to transition to.
# if the state to transition to is "null", end the convo.

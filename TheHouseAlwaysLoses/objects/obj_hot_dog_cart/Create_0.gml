// Claude use here because I was stuck on flagging conditions.
event_inherited();

first_text = [
	"They said I couldn't SELL my hot dogs for the culinary event because they were too 'SLOPPY' and 'OUT-OF-DATE'",
	"Well, I say to screw them! I'll just make profit off the visitors before they even step foot on the grounds!",
	"Hahaha! Anyway kid want a dog?",
	"What? You say that hot dogs don't fit the venue for this occassion?",
	"Now you've gone and dunnit. Scram before I whack you with my warm weiners, fresh from the cart!"
];
text = first_text;

soda_price = 10;
built_key = -1;
battle_on_yes = true;     

on_yes = function() {
	global.battle_foe = "hotdog";
};

refresh = function() {
	var _met = variable_struct_exists(global.save_data.flags, "met_hotdog");
	var _brother = variable_struct_exists(global.save_data.flags, "met_brother");
	var _done = variable_struct_exists(global.save_data.flags, "hotdog_done");
	var _rich = global.save_data.money >= soda_price;

	choice_line = -1;
	yes_text = [];
	no_text = [];

	if (!_met) {
		text = first_text;
	}
	else if (_done) {
		text = ["Go on, enjoy that soda. And stay out of my way!"];
	}
	else if (!_brother) {
		text = ["Still here, kid? Hot dogs are off the menu! Scram!"];
	}
	else if (_rich) {
		text = [
			"Back again, kid? Tell you what, if you manage to beat me in a battle I'll give the soda to you for free!",
			"But if you lose then you gotta cough up $" + string(soda_price) + " for the soda. You ready?"
		];
		choice_line = 1;
		yes_text = ["Ha! Now we're talking! Take a seat at the table! I have some cards you can play against me while I use this DELUXE supermon!"];
		no_text = ["Sheesh. I thought kids these days were loaded."];
	}
	else {
		text = ["A soda is $" + string(soda_price) + ", but your pockets are a bit light.", "Come back when you've got the cash."];
	}
};
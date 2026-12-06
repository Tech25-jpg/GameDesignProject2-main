audio_stop_all();
bg_x = 0;
bg_y = 0;
leave_fade = 0;

state = 0;
timer = 0;
fade = 0;
flash = 0;
bg_scroll = 0;

title_y = -200;
title_vy = 0;
title_rest_y = display_get_gui_height() * 0.30;

credits = [
	"CREDITS",
	"",
	"Programmer",
	"Kevin Teah [KT]",
	"",
	"Artist",
	"David Shaw [DS]",
	"",
	"Producer",
	"Cooper Adams [CA]",
	"",
	"Designer",
	"Ranvita Kothapalli [RK]",
	"Music - Placeholders downloaded from Khinsider",
	"",
	"Pokémon G/S/C - Game Corner, Licensed by Pokémon Co.",
	"",
	"Pokémon G/S/C - Lavender Town, Licensed by Pokémon Co.",
	"",
	"Pokémon G/S/C - Trainers' Eyes Meet (Kimono Girl), Licensed by Pokémon Co.",
	"",
	"Pokémon G/S - 2-23. Pokégear Radio - Poké Flute",
	"",
	"Pokémon G/S - 2-20. Pokégear Radio - Pokémon Lullaby",
	"Other Resources - The Spriters' Resource",
	"",
	"Pokémon Red - PokemonGb-RAeo [Font]",
	"",
	"Pokémon G/S - Game Boy_GBC - Characters - Characters (Overworld)",
	"",
	"Pokémon G/S - Game Boy_GBC - Background Locations - National Park (Bench Rip)",
	"",
	"Pokémon Red/Blue - Game Boy _ GBC - Pokémon Red _ Blue - Characters - Characters (Overworld)",
	"Artist Contributions",
	"",
	"Temporary Title Screen provided by KT",
	"",
	"Title Screen co-created by KaiyoLazr & KT on Aseprite",
	"",
	"Sprite Tile sets (and Collision Tile set) created by KT on Aseprite",
	"",
	"Casino Chip Sprites by CA",
	"",
	"Thanks for playing!"
	];
	credit_line_h = 36;
	credits_y = display_get_gui_height();

	
	
// @desc Player attack to enemy attack
if (obj_enemy.hp <= 0) {
	obj_enemy.hp = 0;
	state = states.battleend;
} else {
	enemy_has_attacked = false;
	state = states.enemyattack;
}
extends Node

@export var initial_enemy_state : EnemyState #used to define starting state without needing to enter the code every time

var current_enemy_state :  EnemyState#tracks current state
var enemystates : Dictionary = {} #establishes a dictionary or hash map



func _ready():
	for child in get_children(): #If we add a state as a child of this, its added to dictionary V
		if initial_enemy_state: #connects to the export to help us define the starting state
			initial_enemy_state.Enter() #checks to see if we have an initial state set up
			current_enemy_state = initial_enemy_state #sets the current state to initial state when we start the game.
	
		if child is EnemyState:
			enemystates[child.name.to_lower] = child
			child.Transition.connect(on_child_transition)
	
	if initial_enemy_state: #connects to the export to help us define the starting state
		initial_enemy_state.Enter() #checks to see if we have an initial state set up
		current_enemy_state = initial_enemy_state #sets the current state to initial state when we start the game.
#change process based on state
func _process(delta):
	if current_enemy_state:
		current_enemy_state.Update(delta)

#change physics based on current state
func _physics_process(delta):
	if current_enemy_state:
		current_enemy_state.Physics_update(delta)


func on_child_transition(state, new_state_name):
	if state != current_enemy_state: #checks if the state were changing to is not the current state
		return
	
	var new_state = enemystates.get(new_state_name.to_lower()) #grabs info of new state
	if !new_state: #check to ensure state exists 
		return
		
	if current_enemy_state: #check if we have a current state already
		current_enemy_state.exit() #leaves current state
	
	new_state.enter()
	
	current_enemy_state = new_state #sets the current state to whatever state were changing too.

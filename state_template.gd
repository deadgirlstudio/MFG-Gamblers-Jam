extends Node
#classifies this node as a state, so the state machine can recognise the name.
class_name EnemyState
#any time we leave our current state, we use this to signal it.
signal Transition

#the imidiate effects of entering the state
func Enter():
	pass

#the effects of leaving the state
func Exit():
	pass

#lasting effects of the state
func Update(_delta: float):
	pass

#physics changes 
func Physics_Update(_delta : float):
	pass

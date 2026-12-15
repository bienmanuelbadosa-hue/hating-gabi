class_name Puzzle
extends Node

signal solved

var is_solved = false

func complete() -> void:
	if is_solved: #returns if solved, else turns the unsolved puzzle to solved and emits the signal
		return
	is_solved = true
	solved.emit()

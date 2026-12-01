class_name LeaderboardData
extends Resource

@export var best_times: Array[float] = [9999.0, 9999.0, 9999.0, 9999.0, 9999.0]

func register_time(new_time: float) -> bool:
	if new_time >= best_times[4]:
		return false
	
	best_times.append(new_time)
	best_times.sort()
	
	if best_times.size() > 5:
		best_times.resize(5)
		
	return true

Duel.LoadScript("labyrinth-jins.lua")
local s,id=GetID()
s.listed_names={62340868}
function s.initial_effect(c)
 LabyrinthJins.Init(c,id,62340868,2)
end

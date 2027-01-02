Duel.LoadScript("labyrinth-jins.lua")
local s,id=GetID()
s.listed_names={98434877}
function s.initial_effect(c)
 LabyrinthJins.Init(c,id,98434877,3)
end

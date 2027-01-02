Duel.LoadScript("labyrinth-jins.lua")
local s,id=GetID()
s.listed_names={25955164}
function s.initial_effect(c)
 LabyrinthJins.Init(c,id,25955164,1)
end

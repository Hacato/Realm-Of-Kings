local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 R.warriorequip(c)
 R.handproc(c,id,function(tp) return Duel.IsExistingMatchingCard(aux.FaceupFilter(R.mon),tp,LOCATION_MZONE,0,1,nil) end)
end

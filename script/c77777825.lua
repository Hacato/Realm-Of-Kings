local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 R.weapon(c)
 R.equipstat(c,EFFECT_UPDATE_ATTACK,500);R.equipstat(c,EFFECT_UPDATE_DEFENSE,500)
 R.pop(c,id,LOCATION_MZONE)
end

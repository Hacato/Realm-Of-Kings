local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 R.weapon(c)
 R.equipstat(c,EFFECT_UPDATE_ATTACK,300);R.equipstat(c,EFFECT_UPDATE_DEFENSE,300);R.pop(c,id,LOCATION_SZONE|LOCATION_FZONE)
end

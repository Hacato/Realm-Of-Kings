local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 R.weapon(c)
 R.equipstat(c,EFFECT_SET_POSITION,POS_FACEUP_DEFENSE)
 R.equipstat(c,EFFECT_UPDATE_DEFENSE,2000);R.equipstat(c,EFFECT_INDESTRUCTABLE_EFFECT,1)
end

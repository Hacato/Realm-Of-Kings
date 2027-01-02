local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 R.warriorequip(c)
 local tg,op=R.summon(LOCATION_HAND)
 R.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,id,tg,op,nil,nil,CATEGORY_SPECIAL_SUMMON)
end

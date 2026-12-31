local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 R.weapon(c)
 R.equipstat(c,EFFECT_CANNOT_BE_EFFECT_TARGET,aux.tgoval)
 local tg,op=R.search(R.mon,LOCATION_DECK);R.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_SZONE,2,id,tg,op,nil,nil,CATEGORY_TOHAND|CATEGORY_SEARCH)
end

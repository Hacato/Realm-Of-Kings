local s,id=GetID()
Duel.LoadScript("requipped.lua")
local R=Requipped
s.listed_series={R.SET}
function s.initial_effect(c)
 R.warriorequip(c)
 local tg,op=R.summon(LOCATION_GRAVE,nil,POS_FACEUP_DEFENSE,true)
 R.onSummon(c,id,tg,op,CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_CARD_TARGET)
end
